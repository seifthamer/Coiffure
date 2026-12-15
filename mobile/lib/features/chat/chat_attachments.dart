import 'dart:async';

import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/network/api_exception.dart';
import '../../core/widgets/sb_toast.dart';
import 'chat_repository.dart';
import 'file_opener.dart';

void _showError(BuildContext context, Object error) {
  final l10n = AppLocalizations.of(context);
  showSbToast(context, apiErrorText(l10n, error), kind: SbToastKind.error);
}

/// Play / pause and progress for a voice note inside a bubble.
class VoiceNotePlayer extends ConsumerStatefulWidget {
  const VoiceNotePlayer({
    required this.attachment,
    required this.foreground,
    super.key,
  });

  final ChatAttachment attachment;
  final Color foreground;

  @override
  ConsumerState<VoiceNotePlayer> createState() => _VoiceNotePlayerState();
}

class _VoiceNotePlayerState extends ConsumerState<VoiceNotePlayer> {
  AudioPlayer? _player;
  final _subs = <StreamSubscription<Object?>>[];
  var _state = PlayerState.stopped;
  var _position = Duration.zero;
  Duration? _duration;
  var _loading = false;

  @override
  void initState() {
    super.initState();
    final ms = widget.attachment.durationMs;
    if (ms != null) _duration = Duration(milliseconds: ms);
  }

  @override
  void dispose() {
    for (final sub in _subs) {
      sub.cancel();
    }
    _player?.dispose();
    super.dispose();
  }

  Future<AudioPlayer> _ensurePlayer() async {
    final existing = _player;
    if (existing != null) return existing;
    final repository = ref.read(chatRepositoryProvider);
    // The web has no file system: play straight from memory there.
    final Source source = kIsWeb
        ? BytesSource(
            await repository.downloadBytes(widget.attachment),
            mimeType: widget.attachment.mimeType,
          )
        : DeviceFileSource(await repository.download(widget.attachment));
    final player = AudioPlayer();
    _subs
      ..add(
        player.onPlayerStateChanged.listen((state) {
          if (mounted) setState(() => _state = state);
        }),
      )
      ..add(
        player.onPositionChanged.listen((position) {
          if (mounted) setState(() => _position = position);
        }),
      )
      ..add(
        player.onDurationChanged.listen((duration) {
          if (mounted && duration > Duration.zero) {
            setState(() => _duration = duration);
          }
        }),
      )
      ..add(
        player.onPlayerComplete.listen((_) {
          if (mounted) setState(() => _position = Duration.zero);
        }),
      );
    await player.setReleaseMode(ReleaseMode.stop);
    await player.setSource(source);
    _player = player;
    return player;
  }

