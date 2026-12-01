/// 托盘菜单动作的扩展点，由接入托盘的上层模块实现并注入。
abstract interface class TrayMenuActions {
  /// 点击托盘「设置」菜单项时调用。
  void openSettings();
}
