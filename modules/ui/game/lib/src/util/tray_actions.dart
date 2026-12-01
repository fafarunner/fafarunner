import 'package:tray/tray.dart';

import 'dialogs.dart';

/// 把 game 模块的设置弹窗适配成托盘模块定义的扩展点。
class GameTrayActions implements TrayMenuActions {
  @override
  void openSettings() {
    Dialogs.showSettingsModal(shortKeyShown: false);
  }
}
