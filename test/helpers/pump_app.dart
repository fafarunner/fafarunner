// Flutter imports:
import 'package:material_ui/material_ui.dart';

// Package imports:
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';

extension PumpApp on WidgetTester {
  Future<void> pumpApp(Widget widget) {
    return pumpWidget(
      MaterialApp(
        locale: AppLocaleUtils.findDeviceLocale().flutterLocale,
        supportedLocales: AppLocaleUtils.supportedLocales,
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Scaffold(body: widget),
      ),
    );
  }

  Future<void> pumpRoute(Route<dynamic> route) {
    return pumpApp(Navigator(onGenerateRoute: (_) => route));
  }
}
