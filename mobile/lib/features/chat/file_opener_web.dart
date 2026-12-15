import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'chat_repository.dart';

/// Fetches the file with the user's session and lets the browser save it.
Future<bool> openAttachment(
  ChatRepository repository,
  ChatAttachment attachment,
) async {
  final bytes = await repository.downloadBytes(attachment);
  final blob = web.Blob(
    [bytes.toJS].toJS,
    web.BlobPropertyBag(type: attachment.mimeType),
  );
  final url = web.URL.createObjectURL(blob);
  final link = web.HTMLAnchorElement()
    ..href = url
    ..download = attachment.name
    ..style.display = 'none';
  web.document.body?.append(link);
  link.click();
  link.remove();
  // Give the browser time to start the download before freeing the blob.
  Future<void>.delayed(
    const Duration(minutes: 1),
    () => web.URL.revokeObjectURL(url),
  );
  return true;
}
