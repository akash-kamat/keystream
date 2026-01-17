import 'package:flutter/material.dart';

/// Theme preset definition
class AppThemePreset {
  final String id;
  final String name;
  final bool isDark;
  final Color primary;
  final Color secondary;
  final Color tertiary;
  final Color surface;
  final Color background;
  final Color surfaceContainer;
  final Color onSurface;
  final Color onSurfaceVariant;

  const AppThemePreset({
    required this.id,
    required this.name,
    required this.isDark,
    required this.primary,
    required this.secondary,
    required this.tertiary,
    required this.surface,
    required this.background,
    required this.surfaceContainer,
    required this.onSurface,
    required this.onSurfaceVariant,
  });
}

/// All available theme presets
class AppThemePresets {
  // Light Themes
  static const pureWhite = AppThemePreset(
    id: 'pure_white',
    name: 'Pure White',
    isDark: false,
    primary: Color(0xFF6366F1),
    secondary: Color(0xFF818CF8),
    tertiary: Color(0xFFA5B4FC),
    surface: Color(0xFFFFFFFF),
    background: Color(0xFFF8FAFC),
    surfaceContainer: Color(0xFFF1F5F9),
    onSurface: Color(0xFF0F172A),
    onSurfaceVariant: Color(0xFF64748B),
  );

  static const tealOcean = AppThemePreset(
    id: 'teal_ocean',
    name: 'Teal Ocean',
    isDark: false,
    primary: Color(0xFF0D9488),
    secondary: Color(0xFF14B8A6),
    tertiary: Color(0xFF5EEAD4),
    surface: Color(0xFFFFFFFF),
    background: Color(0xFFF0FDFA),
    surfaceContainer: Color(0xFFCCFBF1),
    onSurface: Color(0xFF134E4A),
    onSurfaceVariant: Color(0xFF5F9EA0),
  );

  static const lavender = AppThemePreset(
    id: 'lavender',
    name: 'Lavender',
    isDark: false,
    primary: Color(0xFF8B5CF6),
    secondary: Color(0xFFA78BFA),
    tertiary: Color(0xFFC4B5FD),
    surface: Color(0xFFFFFFFF),
    background: Color(0xFFFAF5FF),
    surfaceContainer: Color(0xFFF3E8FF),
    onSurface: Color(0xFF3B0764),
    onSurfaceVariant: Color(0xFF7C3AED),
  );

  static const springBlossom = AppThemePreset(
    id: 'spring_blossom',
    name: 'Spring Blossom',
    isDark: false,
    primary: Color(0xFFEC4899),
    secondary: Color(0xFFF472B6),
    tertiary: Color(0xFFFBCFE8),
    surface: Color(0xFFFFFFFF),
    background: Color(0xFFFDF2F8),
    surfaceContainer: Color(0xFFFCE7F3),
    onSurface: Color(0xFF831843),
    onSurfaceVariant: Color(0xFFBE185D),
  );

  static const sunKissed = AppThemePreset(
    id: 'sun_kissed',
    name: 'Sun Kissed',
    isDark: false,
    primary: Color(0xFFF59E0B),
    secondary: Color(0xFFFBBF24),
    tertiary: Color(0xFFFDE68A),
    surface: Color(0xFFFFFFFF),
    background: Color(0xFFFFFBEB),
    surfaceContainer: Color(0xFFFEF3C7),
    onSurface: Color(0xFF78350F),
    onSurfaceVariant: Color(0xFFB45309),
  );

  // Dark Themes
  static const midnightDusk = AppThemePreset(
    id: 'midnight_dusk',
    name: 'Midnight Dusk',
    isDark: true,
    primary: Color(0xFF818CF8),
    secondary: Color(0xFFA5B4FC),
    tertiary: Color(0xFFC7D2FE),
    surface: Color(0xFF1E1B4B),
    background: Color(0xFF0F0D24),
    surfaceContainer: Color(0xFF312E81),
    onSurface: Color(0xFFF1F5F9),
    onSurfaceVariant: Color(0xFFA5B4FC),
  );

