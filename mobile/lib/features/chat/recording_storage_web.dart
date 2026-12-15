import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// The browser recorder ignores the path and returns a blob URL instead.
Future<String> newRecordingPath(String extension) async => '';

/// Reads the blob the browser recorder produced.
Future<Uint8List?> readRecording(String url) async {
  final response = await web.window.fetch(url.toJS).toDart;
  final buffer = await response.arrayBuffer().toDart;
  return buffer.toDart.asUint8List();
}

Future<void> discardRecording(String url) async {
  if (url.startsWith('blob:')) web.URL.revokeObjectURL(url);
}
