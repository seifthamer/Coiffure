import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/person_avatar.dart';
import '../../core/widgets/sb_refresh.dart';
import '../auth/auth_controller.dart';
import '../client_booking/booking_format.dart';
import 'chat_repository.dart';
import 'chat_screen.dart';
import 'conversations.dart';

/// Every conversation of the signed-in user. Staff see their clients;
/// clients see their stylists.
class ConversationsScreen extends ConsumerWidget {
  const ConversationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final rows = ref.watch(conversationsProvider);
    final role = ref.watch(authControllerProvider).user?.role;
    final isClient = role == 'client';
    final isAdmin = role == 'admin';
    Future<void> reload() =>
        ref.read(conversationsProvider.notifier).reload();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navMessages)),
      body: rows.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            ErrorView(message: apiErrorText(l10n, error), onRetry: reload),
        data: (items) => SbRefresh(
          onRefresh: reload,
          child: items.isEmpty
              ? ListView(
                  physics: sbRefreshPhysics,
                  padding: const EdgeInsetsDirectional.all(AppSpace.sm),
                  children: [
                    EmptyState(
                      title: l10n.conversationsEmptyTitle,
                      body: isClient
                          ? l10n.conversationsEmptyClient
                          : isAdmin
                          ? l10n.adminMessagesEmpty
                          : l10n.conversationsEmptyStaff,
                      icon: Icons.forum_outlined,
                    ),
                  ],
                )
              : ListView.separated(
                  physics: sbRefreshPhysics,
                  padding: const EdgeInsetsDirectional.symmetric(
                    vertical: AppSpace.xs,
                  ),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) => _ConversationTile(
                    conversation: items[index],
                    isClient: isClient,
                    isAdmin: isAdmin,
                  ),
                ),
        ),
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({
    required this.conversation,
    required this.isClient,
    this.isAdmin = false,
  });

  final Conversation conversation;
  final bool isClient;
  final bool isAdmin;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final text = Theme.of(context).textTheme;
    final language = Localizations.localeOf(context).languageCode;
    final client = conversation.clientName.trim();
    final employee = conversation.employeeName.trim();
    final peer = isAdmin
        ? _pair(client, employee, conversation.code)
        : isClient
        ? employee
        : client;
    final name = peer.trim().isEmpty ? conversation.code : peer;
    final photo = isClient
        ? conversation.employeeAvatarUrl
        : conversation.clientAvatarUrl.isNotEmpty
        ? conversation.clientAvatarUrl
        : conversation.employeeAvatarUrl;
    final unread = conversation.unreadCount;
    final last = conversation.lastMessage;
    final subtitle = '${formatIsoDate(conversation.date, language)} · '
        '${conversation.startTime} · ${conversation.code}';
    return ListTile(
      contentPadding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpace.sm,
        vertical: AppSpace.xs / 2,
      ),
      leading: PersonAvatar(
        name: name,
        imageUrl: photo.isEmpty ? null : photo,
        radius: 22,
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.titleMedium?.copyWith(
                fontWeight: unread > 0 ? FontWeight.w700 : null,
              ),
            ),
          ),
          Text(_when(context, last.createdAt), style: text.bodySmall),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  last.preview(l10n),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodyMedium?.copyWith(
                    color: unread > 0 ? colors.text : null,
                    fontWeight: unread > 0 ? FontWeight.w600 : null,
                  ),
                ),
              ),
              if (unread > 0)
                Container(
                  margin: const EdgeInsetsDirectional.only(start: AppSpace.xs),
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: colors.brass,
                    borderRadius: BorderRadius.circular(AppRadius.chip),
                  ),
                  child: Text(
                    unread > 99 ? '99+' : '$unread',
                    semanticsLabel: l10n.unreadMessages(unread),
                    style: text.labelSmall?.copyWith(color: colors.bone),
                  ),
                ),
            ],
          ),
          Text(subtitle, style: text.bodySmall),
        ],
      ),
      onTap: () => openBookingChat(
        context,
        conversation.bookingId,
        name,
        avatarUrl: photo,
      ),
    );
  }

  String _pair(String client, String employee, String code) {
    if (client.isEmpty && employee.isEmpty) return code;
    if (client.isEmpty) return employee;
    if (employee.isEmpty) return client;
    return '$client · $employee';
  }

  String _when(BuildContext context, DateTime at) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final local = at.toLocal();
    final now = DateTime.now();
    final sameDay =
        local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;
    return sameDay
        ? DateFormat.Hm(locale).format(local)
        : DateFormat.MMMd(locale).format(local);
  }
}
