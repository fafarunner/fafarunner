import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app/app.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:game/game.dart';
import 'package:l10n/l10n.dart';
import 'package:provider/provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:theme/theme.dart';
import 'package:tray/tray.dart';

import 'package:fafarunner/constrants/env.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  final botToastBuilder = BotToastInit();
  final TrayController _controller = TrayController(
    actions: GameTrayActions(),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final themeMode = context.select<SettingsProvider, ThemeMode>(
      (provider) => provider.themeMode,
    );
    final child = DefaultTextStyle.merge(
      style: const TextStyle(
        fontFamily: 'NotoSansSC',
        fontWeight: FontWeight.normal,
      ),
      child: const SelectionArea(child: Menu()),
    );

    return MaterialApp(
      title: t.appName,
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      navigatorKey: AppNavigator.navigatorKey,
      locale: TranslationProvider.of(context).flutterLocale,
      supportedLocales: AppLocaleUtils.supportedLocales,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      navigatorObservers: [
        BotToastNavigatorObserver(),
        if (AppEnv.sentryEnabled) SentryNavigatorObserver(),
      ],
      builder: (BuildContext context, Widget? child) {
        child = botToastBuilder(context, child);
        child = MaterialUiCompatibilityBridge(child: child);
        child = CupertinoUiCompatibilityBridge(child: child);
        return child;
      },
      home: child,
    );
  }
}
