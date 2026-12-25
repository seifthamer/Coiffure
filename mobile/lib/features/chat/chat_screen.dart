import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:record/record.dart';

import 'recording_bytes.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadow.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/person_avatar.dart';
import '../../core/widgets/sb_toast.dart';
import '../auth/auth_controller.dart';
import 'chat_attachments.dart';
import 'chat_notifications.dart';
import 'chat_realtime.dart';
import 'chat_repository.dart';

/// Opens the conversation attached to one booking.
void openBookingChat(
  BuildContext context,
  String bookingId,
  String title, {
  String? avatarUrl,
}) {
  if (bookingId.isEmpty) return;
  final photo = avatarUrl?.trim() ?? '';
  context.push(
    Uri(
      path: '/chat/$bookingId',
      queryParameters: {
        if (title.trim().isNotEmpty) 'title': title,
        if (photo.isNotEmpty) 'photo': photo,
      },
    ).toString(),
  );
}

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({
    required this.bookingId,
    this.title,
    this.avatarUrl,
    super.key,
  });

  final String bookingId;
  final String? title;
  final String? avatarUrl;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  /// Live messages come over the socket. This poll only catches up when the
  /// socket is down.
  static const _pollEvery = Duration(seconds: 15);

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
  var _recording = false;
  var _recordSeconds = 0;
  AudioRecorder? _recorder;
  Timer? _recordTick;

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
    _recordTick?.cancel();
    unawaited(_recorder?.dispose());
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

  Future<void> _sendPhoto() async {
    if (_sending || _recording) return;
    try {
      final shot = await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 80,
      );
      if (shot == null || !mounted) return;
      final bytes = await shot.readAsBytes();
      if (bytes.isEmpty || !mounted) return;
      setState(() => _sending = true);
      final message = await _repo.sendMedia(
        widget.bookingId,
        kind: 'image',
        bytes: bytes,
        filename: 'photo.jpg',
        mime: 'image/jpeg',
      );
      if (!mounted) return;
      _merge([message]);
    } on PlatformException {
      if (!mounted) return;
      showSbToast(
        context,
        AppLocalizations.of(context).chatCameraDenied,
        kind: SbToastKind.error,
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      showSbToast(
        context,
        apiErrorText(AppLocalizations.of(context), error),
        kind: SbToastKind.error,
      );
    } catch (_) {
      if (!mounted) return;
      showSbToast(
        context,
        AppLocalizations.of(context).chatMediaFailed,
        kind: SbToastKind.error,
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _toggleVoice() async {
    if (_sending) return;
    if (_recording) {
      await _finishVoice(send: true);
      return;
    }
    final recorder = _recorder ??= AudioRecorder();
    final allowed = await recorder.hasPermission();
    if (!allowed) {
      if (!mounted) return;
      showSbToast(
        context,
        AppLocalizations.of(context).chatMicDenied,
        kind: SbToastKind.error,
      );
      return;
    }
    final path = await newRecordingPath();
    try {
      await recorder.start(
        RecordConfig(encoder: kIsWeb ? AudioEncoder.opus : AudioEncoder.aacLc),
        path: path,
      );
    } catch (_) {
      if (!mounted) return;
      showSbToast(
        context,
        AppLocalizations.of(context).chatMediaFailed,
        kind: SbToastKind.error,
      );
      return;
    }
    if (!mounted) return;
    setState(() {
      _recording = true;
      _recordSeconds = 0;
    });
    _recordTick?.cancel();
    _recordTick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_recording) return;
      if (_recordSeconds >= 59) {
        unawaited(_finishVoice(send: true));
        return;
      }
      setState(() => _recordSeconds += 1);
    });
  }

  Future<void> _finishVoice({required bool send}) async {
    if (!_recording) return;
    _recordTick?.cancel();
    final seconds = _recordSeconds;
    setState(() {
      _recording = false;
      _recordSeconds = 0;
    });
    final path = await _recorder?.stop();
    if (!send || path == null || path.isEmpty || seconds < 1) {
      unawaited(discardRecording(path));
      return;
    }
    setState(() => _sending = true);
    try {
      final bytes = await readRecording(path);
      final message = await _repo.sendMedia(
        widget.bookingId,
        kind: 'voice',
        bytes: bytes,
        filename: kIsWeb ? 'voice.webm' : 'voice.m4a',
        mime: kIsWeb ? 'audio/webm' : 'audio/mp4',
        durationMs: seconds * 1000,
      );
      if (!mounted) return;
      _merge([message]);
    } on ApiException catch (error) {
      if (!mounted) return;
      showSbToast(
        context,
        apiErrorText(AppLocalizations.of(context), error),
        kind: SbToastKind.error,
      );
    } catch (_) {
      if (!mounted) return;
      showSbToast(
        context,
        AppLocalizations.of(context).chatMediaFailed,
        kind: SbToastKind.error,
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  String _clock(int seconds) {
    final minutes = seconds ~/ 60;
    final rest = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$rest';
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
    final colors = context.colors;
    final myId = ref.watch(authControllerProvider).user?.id ?? '';
    ref.listen<ChatRealtime?>(chatRealtimeProvider, (_, next) {
      _listenLive(next);
    });
    final title = widget.title?.trim() ?? '';
    final heading = title.isEmpty ? l10n.chatTitle : title;
    return Scaffold(
      backgroundColor: colors.bone,
      appBar: AppBar(
        backgroundColor: colors.bone,
        surfaceTintColor: colors.bone,
        titleSpacing: 0,
        title: Row(
          children: [
            PersonAvatar(name: heading, imageUrl: widget.avatarUrl, radius: 18),
            const SizedBox(width: AppSpace.sm),
            Expanded(
              child: Text(
                heading,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: _body(l10n, myId)),
            _Composer(
              controller: _input,
              sending: _sending,
              recording: _recording,
              elapsed: _clock(_recordSeconds),
              hint: l10n.chatInputHint,
              sendLabel: l10n.chatSend,
              photoLabel: l10n.chatPhoto,
              voiceLabel: l10n.chatVoice,
              recordingLabel: l10n.chatRecordingTimed(_clock(_recordSeconds)),
              onSend: _sendMessage,
              onPhoto: _sendPhoto,
              onVoice: _toggleVoice,
              onCancelVoice: () => _finishVoice(send: false),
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
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpace.sm,
        AppSpace.xs,
        AppSpace.sm,
        AppSpace.sm,
      ),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        final message = _messages[index];
        final previous = index == 0 ? null : _messages[index - 1];
        final showDay =
            previous == null || !_sameDay(previous.createdAt, message.createdAt);
        final grouped =
            previous != null &&
            !showDay &&
            previous.senderId == message.senderId;
        return Column(
          children: [
            if (showDay) _DayChip(at: message.createdAt),
            _Bubble(
              message: message,
              mine: message.senderId == myId,
              grouped: grouped,
              loadMedia: _repo.mediaBytes,
            ),
          ],
        );
      },
    );
  }
}

bool _sameDay(DateTime a, DateTime b) {
  final left = a.toLocal();
  final right = b.toLocal();
  return left.year == right.year &&
      left.month == right.month &&
      left.day == right.day;
}

class _DayChip extends StatelessWidget {
  const _DayChip({required this.at});

  final DateTime at;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpace.sm),
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppRadius.chip),
            border: Border.all(color: colors.mist),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpace.sm,
              vertical: 4,
            ),
            child: Text(
              DateFormat.MMMd(locale).format(at.toLocal()),
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.message,
    required this.mine,
    required this.grouped,
    required this.loadMedia,
  });

  final ChatMessage message;
  final bool mine;
  final bool grouped;
  final Future<Uint8List> Function(String url) loadMedia;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final time = DateFormat.Hm(locale).format(message.createdAt.toLocal());
    final foreground = mine ? colors.bone : colors.text;
    final radius = BorderRadiusDirectional.only(
      topStart: Radius.circular(grouped && !mine ? 8 : AppRadius.card),
      topEnd: Radius.circular(grouped && mine ? 8 : AppRadius.card),
      bottomStart: Radius.circular(mine ? AppRadius.card : 8),
      bottomEnd: Radius.circular(mine ? 8 : AppRadius.card),
    );
    return Align(
      alignment: mine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.only(top: grouped ? 2 : AppSpace.xs),
          child: Column(
            crossAxisAlignment: mine
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              if (!mine && !grouped && message.senderName.isNotEmpty)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: AppSpace.xs,
                    bottom: 4,
                  ),
                  child: Text(
                    message.senderName,
                    style: text.labelLarge?.copyWith(color: colors.brass),
                  ),
                ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: mine ? colors.brass : colors.surface,
                  borderRadius: radius,
                  border: mine ? null : Border.all(color: colors.mist),
                  boxShadow: [
                    BoxShadow(
                      color: (mine ? colors.brass : colors.ink).withValues(
                        alpha: mine ? 0.18 : 0.04,
                      ),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpace.sm,
                    AppSpace.xs,
                    AppSpace.sm,
                    6,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (message.kind == 'image' &&
                          message.mediaUrl.isNotEmpty)
                        _PhotoBubble(url: message.mediaUrl, load: loadMedia)
                      else if (message.kind == 'voice' &&
                          message.mediaUrl.isNotEmpty)
                        _VoiceNote(
                          url: message.mediaUrl,
                          mime: message.mediaMime,
                          durationMs: message.durationMs,
                          color: foreground,
                          load: loadMedia,
                        )
                      else if (message.isVoice && message.attachment != null)
                        VoiceNotePlayer(
                          attachment: message.attachment!,
                          foreground: foreground,
                        )
                      else if (message.isFile)
                        message.attachment!.isImage
                            ? ImageAttachment(
                                attachment: message.attachment!,
                                foreground: foreground,
                              )
                            : DocumentTile(
                                attachment: message.attachment!,
                                foreground: foreground,
                              )
                      else
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            message.text,
                            style: text.bodyLarge?.copyWith(color: foreground),
                          ),
                        ),
                      if (message.isFile && message.text.isNotEmpty)
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            message.text,
                            style: text.bodyLarge?.copyWith(color: foreground),
                          ),
                        ),
                      const SizedBox(height: 2),
                      Text(
                        time,
                        style: text.bodySmall?.copyWith(
                          color: foreground.withValues(alpha: 0.72),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.sending,
    required this.recording,
    required this.elapsed,
    required this.hint,
    required this.sendLabel,
    required this.photoLabel,
    required this.voiceLabel,
    required this.recordingLabel,
    required this.onSend,
    required this.onPhoto,
    required this.onVoice,
    required this.onCancelVoice,
  });

  final TextEditingController controller;
  final bool sending;
  final bool recording;
  final String elapsed;
  final String hint;
  final String sendLabel;
  final String photoLabel;
  final String voiceLabel;
  final String recordingLabel;
  final VoidCallback onSend;
  final VoidCallback onPhoto;
  final VoidCallback onVoice;
  final VoidCallback onCancelVoice;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpace.sm,
        AppSpace.xs,
        AppSpace.sm,
        AppSpace.sm,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.sheet),
          border: Border.all(color: colors.mist),
          boxShadow: AppShadow.card(colors, dark: dark),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(6, 6, 6, 6),
          child: Row(
            children: [
              if (!recording) ...[
                _RoundAction(
                  tooltip: photoLabel,
                  icon: Icons.photo_camera_rounded,
                  onPressed: sending ? null : onPhoto,
                ),
                _RoundAction(
                  tooltip: voiceLabel,
                  icon: Icons.mic_rounded,
                  onPressed: sending ? null : onVoice,
                ),
              ] else
                _RoundAction(
                  tooltip: recordingLabel,
                  icon: Icons.close_rounded,
                  onPressed: onCancelVoice,
                  color: colors.clay,
                ),
              const SizedBox(width: 4),
              Expanded(
                child: recording
                    ? Semantics(
                        label: recordingLabel,
                        child: Row(
                          children: [
                            Icon(
                              Icons.fiber_manual_record,
                              color: colors.clay,
                              size: 12,
                            ),
                            const SizedBox(width: AppSpace.xs),
                            Text(
                              elapsed,
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(color: colors.clay),
                            ),
                          ],
                        ),
                      )
                    : TextField(
                        controller: controller,
                        enabled: !sending,
                        minLines: 1,
                        maxLines: 4,
                        maxLength: 1000,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => onSend(),
                        decoration: InputDecoration(
                          hintText: hint,
                          counterText: '',
                          filled: true,
                          fillColor: colors.bone,
                          contentPadding: const EdgeInsetsDirectional.symmetric(
                            horizontal: AppSpace.sm,
                            vertical: 10,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.chip),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.chip),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.chip),
                            borderSide: BorderSide(color: colors.gold),
                          ),
                        ),
                      ),
              ),
              const SizedBox(width: 4),
              _RoundAction(
                tooltip: recording ? voiceLabel : sendLabel,
                icon: recording ? Icons.stop_rounded : Icons.send_rounded,
                filled: true,
                onPressed: sending ? null : (recording ? onVoice : onSend),
                busy: sending,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.filled = false,
    this.busy = false,
    this.color,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool filled;
  final bool busy;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ink = color ?? (filled ? colors.bone : colors.text);
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: filled ? colors.brass : colors.bone,
        foregroundColor: ink,
        fixedSize: const Size(44, 44),
        shape: const CircleBorder(),
      ),
      icon: busy
          ? SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: ink),
            )
          : Icon(icon, color: ink),
    );
  }
}

