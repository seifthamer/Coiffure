import 'dart:async';
import 'dart:typed_data';

import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/foundation.dart'
    show debugPrint, defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:record/record.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/sb_toast.dart';
import 'chat_repository.dart';
import 'recording_storage.dart';

/// A recorded voice note ready to upload: a file on mobile, bytes on the web.
class VoiceNote {
  const VoiceNote({
    required this.fileName,
    required this.durationMs,
    this.path,
    this.bytes,
  });

  final String fileName;
  final int durationMs;
  final String? path;
  final Uint8List? bytes;
}

/// The bar under a conversation: text with an emoji picker, a document
/// button and a voice recorder. Shows the microphone while the text is empty
/// and the send button once something is typed.
class ChatComposer extends StatefulWidget {
  const ChatComposer({
    required this.controller,
    required this.sending,
    required this.onSendText,
    required this.onSendVoice,
    required this.onPickDocument,
    super.key,
  });

  final TextEditingController controller;
  final bool sending;
  final VoidCallback onSendText;
  final Future<void> Function(VoiceNote note) onSendVoice;
  final VoidCallback onPickDocument;

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  static const _minVoice = Duration(milliseconds: 800);
  static const _maxVoice = Duration(minutes: 5);

  final _focus = FocusNode();

  /// Created on the first recording, so opening a chat touches no plugin.
  AudioRecorder? _recorderInstance;
  AudioRecorder get _recorder => _recorderInstance ??= AudioRecorder();
  Timer? _ticker;
  DateTime? _recordingSince;
  var _elapsed = Duration.zero;
  var _showEmoji = false;
  var _hasText = false;

  bool get _recording => _recordingSince != null;

