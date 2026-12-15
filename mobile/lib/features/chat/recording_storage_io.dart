import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

/// A fresh file path for a recording with the given extension.
Future<String> newRecordingPath(String extension) async {
  final dir = await getTemporaryDirectory();
  return '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.$extension';
}

/// The recorded audio. On this platform the upload reads the file itself,
/// so this returns null.
Future<Uint8List?> readRecording(String path) async => null;

Future<void> discardRecording(String path) async {
  try {
    await File(path).delete();
  } catch (_) {}
}
