// The example shows the deprecated 0.5.x compatible API on purpose.
// ignore_for_file: deprecated_member_use, deprecated_member_use_from_same_package

import 'dart:async';

import 'package:app/app.dart';
import 'package:flutter/widgets.dart';
import 'package:l10n/l10n.dart';
import 'package:shared/shared.dart';
import 'package:tray_manager/legacy.dart';

import '../gen/assets.gen.dart';
import 'enums.dart';
import 'tray_actions.dart';

final kColourIcon = Assets.logo.trayLogo.keyName;
final kDefaultTooltip = t.appName;

/// Every `trayManager` call the example makes, in one place.
///
/// The compatibility API has no getters, so the controller remembers what it
/// last asked for; the chips in the window show that, and [bounds] is the one
/// value read back from the system.
class TrayController extends ChangeNotifier with TrayListener {
  /// [autoCreate] false leaves the tray alone, for rendering the window in a
  /// test, where there is no native library to call.
  TrayController({
    bool autoCreate = true,
    this.actions,
  }) {
    if (isDesktop) {
      trayManager.addListener(this);
      if (autoCreate) create();
    }
  }

  /// 托盘菜单动作的扩展点，由接入托盘的上层模块注入。
  final TrayMenuActions? actions;

  bool created = false;
  String iconPath = kColourIcon;
  bool isTemplate = false;
  int iconSize = 18;
  TrayIconPosition iconPosition = TrayIconPosition.left;
  String title = '';
  String tooltip = kDefaultTooltip;
  bool notifications = true;
  Rect? bounds;

  String lastEvent = 'No events yet';
  final List<String> log = <String>[];

  /// Windows tray icons have no title; `setTitle` is accepted and ignored.
  static bool get titleSupported => !isWindows;

  /// Template images, icon sizes and icon positions are macOS concepts.
  static bool get iconLayoutSupported => isMacOS;

  /// A Linux tray icon is drawn by the shell: it has no bounds to ask for and
  /// only the shell can open its menu.
  static bool get boundsSupported => !isLinux;

  static bool get popUpSupported => !isLinux;

  // ---------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------

  Future<void> create() async {
    await _applyIcon();
    await trayManager.setToolTip(tooltip);
    if (title.isNotEmpty) await trayManager.setTitle(title);
    await trayManager.setContextMenu(_buildMenu());
    created = true;
    _log('create  setIcon + setToolTip + setContextMenu');
    await refreshBounds();
  }

  Future<void> destroy() async {
    await trayManager.destroy();
    created = false;
    bounds = null;
    _log('destroy');
  }

  @override
  void dispose() {
    if (isDesktop) {
      trayManager.removeListener(this);
      trayManager.destroy();
    }
    super.dispose();
  }

  // ---------------------------------------------------------------------
  // Properties
  // ---------------------------------------------------------------------

  Future<void> setIcon(String path) async {
    iconPath = path;
    await _applyIcon();
    _log('setIcon  $path');
  }

  Future<void> setTemplate(bool value) async {
    isTemplate = value;
    await _applyIcon();
    _log('setIcon  isTemplate: $value');
  }

  Future<void> setIconSize(int value) async {
    iconSize = value;
    await _applyIcon();
    _log('setIcon  iconSize: $value');
    await refreshBounds();
  }

  Future<void> setIconPosition(TrayIconPosition value) async {
    iconPosition = value;
    await trayManager.setIconPosition(value);
    _log('setIconPosition  ${value.name}');
  }

  Future<void> setTitle(String value) async {
    title = value;
    await trayManager.setTitle(value);
    _log('setTitle  "$value"');
    await refreshBounds();
  }

  Future<void> setToolTip(String value) async {
    tooltip = value;
    await trayManager.setToolTip(value);
    _log('setToolTip  "${value.replaceAll('\n', r'\n')}"');
  }

  Future<void> popUpContextMenu() async {
    await trayManager.popUpContextMenu();
    _log('popUpContextMenu');
  }

  Future<void> refreshBounds() async {
    if (!created || !boundsSupported) return;
    // The menu bar lays the item out again after a change; ask afterwards.
    await Future<void>.delayed(const Duration(milliseconds: 200));
    bounds = await trayManager.getBounds();
    notifyListeners();
  }

  Future<void> _applyIcon() {
    return trayManager.setIcon(
      iconPath,
      isTemplate: isTemplate,
      iconSize: iconSize,
      iconPosition: iconPosition,
    );
  }

  // ---------------------------------------------------------------------
  // Context menu
  // ---------------------------------------------------------------------

  Menu _buildMenu() {
    return Menu(
      items: [
        MenuItem(key: Menus.settings.name, label: t.tray.settings),
        MenuItem.separator(),
        MenuItem(key: Menus.exit.name, label: t.tray.exit),
      ],
    );
  }

  // ---------------------------------------------------------------------
  // TrayListener
  // ---------------------------------------------------------------------

  @override
  void onTrayIconMouseDown() {
    _event('onTrayIconMouseDown');
  }

  @override
  void onTrayIconRightMouseDown() {
    _event('onTrayIconRightMouseDown');
    // The 0.5.x idiom: the app opens the menu itself on a right click.
    if (popUpSupported) trayManager.popUpContextMenu();
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    _event('onTrayMenuItemClick  ${menuItem.key}');

    if (menuItem.key == Menus.settings.name) {
      actions?.openSettings();
    } else if (menuItem.key == Menus.exit.name) {
      exitApp();
    }
  }

  // ---------------------------------------------------------------------
  // Log
  // ---------------------------------------------------------------------

  void clearLog() {
    log.clear();
    lastEvent = 'No events yet';
    notifyListeners();
  }

  /// Records a listener callback; also what a preview fills the footer with.
  void recordEvent(String text) => _event(text);

  void _event(String text) {
    lastEvent = text;
    _log(text);
  }

  void _log(String text) {
    final now = DateTime.now();
    String two(int value) => value.toString().padLeft(2, '0');
    log.insert(
      0,
      '${two(now.hour)}:${two(now.minute)}:${two(now.second)}  $text',
    );
    if (log.length > 50) log.removeLast();
    notifyListeners();
  }
}
