/// Support for doing something awesome.
///
/// More dartdocs go here.
library;

export 'src/enums.dart';
export 'src/tray_actions.dart';
export 'src/tray_non_web.dart'
    if (dart.library.html) 'src/tray_web.dart';