  Future<void> _toggle() async {
    if (_loading) return;
    if (_state == PlayerState.playing) {
      await _player?.pause();
      return;
    }
    setState(() => _loading = true);
    try {
      final player = await _ensurePlayer();
      await player.resume();
    } catch (error) {
      if (mounted) _showError(context, error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _seek(double fraction) async {
    final total = _duration;
    final player = _player;
    if (total == null || player == null) return;
    await player.seek(total * fraction);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final fg = widget.foreground;
    final total = _duration ?? Duration.zero;
    final playing = _state == PlayerState.playing;
    final progress = total.inMilliseconds == 0
        ? 0.0
        : (_position.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0);
    final shown = playing || _position > Duration.zero ? _position : total;
    return SizedBox(
      width: 220,
      child: Row(
        children: [
          SizedBox.square(
            dimension: 40,
            child: _loading
                ? Padding(
                    padding: const EdgeInsets.all(10),
                    child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                  )
                : IconButton(
                    padding: EdgeInsets.zero,
                    tooltip: playing ? l10n.chatPause : l10n.chatPlay,
                    onPressed: _toggle,
                    icon: Icon(
                      playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      color: fg,
                      size: 30,
                    ),
                  ),
          ),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 3,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                overlayShape: SliderComponentShape.noOverlay,
                activeTrackColor: fg,
                inactiveTrackColor: fg.withValues(alpha: 0.3),
                thumbColor: fg,
              ),
              child: Slider(
                value: progress,
                onChanged: _player == null ? null : _seek,
                semanticFormatterCallback: (_) => l10n.chatVoiceMessage,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            formatVoiceDuration(shown.inMilliseconds),
            style: text.bodySmall?.copyWith(color: fg),
          ),
        ],
      ),
    );
  }
}

/// A document in a bubble: tap to download it and open it with the system.
class DocumentTile extends ConsumerStatefulWidget {
  const DocumentTile({
    required this.attachment,
    required this.foreground,
    super.key,
  });

  final ChatAttachment attachment;
  final Color foreground;

  @override
  ConsumerState<DocumentTile> createState() => _DocumentTileState();
}

class _DocumentTileState extends ConsumerState<DocumentTile> {
  var _opening = false;

  Future<void> _open() async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      final opened = await openAttachment(
        ref.read(chatRepositoryProvider),
        widget.attachment,
      );
      if (!opened && mounted) {
        showSbToast(
          context,
          AppLocalizations.of(context).chatOpenFileFailed,
          kind: SbToastKind.error,
        );
      }
    } catch (error) {
      if (mounted) _showError(context, error);
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final fg = widget.foreground;
    final file = widget.attachment;
    return InkWell(
      onTap: _open,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: fg.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: 36,
              child: _opening
                  ? Padding(
                      padding: const EdgeInsets.all(8),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: fg,
                      ),
                    )
                  : Icon(_iconFor(file), color: fg, size: 32),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    file.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodyMedium?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    _formatSize(file.size),
                    style: text.bodySmall?.copyWith(
                      color: fg.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static IconData _iconFor(ChatAttachment file) {
    final type = file.mimeType;
    if (file.isImage) return Icons.image_outlined;
    if (type == 'application/pdf') return Icons.picture_as_pdf_outlined;
    if (type.startsWith('audio/')) return Icons.audio_file_outlined;
    if (type.contains('sheet') ||
        type.contains('excel') ||
        type == 'text/csv') {
      return Icons.table_chart_outlined;
    }
    return Icons.description_outlined;
  }

  static String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

/// Image bytes by attachment id, shared by the bubble and the viewer.
final chatImageProvider = FutureProvider.autoDispose
    .family<Uint8List, ChatAttachment>((ref, attachment) {
      ref.keepAlive();
      return ref.read(chatRepositoryProvider).downloadBytes(attachment);
    });

/// A picture sent in the chat: a preview in the bubble, full screen on tap.
class ImageAttachment extends ConsumerWidget {
  const ImageAttachment({
    required this.attachment,
    required this.foreground,
    super.key,
  });

  final ChatAttachment attachment;
  final Color foreground;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final image = ref.watch(chatImageProvider(attachment));
    final radius = BorderRadius.circular(12);
    return image.when(
      loading: () => _frame(
        radius,
        Center(
          child: SizedBox.square(
            dimension: 24,
            child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
          ),
        ),
      ),
      // Formats the device cannot draw (HEIC in most browsers) or a failed
      // download fall back to the document card, which still saves the file.
      error: (_, _) =>
          DocumentTile(attachment: attachment, foreground: foreground),
      data: (bytes) => Semantics(
        image: true,
        label: attachment.name,
        button: true,
        child: InkWell(
          borderRadius: radius,
          onTap: () => _openViewer(context, bytes),
          child: ClipRRect(
            borderRadius: radius,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 240, maxHeight: 280),
              child: Image.memory(
                bytes,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => DocumentTile(
                  attachment: attachment,
                  foreground: foreground,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _frame(BorderRadius radius, Widget child) {
    return Container(
      width: 200,
      height: 150,
      decoration: BoxDecoration(
        color: foreground.withValues(alpha: 0.08),
        borderRadius: radius,
      ),
      child: child,
    );
  }

  void _openViewer(BuildContext context, Uint8List bytes) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => _ImageViewer(attachment: attachment, bytes: bytes),
      ),
    );
  }
}

class _ImageViewer extends ConsumerWidget {
  const _ImageViewer({required this.attachment, required this.bytes});

  final ChatAttachment attachment;
  final Uint8List bytes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(attachment.name, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: l10n.chatDownload,
            icon: const Icon(Icons.download_rounded),
            onPressed: () async {
              try {
                await openAttachment(
                  ref.read(chatRepositoryProvider),
                  attachment,
                );
              } catch (error) {
                if (context.mounted) _showError(context, error);
              }
            },
          ),
        ],
      ),
      body: InteractiveViewer(
        maxScale: 5,
        child: Center(child: Image.memory(bytes)),
      ),
    );
  }
}
