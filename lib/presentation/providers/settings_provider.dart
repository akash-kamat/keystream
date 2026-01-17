import 'package:flutter/material.dart';
import '../../data/services/local_storage_service.dart';
import '../theme/app_theme.dart';
import '../../core/utils/haptics_service.dart';

/// Reader background presets
class ReaderBackground {
  final String name;
  final Color color;
  const ReaderBackground(this.name, this.color);
}

const readerBackgrounds = [
  ReaderBackground('Black', Color(0xFF000000)),
  ReaderBackground('Dark', Color(0xFF1A1A1A)),
  ReaderBackground('Slate', Color(0xFF1E293B)),
  ReaderBackground('Navy', Color(0xFF0F172A)),
  ReaderBackground('Sepia', Color(0xFF2C2416)),
];

/// Typography presets
class TypographyPreset {
  final String name;
  final String fontFamily;
  const TypographyPreset(this.name, this.fontFamily);
}

const typographyPresets = [
  TypographyPreset('System', ''),
  TypographyPreset('Serif', 'serif'),
  TypographyPreset('Mono', 'monospace'),
];

/// Provider for app settings and theme management
class SettingsProvider extends ChangeNotifier {
  final LocalStorageService _storage;

  // Theme
  String _themePresetId = 'pure_white';
  bool _followSystemTheme = true;

  // Reader Settings
  Color _readerBackground = const Color(0xFF000000);
  String _typography = '';
  bool _crosshairEnabled = false;
  String _layout = 'horizontal';
  String _spacing = 'normal';

  // Playback
  int _defaultWpm = 360;
  String _readerHapticsStrength = 'subtle';

  SettingsProvider({required LocalStorageService storage})
    : _storage = storage {
    _loadSettings();
  }

  // Getters
  String get themePresetId => _themePresetId;
  bool get followSystemTheme => _followSystemTheme;
  AppThemePreset get currentThemePreset =>
      AppThemePresets.getById(_themePresetId);
  Color get accentColor => currentThemePreset.primary;

  Color get readerBackground => _readerBackground;
  String get typography => _typography;
  bool get crosshairEnabled => _crosshairEnabled;
  String get layout => _layout;
  String get spacing => _spacing;
  int get defaultWpm => _defaultWpm;
  String get readerHapticsStrength => _readerHapticsStrength;

  double get spacingMultiplier {
    switch (_spacing) {
      case 'compact':
        return 0.7;
      case 'relaxed':
        return 1.4;
      default:
        return 1.0;
    }
  }

  ThemeData getTheme(Brightness brightness) {
    if (_followSystemTheme) {
      // Auto-select a matching theme based on system brightness
      final preset = brightness == Brightness.dark
          ? AppThemePresets.dark
          : AppThemePresets.pureWhite;
      return AppTheme.fromPreset(preset);
    }
    return AppTheme.fromPreset(currentThemePreset);
  }

  ThemeMode get themeMode {
    if (_followSystemTheme) return ThemeMode.system;
    return currentThemePreset.isDark ? ThemeMode.dark : ThemeMode.light;
  }

  // Setters
  void setThemePreset(String id) {
    _themePresetId = id;
    _followSystemTheme = false;
    _storage.setThemePresetId(id);
    _storage.setFollowSystemTheme(false);
    notifyListeners();
  }

  void setFollowSystemTheme(bool follow) {
    _followSystemTheme = follow;
    _storage.setFollowSystemTheme(follow);
    notifyListeners();
  }

  void setReaderBackground(Color color) {
    _readerBackground = color;
    _storage.setReaderBackground(color.toARGB32());
    notifyListeners();
  }

  void setTypography(String font) {
    _typography = font;
    _storage.setTypography(font);
    notifyListeners();
  }

  void setCrosshairEnabled(bool enabled) {
    _crosshairEnabled = enabled;
    _storage.setCrosshairEnabled(enabled);
    notifyListeners();
  }

  void setLayout(String layout) {
    _layout = layout;
    _storage.setLayout(layout);
    notifyListeners();
  }

  void setSpacing(String spacing) {
    _spacing = spacing;
    _storage.setSpacing(spacing);
    notifyListeners();
  }

  void setDefaultWpm(int wpm) {
    _defaultWpm = wpm.clamp(60, 800);
    _storage.setDefaultWpm(_defaultWpm);
    notifyListeners();
  }

  void setReaderHapticsStrength(String strength) {
    _readerHapticsStrength = strength;
    _storage.setReaderHapticsStrength(strength);
    HapticsService.setGlobalStrength(
      HapticsStrengthX.fromId(strength),
    );
    notifyListeners();
  }

  void _loadSettings() {
    _themePresetId = _storage.getThemePresetId();
    _followSystemTheme = _storage.getFollowSystemTheme();
    _readerBackground = Color(_storage.getReaderBackground());
    _typography = _storage.getTypography();
    _crosshairEnabled = _storage.getCrosshairEnabled();
    _layout = _storage.getLayout();
    _spacing = _storage.getSpacing();
    _defaultWpm = _storage.getDefaultWpm();
    _readerHapticsStrength = _storage.getReaderHapticsStrength();
    HapticsService.setGlobalStrength(
      HapticsStrengthX.fromId(_readerHapticsStrength),
    );
  }
}
