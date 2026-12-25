import 'dart:typed_data';

import 'package:dio/dio.dart';

Future<String> newRecordingPath() async => 'voice.webm';

Future<Uint8List> readRecording(String path) async {
  final response = await Dio().get<List<int>>(
    path,
    options: Options(responseType: ResponseType.bytes),
  );
  return Uint8List.fromList(response.data ?? const []);
}

Future<void> discardRecording(String? path) async {}