  static const dark = AppThemePreset(
    id: 'dark',
    name: 'Dark',
    isDark: true,
    primary: Color(0xFF6366F1),
    secondary: Color(0xFF818CF8),
    tertiary: Color(0xFFA5B4FC),
    surface: Color(0xFF1A1A1A),
    background: Color(0xFF0A0A0A),
    surfaceContainer: Color(0xFF262626),
    onSurface: Color(0xFFF5F5F5),
    onSurfaceVariant: Color(0xFFA3A3A3),
  );

  static const amoled = AppThemePreset(
    id: 'amoled',
    name: 'AMOLED Black',
    isDark: true,
    primary: Color(0xFF22C55E),
    secondary: Color(0xFF4ADE80),
    tertiary: Color(0xFF86EFAC),
    surface: Color(0xFF000000),
    background: Color(0xFF000000),
    surfaceContainer: Color(0xFF171717),
    onSurface: Color(0xFFFFFFFF),
    onSurfaceVariant: Color(0xFF737373),
  );

  static const violet = AppThemePreset(
    id: 'violet',
    name: 'Violet Night',
    isDark: true,
    primary: Color(0xFFA855F7),
    secondary: Color(0xFFC084FC),
    tertiary: Color(0xFFD8B4FE),
    surface: Color(0xFF2E1065),
    background: Color(0xFF1A0A2E),
    surfaceContainer: Color(0xFF581C87),
    onSurface: Color(0xFFFAF5FF),
    onSurfaceVariant: Color(0xFFC4B5FD),
  );

  static const forestNight = AppThemePreset(
    id: 'forest_night',
    name: 'Forest Night',
    isDark: true,
    primary: Color(0xFF10B981),
    secondary: Color(0xFF34D399),
    tertiary: Color(0xFF6EE7B7),
    surface: Color(0xFF064E3B),
    background: Color(0xFF022C22),
    surfaceContainer: Color(0xFF065F46),
    onSurface: Color(0xFFECFDF5),
    onSurfaceVariant: Color(0xFF6EE7B7),
  );

  static const rosewood = AppThemePreset(
    id: 'rosewood',
    name: 'Rosewood',
    isDark: true,
    primary: Color(0xFFF43F5E),
    secondary: Color(0xFFFB7185),
    tertiary: Color(0xFFFDA4AF),
    surface: Color(0xFF4C0519),
    background: Color(0xFF1C0A0D),
    surfaceContainer: Color(0xFF881337),
    onSurface: Color(0xFFFFF1F2),
    onSurfaceVariant: Color(0xFFFDA4AF),
  );

  static List<AppThemePreset> get lightThemes => [
    pureWhite,
    tealOcean,
    lavender,
    springBlossom,
    sunKissed,
  ];

  static List<AppThemePreset> get darkThemes => [
    dark,
    midnightDusk,
    amoled,
    violet,
    forestNight,
    rosewood,
  ];

  static List<AppThemePreset> get all => [...lightThemes, ...darkThemes];

  static AppThemePreset getById(String id) {
    return all.firstWhere((t) => t.id == id, orElse: () => pureWhite);
  }
}

/// Main app theme generator
class AppTheme {
  static ThemeData fromPreset(AppThemePreset preset) {
    final colorScheme = ColorScheme(
      brightness: preset.isDark ? Brightness.dark : Brightness.light,
      primary: preset.primary,
      onPrimary: preset.isDark ? Colors.black : Colors.white,
      secondary: preset.secondary,
      onSecondary: preset.isDark ? Colors.black : Colors.white,
      tertiary: preset.tertiary,
      onTertiary: preset.isDark ? Colors.black : Colors.white,
      error: const Color(0xFFEF4444),
      onError: Colors.white,
      surface: preset.surface,
      onSurface: preset.onSurface,
      onSurfaceVariant: preset.onSurfaceVariant,
      surfaceContainerHighest: preset.surfaceContainer,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      brightness: preset.isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: preset.background,

      // AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: preset.surface,
        foregroundColor: preset.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        surfaceTintColor: preset.primary.withValues(alpha: 0.05),
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: preset.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),

      // Cards
      cardTheme: CardThemeData(
        color: preset.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: preset.onSurfaceVariant.withValues(alpha: 0.1),
          ),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      ),

