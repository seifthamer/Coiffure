/// Opens a chat attachment with whatever the platform offers: the system
/// viewer on mobile and desktop, a browser download on the web.
library;

export 'file_opener_io.dart'
    if (dart.library.js_interop) 'file_opener_web.dart';
