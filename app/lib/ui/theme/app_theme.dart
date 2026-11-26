import 'package:material_ui/material_ui.dart';

/// Neon, competitive dark theme.
abstract final class AppColors {
  static const background = Color(0xFF0B0D1A);
  static const surface = Color(0xFF151933);
  static const surfaceHigh = Color(0xFF1E2347);
  static const outline = Color(0xFF2C3263);
  static const violet = Color(0xFF7C4DFF);
  static const cyan = Color(0xFF00E5FF);
  static const pink = Color(0xFFFF2E93);
  static const green = Color(0xFF00E676);
  static const amber = Color(0xFFFFC400);
  static const red = Color(0xFFFF5252);
  static const text = Color(0xFFF1F3FF);
  static const textMuted = Color(0xFF9AA0C8);

  static const primaryGradient = LinearGradient(
    colors: [violet, pink],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const coolGradient = LinearGradient(
    colors: [Color(0xFF3D5AFE), cyan],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const warmGradient = LinearGradient(
    colors: [Color(0xFFFF6D00), amber],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const greenGradient = LinearGradient(
    colors: [Color(0xFF00C853), Color(0xFF64FFDA)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const redGradient = LinearGradient(
    colors: [Color(0xFFD50000), pink],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

ThemeData buildTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.violet,
        brightness: Brightness.dark,
      ).copyWith(
        primary: AppColors.violet,
        secondary: AppColors.cyan,
        tertiary: AppColors.pink,
        surface: AppColors.surface,
        error: AppColors.red,
        onSurface: AppColors.text,
      );
  const radius = BorderRadius.all(Radius.circular(18));
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: AppColors.text,
        letterSpacing: 0.5,
      ),
    ),
    textTheme: const TextTheme(
      displayLarge: TextStyle(
        fontWeight: FontWeight.w900,
        color: AppColors.text,
      ),
      headlineMedium: TextStyle(
        fontWeight: FontWeight.w900,
        color: AppColors.text,
      ),
      titleLarge: TextStyle(fontWeight: FontWeight.w800, color: AppColors.text),
      titleMedium: TextStyle(
        fontWeight: FontWeight.w700,
        color: AppColors.text,
      ),
      bodyLarge: TextStyle(color: AppColors.text),
      bodyMedium: TextStyle(color: AppColors.text),
      bodySmall: TextStyle(color: AppColors.textMuted),
      labelLarge: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.5),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceHigh,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: AppColors.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: AppColors.cyan, width: 2),
      ),
      hintStyle: TextStyle(color: AppColors.textMuted),
    ),
    chipTheme: const ChipThemeData(
      backgroundColor: AppColors.surfaceHigh,
      selectedColor: AppColors.violet,
      side: BorderSide(color: AppColors.outline),
      labelStyle: TextStyle(color: AppColors.text, fontWeight: FontWeight.w600),
      checkmarkColor: Colors.white,
      shape: StadiumBorder(),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.violet.withValues(alpha: 0.35),
      labelTextStyle: const WidgetStatePropertyAll(
        TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
      ),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: radius),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColors.surfaceHigh,
      contentTextStyle: TextStyle(color: AppColors.text),
      behavior: SnackBarBehavior.floating,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(Colors.white),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? AppColors.violet
            : AppColors.outline,
      ),
    ),
  );
}
