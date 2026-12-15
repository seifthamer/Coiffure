/// Where voice notes are recorded: a temporary file on mobile and desktop,
/// a browser blob URL on the web.
library;

export 'recording_storage_io.dart'
    if (dart.library.js_interop) 'recording_storage_web.dart';