class _PhotoBubble extends StatefulWidget {
  const _PhotoBubble({required this.url, required this.load});

  final String url;
  final Future<Uint8List> Function(String url) load;

  @override
  State<_PhotoBubble> createState() => _PhotoBubbleState();
}

class _PhotoBubbleState extends State<_PhotoBubble> {
  late final Future<Uint8List> _bytes = widget.load(widget.url);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List>(
      future: _bytes,
      builder: (context, snapshot) {
        final bytes = snapshot.data;
        if (snapshot.hasError) {
          return Icon(Icons.broken_image_outlined, color: context.colors.text);
        }
        if (bytes == null || bytes.isEmpty) {
          return const SizedBox(
            width: 160,
            height: 120,
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        }
        return GestureDetector(
          onTap: () {
            showDialog<void>(
              context: context,
              builder: (context) => Dialog(
                backgroundColor: Colors.transparent,
                insetPadding: const EdgeInsets.all(AppSpace.sm),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  child: InteractiveViewer(child: Image.memory(bytes)),
                ),
              ),
            );
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.control),
            child: Image.memory(
              bytes,
              width: 180,
              height: 180,
              fit: BoxFit.cover,
            ),
          ),
        );
      },
    );
  }
}

class _VoiceNote extends StatefulWidget {
  const _VoiceNote({
    required this.url,
    required this.mime,
    required this.durationMs,
    required this.color,
    required this.load,
  });

