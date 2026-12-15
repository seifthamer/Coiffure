import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/sb_toast.dart';
import '../auth/auth_controller.dart';
import 'chat_attachments.dart';
import 'chat_composer.dart';
import 'chat_notifications.dart';
import 'chat_realtime.dart';
import 'chat_repository.dart';

/// Opens the conversation attached to one booking.
void openBookingChat(BuildContext context, String bookingId, String title) {
  if (bookingId.isEmpty) return;
  context.push(
    Uri(
      path: '/chat/$bookingId',
      queryParameters: {if (title.trim().isNotEmpty) 'title': title},
    ).toString(),
  );
}

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({required this.bookingId, this.title, super.key});

  final String bookingId;
  final String? title;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  /// Live messages come over the socket. This poll only catches up when the
  /// socket is down.
  static const _pollEvery = Duration(seconds: 15);

  /// Must match the server's allowlist (backend/src/services/chatFiles.js).
  static const _documentExtensions = [
    'pdf',
    'doc',
    'docx',
    'xls',
    'xlsx',
    'ppt',
    'pptx',
    'odt',
    'txt',
    'csv',
    'jpg',
    'jpeg',
    'png',
    'webp',
    'heic',
    'gif',
    'm4a',
    'aac',
    'mp3',
    'ogg',
    'opus',
    'wav',
  ];
  static const _maxFileBytes = 10 * 1024 * 1024;

  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _messages = <ChatMessage>[];
  Timer? _timer;
  StreamSubscription<IncomingChatMessage>? _live;
  StateController<String?>? _active;
  ChatRealtime? _realtime;
  Object? _loadError;
  var _loading = true;
  var _sending = false;
  var _polling = false;

  @override
  void initState() {
    super.initState();
    _active = ref.read(activeChatProvider.notifier);
    Future.microtask(() => _active?.state = widget.bookingId);
    unawaited(ref.read(chatNotificationsProvider).clearFor(widget.bookingId));
    _listenLive(ref.read(chatRealtimeProvider));
    _loadAll();
    _timer = Timer.periodic(_pollEvery, (_) {
      if (_realtime?.connected.value != true) _poll();
    });
  }

  void _listenLive(ChatRealtime? realtime) {
    _live?.cancel();
    _realtime?.connected.removeListener(_onConnection);
    _realtime = realtime;
    realtime?.connected.addListener(_onConnection);
    _live = realtime?.messages
        .where((incoming) => incoming.bookingId == widget.bookingId)
        .listen((incoming) {
          _merge([incoming.message]);
          _markRead();
        });
  }

  /// After a reconnect, fetch whatever arrived while the socket was down.
  void _onConnection() {
    if (_realtime?.connected.value == true) _poll();
  }

  Future<void> _markRead() async {
    try {
      await _repo.markRead(widget.bookingId);
    } catch (_) {
      // Unread counts catch up the next time the chat opens.
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _live?.cancel();
    _realtime?.connected.removeListener(_onConnection);
    final active = _active;
    final bookingId = widget.bookingId;
    Future.microtask(() {
      if (active != null && active.state == bookingId) active.state = null;
    });
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  ChatRepository get _repo => ref.read(chatRepositoryProvider);

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final rows = await _repo.fetch(widget.bookingId);
      if (!mounted) return;
      setState(() {
        _messages
          ..clear()
          ..addAll(rows);
        _loading = false;
      });
      _scrollToEnd();
      _markRead();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error;
        _loading = false;
      });
    }
  }

  Future<void> _poll() async {
    if (_polling || _loading || _loadError != null) return;
    _polling = true;
    try {
      final after = _messages.isEmpty ? null : _messages.last.cursor;
      final rows = await _repo.fetch(widget.bookingId, after: after);
      if (!mounted || rows.isEmpty) return;
      _merge(rows);
      _markRead();
    } catch (_) {
      // A missed poll is retried on the next tick.
    } finally {
      _polling = false;
    }
  }

  void _merge(List<ChatMessage> rows) {
    final known = _messages.map((message) => message.id).toSet();
    final fresh = rows.where((message) => !known.contains(message.id));
    if (fresh.isEmpty) return;
    setState(() {
      _messages
        ..addAll(fresh)
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    });
    _scrollToEnd();
  }

  Future<void> _sendMessage() async {
    final text = _input.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      final message = await _repo.send(widget.bookingId, text);
      if (!mounted) return;
      _input.clear();
      _merge([message]);
    } on ApiException catch (error) {
      if (!mounted) return;
      showSbToast(
        context,
        apiErrorText(AppLocalizations.of(context), error),
        kind: SbToastKind.error,
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _sendVoice(VoiceNote note) {
    return _upload(
      () => _repo.sendAttachment(
        widget.bookingId,
        kind: 'audio',
        fileName: note.fileName,
        path: note.path,
        bytes: note.bytes,
        durationMs: note.durationMs,
      ),
    );
  }

  Future<void> _pickDocument() async {
    final l10n = AppLocalizations.of(context);
    final PlatformFile? file;
    try {
      file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: _documentExtensions,
      );
    } catch (_) {
      if (mounted) {
        showSbToast(context, l10n.errorGeneric, kind: SbToastKind.error);
      }
      return;
    }
    if (file == null || !mounted) return;
    final size = await file.length();
    if (!mounted) return;
    if (size != null && size > _maxFileBytes) {
      showSbToast(context, l10n.errorFileTooLarge, kind: SbToastKind.error);
      return;
    }
    final path = file.path;
    final bytes = path == null ? await file.readAsBytes() : null;
    await _upload(
      () => _repo.sendAttachment(
        widget.bookingId,
        kind: 'file',
        fileName: file!.name,
        path: path,
        bytes: bytes,
      ),
    );
  }

  Future<void> _upload(Future<ChatMessage> Function() send) async {
    if (_sending) return;
    setState(() => _sending = true);
    try {
      final message = await send();
      if (mounted) _merge([message]);
    } on ApiException catch (error) {
      if (!mounted) return;
      showSbToast(
        context,
        apiErrorText(AppLocalizations.of(context), error),
        kind: SbToastKind.error,
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: AppMotion.fast,
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final myId = ref.watch(authControllerProvider).user?.id ?? '';
    ref.listen<ChatRealtime?>(chatRealtimeProvider, (_, next) {
      _listenLive(next);
    });
    final title = widget.title?.trim() ?? '';
    return Scaffold(
      appBar: AppBar(title: Text(title.isEmpty ? l10n.chatTitle : title)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: _body(l10n, myId)),
            ChatComposer(
              controller: _input,
              sending: _sending,
              onSendText: _sendMessage,
              onSendVoice: _sendVoice,
              onPickDocument: _pickDocument,
            ),
          ],
        ),
      ),
    );
  }

  Widget _body(AppLocalizations l10n, String myId) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    final error = _loadError;
    if (error != null) {
      return ErrorView(message: apiErrorText(l10n, error), onRetry: _loadAll);
    }
    if (_messages.isEmpty) {
      return Center(
        child: EmptyState(
          title: l10n.chatTitle,
          body: l10n.chatEmpty,
          icon: Icons.chat_bubble_outline_rounded,
        ),
      );
    }
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsetsDirectional.all(AppSpace.sm),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        final message = _messages[index];
        return _Bubble(message: message, mine: message.senderId == myId);
      },
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.mine});

  final ChatMessage message;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final time = DateFormat.Hm(locale).format(message.createdAt.toLocal());
    final background = mine ? colors.brass : colors.surface;
    final foreground = mine ? colors.bone : colors.text;
    return Align(
      alignment: mine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        child: Container(
          margin: const EdgeInsetsDirectional.only(bottom: AppSpace.xs),
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpace.sm,
            vertical: AppSpace.xs,
          ),
          decoration: BoxDecoration(
            color: background,
            border: mine ? null : Border.all(color: colors.mist),
            borderRadius: BorderRadiusDirectional.only(
              topStart: const Radius.circular(AppRadius.control),
              topEnd: const Radius.circular(AppRadius.control),
              bottomStart: Radius.circular(mine ? AppRadius.control : 4),
              bottomEnd: Radius.circular(mine ? 4 : AppRadius.control),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!mine && message.senderName.isNotEmpty)
                Text(
                  message.senderName,
                  style: text.labelMedium?.copyWith(color: colors.brass),
                ),
              if (message.isVoice)
                VoiceNotePlayer(
                  attachment: message.attachment!,
                  foreground: foreground,
                )
              else if (message.isFile)
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: 4, bottom: 2),
                  child: message.attachment!.isImage
                      ? ImageAttachment(
                          attachment: message.attachment!,
                          foreground: foreground,
                        )
                      : DocumentTile(
                          attachment: message.attachment!,
                          foreground: foreground,
                        ),
                ),
              if (message.text.isNotEmpty)
                Text(
                  message.text,
                  style: text.bodyLarge?.copyWith(color: foreground),
                ),
              Text(
                time,
                style: text.bodySmall?.copyWith(
                  color: foreground.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