      // Buttons
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: preset.primary,
          foregroundColor: preset.isDark ? Colors.black : Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: preset.primary,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          side: BorderSide(color: preset.primary.withValues(alpha: 0.5)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: preset.primary,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),

      // FAB
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: preset.primary,
        foregroundColor: preset.isDark ? Colors.black : Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),

      // Input
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: preset.surfaceContainer.withValues(alpha: 0.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: preset.onSurfaceVariant.withValues(alpha: 0.2),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: preset.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        labelStyle: TextStyle(color: preset.onSurfaceVariant),
        hintStyle: TextStyle(
          color: preset.onSurfaceVariant.withValues(alpha: 0.6),
        ),
      ),

      // Slider
      sliderTheme: SliderThemeData(
        activeTrackColor: preset.primary,
        inactiveTrackColor: preset.onSurfaceVariant.withValues(alpha: 0.2),
        thumbColor: preset.primary,
        overlayColor: preset.primary.withValues(alpha: 0.12),
        trackHeight: 4,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
      ),

      // Switch
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return preset.primary;
          }
          return preset.onSurfaceVariant;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return preset.primary.withValues(alpha: 0.4);
          }
          return preset.onSurfaceVariant.withValues(alpha: 0.2);
        }),
      ),

      // Bottom Sheet
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: preset.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),

      // Dialog
      dialogTheme: DialogThemeData(
        backgroundColor: preset.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: TextStyle(
          color: preset.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),

      // Snackbar
      snackBarTheme: SnackBarThemeData(
        backgroundColor: preset.isDark
            ? preset.surfaceContainer
            : preset.onSurface,
        contentTextStyle: TextStyle(
          color: preset.isDark ? preset.onSurface : preset.surface,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),

      // Divider
      dividerTheme: DividerThemeData(
        color: preset.onSurfaceVariant.withValues(alpha: 0.15),
        thickness: 1,
      ),

      // List Tile
      listTileTheme: ListTileThemeData(
        iconColor: preset.onSurfaceVariant,
        textColor: preset.onSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),

      // Icon
      iconTheme: IconThemeData(color: preset.onSurfaceVariant),

      // Progress Indicator
      progressIndicatorTheme: ProgressIndicatorThemeData(color: preset.primary),

      // Text
      textTheme: TextTheme(
        displayLarge: TextStyle(
          color: preset.onSurface,
          fontWeight: FontWeight.w700,
        ),
        displayMedium: TextStyle(
          color: preset.onSurface,
          fontWeight: FontWeight.w600,
        ),
        displaySmall: TextStyle(
          color: preset.onSurface,
          fontWeight: FontWeight.w600,
        ),
        headlineLarge: TextStyle(
          color: preset.onSurface,
          fontWeight: FontWeight.w600,
        ),
        headlineMedium: TextStyle(
          color: preset.onSurface,
          fontWeight: FontWeight.w600,
        ),
        headlineSmall: TextStyle(
          color: preset.onSurface,
          fontWeight: FontWeight.w600,
        ),
        titleLarge: TextStyle(
          color: preset.onSurface,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: TextStyle(
          color: preset.onSurface,
          fontWeight: FontWeight.w500,
        ),
        titleSmall: TextStyle(
          color: preset.onSurface,
          fontWeight: FontWeight.w500,
        ),
        bodyLarge: TextStyle(color: preset.onSurface),
        bodyMedium: TextStyle(color: preset.onSurface),
        bodySmall: TextStyle(color: preset.onSurfaceVariant),
        labelLarge: TextStyle(
          color: preset.onSurface,
          fontWeight: FontWeight.w600,
        ),
        labelMedium: TextStyle(color: preset.onSurfaceVariant),
        labelSmall: TextStyle(color: preset.onSurfaceVariant),
      ),
    );
  }
}