  @override
  void initState() {
    super.initState();
    _hasText = widget.controller.text.trim().isNotEmpty;
    widget.controller.addListener(_onText);
    _focus.addListener(() {
      if (_focus.hasFocus && _showEmoji) setState(() => _showEmoji = false);
    });
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onText);
    _ticker?.cancel();
    final recorder = _recorderInstance;
    if (recorder != null) {
      if (_recording) unawaited(recorder.cancel());
      recorder.dispose();
    }
    _focus.dispose();
    super.dispose();
  }

  void _onText() {
    final hasText = widget.controller.text.trim().isNotEmpty;
    if (hasText != _hasText) setState(() => _hasText = hasText);
  }

  void _toggleEmoji() {
    if (_showEmoji) {
      setState(() => _showEmoji = false);
      _focus.requestFocus();
    } else {
      _focus.unfocus();
      setState(() => _showEmoji = true);
    }
  }

  /// The file extension of the take in progress (`m4a` or `webm`).
  var _extension = 'm4a';

  /// AAC everywhere it is available. Some browsers only record Opus (WebM).
  Future<(AudioEncoder, String)> _pickEncoder() async {
    if (!kIsWeb || await _recorder.isEncoderSupported(AudioEncoder.aacLc)) {
      return (AudioEncoder.aacLc, 'm4a');
    }
    if (await _recorder.isEncoderSupported(AudioEncoder.opus)) {
      return (AudioEncoder.opus, 'webm');
    }
    throw UnsupportedError('No supported audio encoder');
  }

  Future<void> _startRecording() async {
    final l10n = AppLocalizations.of(context);
    try {
      if (!await _recorder.hasPermission()) {
        if (mounted) {
          showSbToast(context, l10n.chatMicDenied, kind: SbToastKind.error);
        }
        return;
      }
      final (encoder, extension) = await _pickEncoder();
      _extension = extension;
      await _recorder.start(
        RecordConfig(
          encoder: encoder,
          bitRate: 64000,
          sampleRate: 44100,
          numChannels: 1,
        ),
        path: await newRecordingPath(extension),
      );
    } catch (error) {
      debugPrint('Voice recording failed to start: $error');
      if (mounted) {
        showSbToast(context, l10n.chatRecordFailed, kind: SbToastKind.error);
      }
      return;
    }
    if (!mounted) {
      await _recorder.cancel();
      return;
    }
    _focus.unfocus();
    setState(() {
      _showEmoji = false;
      _recordingSince = DateTime.now();
      _elapsed = Duration.zero;
    });
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) {
      final since = _recordingSince;
      if (since == null) return;
      setState(() => _elapsed = DateTime.now().difference(since));
      if (_elapsed >= _maxVoice) _finishRecording();
    });
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
    setState(() => _recordingSince = null);
  }

  Future<void> _cancelRecording() async {
    _stopTicker();
    try {
      await _recorder.cancel();
    } catch (_) {}
  }

  Future<void> _finishRecording() async {
    final since = _recordingSince;
    if (since == null) return;
    final length = DateTime.now().difference(since);
    _stopTicker();
    String? path;
    VoiceNote? note;
    try {
      path = await _recorder.stop();
      if (path == null || path.isEmpty || length < _minVoice) return;
      final bytes = await readRecording(path);
      note = VoiceNote(
        fileName: 'voice.$_extension',
        durationMs: length.inMilliseconds,
        path: bytes == null ? path : null,
        bytes: bytes,
      );
    } catch (error) {
      debugPrint('Voice recording failed to stop: $error');
      if (mounted) {
        showSbToast(
          context,
          AppLocalizations.of(context).chatRecordFailed,
          kind: SbToastKind.error,
        );
      }
    } finally {
      if (note == null && path != null) unawaited(discardRecording(path));
    }
    if (note == null) return;
    await widget.onSendVoice(note);
    unawaited(discardRecording(path!));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return PopScope(
      canPop: !_showEmoji,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _showEmoji) setState(() => _showEmoji = false);
      },
      child: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.mist)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpace.xs / 2,
                AppSpace.xs,
                AppSpace.xs,
                AppSpace.xs,
              ),
              child: _recording ? _recordingBar(l10n) : _inputBar(l10n),
            ),
            if (_showEmoji) _emojiPicker(l10n),
          ],
        ),
      ),
    );
  }

  Widget _inputBar(AppLocalizations l10n) {
    final colors = context.colors;
    final busy = widget.sending;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        IconButton(
          tooltip: l10n.chatEmoji,
          onPressed: _toggleEmoji,
          icon: Icon(
            _showEmoji
                ? Icons.keyboard_alt_outlined
                : Icons.emoji_emotions_outlined,
          ),
        ),
        Expanded(
          child: TextField(
            controller: widget.controller,
            focusNode: _focus,
            minLines: 1,
            maxLines: 4,
            maxLength: 1000,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => widget.onSendText(),
            decoration: InputDecoration(
              hintText: l10n.chatInputHint,
              counterText: '',
              filled: true,
              fillColor: colors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.control),
                borderSide: BorderSide(color: colors.mist),
              ),
              suffixIcon: IconButton(
                tooltip: l10n.chatAttach,
                onPressed: busy ? null : widget.onPickDocument,
                icon: const Icon(Icons.attach_file_rounded),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpace.xs),
        if (busy)
          IconButton.filled(
            onPressed: null,
            tooltip: l10n.chatUploading,
            icon: const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          )
        else if (_hasText)
          IconButton.filled(
            tooltip: l10n.chatSend,
            onPressed: widget.onSendText,
            icon: const Icon(Icons.send_rounded),
          )
        else
          IconButton.filled(
            tooltip: l10n.chatRecord,
            onPressed: _startRecording,
            icon: const Icon(Icons.mic_rounded),
          ),
      ],
    );
  }

  Widget _recordingBar(AppLocalizations l10n) {
    final colors = context.colors;
    final text = Theme.of(context).textTheme;
    final ms = _elapsed.inMilliseconds;
    return Row(
      children: [
        IconButton(
          tooltip: l10n.chatCancelRecording,
          onPressed: _cancelRecording,
          icon: Icon(Icons.delete_outline_rounded, color: colors.clay),
        ),
        Expanded(
          child: Row(
            children: [
              _PulsingDot(color: colors.clay),
              const SizedBox(width: AppSpace.xs),
              Text(formatVoiceDuration(ms), style: text.titleMedium),
              const SizedBox(width: AppSpace.xs),
              Flexible(
                child: Text(
                  l10n.chatRecording,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodyMedium,
                ),
              ),
            ],
          ),
        ),
        IconButton.filled(
          tooltip: l10n.chatSendVoice,
          onPressed: _finishRecording,
          icon: const Icon(Icons.send_rounded),
        ),
      ],
    );
  }

  Widget _emojiPicker(AppLocalizations l10n) {
    final colors = context.colors;
    final isApple = defaultTargetPlatform == TargetPlatform.iOS;
    return EmojiPicker(
      textEditingController: widget.controller,
      config: Config(
        height: 280,
        checkPlatformCompatibility: true,
        emojiViewConfig: EmojiViewConfig(
          backgroundColor: colors.bone,
          emojiSizeMax: 28 * (isApple ? 1.2 : 1.0),
          columns: 8,
        ),
        categoryViewConfig: CategoryViewConfig(
          backgroundColor: colors.bone,
          indicatorColor: colors.brass,
          iconColorSelected: colors.brass,
          backspaceColor: colors.brass,
          iconColor: colors.text.withValues(alpha: 0.5),
        ),
        bottomActionBarConfig: const BottomActionBarConfig(enabled: false),
        searchViewConfig: SearchViewConfig(backgroundColor: colors.bone),
      ),
    );
  }
}

class _PulsingDot extends StatefulWidget {
  const _PulsingDot({required this.color});

  final Color color;

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.3, end: 1.0).animate(_controller),
      child: Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
      ),
    );
  }
}