  final String url;
  final String mime;
  final int durationMs;
  final Color color;
  final Future<Uint8List> Function(String url) load;

  @override
  State<_VoiceNote> createState() => _VoiceNoteState();
}

class _VoiceNoteState extends State<_VoiceNote> {
  final _player = AudioPlayer();
  var _playing = false;

  @override
  void initState() {
    super.initState();
    _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playing = false);
    });
  }

  @override
  void dispose() {
    unawaited(_player.dispose());
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_playing) {
      await _player.stop();
      if (mounted) setState(() => _playing = false);
      return;
    }
    final bytes = await widget.load(widget.url);
    if (!mounted || bytes.isEmpty) return;
    await _player.play(BytesSource(bytes, mimeType: widget.mime));
    if (mounted) setState(() => _playing = true);
  }

  @override
  Widget build(BuildContext context) {
    final total = Duration(milliseconds: widget.durationMs);
    final label = '${total.inMinutes}:${(total.inSeconds % 60).toString().padLeft(2, '0')}';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: widget.color.withValues(alpha: 0.16),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: _toggle,
            child: SizedBox.square(
              dimension: 36,
              child: Icon(
                _playing ? Icons.stop_rounded : Icons.play_arrow_rounded,
                color: widget.color,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpace.xs),
        for (var i = 0; i < 14; i++)
          Container(
            width: 3,
            height: 6 + ((i * 5) % 4) * 4,
            margin: const EdgeInsetsDirectional.only(end: 2),
            decoration: BoxDecoration(
              color: widget.color.withValues(
                alpha: _playing && i < 9 ? 0.95 : 0.35,
              ),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(color: widget.color),
        ),
      ],
    );
  }
}
