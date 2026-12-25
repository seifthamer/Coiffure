import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/motion/haptics.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/person_avatar.dart';
import '../../core/widgets/sb_card.dart';
import '../../core/widgets/shimmer.dart';
import '../client_booking/booking_format.dart';
import '../staff/staff_actions.dart';
import 'admin_repository.dart';
import 'section_header.dart';

class ClientsSection extends ConsumerWidget {
  const ClientsSection({super.key});

  static const _preview = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final clients = ref.watch(clientsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: l10n.recentClients,
          count: clients.asData?.value.length,
          onViewAll: () {
            tick();
            context.push('/admin/clients');
          },
        ),
        clients.when(
          loading: () => const BookingRowSkeleton(),
          error: (error, _) => ErrorView(
            message: apiErrorText(l10n, error),
            onRetry: () => ref.invalidate(clientsProvider),
          ),
          data: (items) {
            if (items.isEmpty) {
              return EmptyState(
                title: l10n.noClientsTitle,
                body: l10n.noClientsBody,
                icon: Icons.people_alt_rounded,
              );
            }
            final recent = [...items]..sort(SalonClient.byRecent);
            final preview = recent.take(_preview).toList();
            return Column(
              children: [
                for (var index = 0; index < preview.length; index += 1) ...[
                  ClientRow(client: preview[index]),
                  if (index != preview.length - 1)
                    const SizedBox(height: AppSpace.xs),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class ClientRow extends StatelessWidget {
  const ClientRow({required this.client, super.key});

  final SalonClient client;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final language = Localizations.localeOf(context).languageCode;
    final visit = client.lastVisit;
    final when = visit == null
        ? l10n.noVisitYet
        : l10n.lastVisit(formatIsoDate(visit, language));
    final phone = client.phone.trim();
    return SbCard(
      onTap: phone.isEmpty ? null : () => callPhone(phone),
      semanticLabel: '${client.fullName}, $phone, $when',
      child: Row(
        children: [
          PersonAvatar(
            name: client.fullName,
            imageUrl: client.avatarUrl,
            radius: AppSpace.md,
          ),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  client.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                if (phone.isNotEmpty) ...[
                  const SizedBox(height: AppSpace.xs / 2),
                  Text(
                    phone,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
                const SizedBox(height: AppSpace.xs / 2),
                Text(
                  when,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (phone.isNotEmpty) ...[
            const SizedBox(width: AppSpace.sm),
            Icon(Icons.call_rounded, color: colors.brass, size: AppType.title),
          ],
        ],
      ),
    );
  }
}
