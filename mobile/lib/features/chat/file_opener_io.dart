import 'package:open_filex/open_filex.dart';

import 'chat_repository.dart';

/// Downloads the file to a temporary folder and hands it to the system.
/// Returns false when no app on the device can open it.
Future<bool> openAttachment(
  ChatRepository repository,
  ChatAttachment attachment,
) async {
  final path = await repository.download(attachment);
  final result = await OpenFilex.open(path, type: attachment.mimeType);
  return result.type == ResultType.done;
}
