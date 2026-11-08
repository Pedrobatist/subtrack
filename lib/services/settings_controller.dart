import 'package:flutter/material.dart';

import 'storage_service.dart';

/// Preferências da app que persistem entre arranques (por agora, o tema).
class SettingsController extends ChangeNotifier {
  SettingsController() {
    final saved = StorageService.settings.get(_themeKey) as String?;
    _themeMode = ThemeMode.values.firstWhere(
      (m) => m.name == saved,
      orElse: () => ThemeMode.system,
    );
  }

  static const _themeKey = 'theme_mode';

  late ThemeMode _themeMode;
  ThemeMode get themeMode => _themeMode;

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await StorageService.settings.put(_themeKey, mode.name);
  }
}
