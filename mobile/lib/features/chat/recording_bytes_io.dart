import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

Future<String> newRecordingPath() async {
  final dir = await getTemporaryDirectory();
  return '${dir.path}/voice-${DateTime.now().millisecondsSinceEpoch}.m4a';
}

Future<Uint8List> readRecording(String path) async {
  final file = File(path);
  final bytes = await file.readAsBytes();
  if (await file.exists()) await file.delete();
  return bytes;
}

Future<void> discardRecording(String? path) async {
  if (path == null || path.isEmpty) return;
  final file = File(path);
  if (await file.exists()) await file.delete();
}
