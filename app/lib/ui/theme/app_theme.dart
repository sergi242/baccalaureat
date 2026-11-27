import 'package:material_ui/material_ui.dart';

/// Vivid, playful theme: purple background, frosted white cards, chunky
/// colored buttons. Text is white on everything except the chunky buttons'
/// light variants.
abstract final class AppColors {
  static const bgTop = Color(0xFF8E52FF);
  static const bgBottom = Color(0xFF5B2BD9);
  static const background = Color(0xFF7040F0);

  /// Solid surface for dialogs, sheets and the navigation bar.
  static const panel = Color(0xFF4F24C2);

  /// Frosted glass on the purple background.
  static const surface = Color(0x26FFFFFF);
  static const surfaceHigh = Color(0x38FFFFFF);
  static const outline = Color(0x40FFFFFF);

  static const violet = Color(0xFFB18CFF);
  static const cyan = Color(0xFF5CE1FF);
  static const pink = Color(0xFFFF6FB5);
  static const green = Color(0xFF7CF08A);
  static const amber = Color(0xFFFFD23F);
  static const orange = Color(0xFFFFA23F);
  static const red = Color(0xFFFF6B6B);
  static const text = Colors.white;
  static const textMuted = Color(0xCCFFFFFF);

  // Chunky button colors: face + darker edge.
  static const greenFace = Color(0xFF63D86B);
  static const greenEdge = Color(0xFF3BA846);

  static const primaryGradient = LinearGradient(
    colors: [Color(0xFFFF6FB5), Color(0xFFFFA23F)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const coolGradient = LinearGradient(
    colors: [Color(0xFF3DD5FF), Color(0xFF4F7BFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const warmGradient = LinearGradient(
    colors: [Color(0xFFFFD23F), Color(0xFFFF9A3C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const greenGradient = LinearGradient(
    colors: [Color(0xFF7CF08A), Color(0xFF2FC46A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const redGradient = LinearGradient(
    colors: [Color(0xFFFF5A5F), Color(0xFFFF2E93)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

/// White label on glass chips, dark label on selected (white) chips.
const _chipLabel = WidgetStateColor.fromMap({
  WidgetState.selected: AppColors.bgBottom,
  WidgetState.any: Colors.white,
});

ThemeData buildTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.background,
        brightness: Brightness.dark,
      ).copyWith(
        primary: Colors.white,
        onPrimary: AppColors.bgBottom,
        secondary: AppColors.amber,
        tertiary: AppColors.pink,
        surface: AppColors.panel,
        error: AppColors.red,
        onSurface: AppColors.text,
      );
  const radius = BorderRadius.all(Radius.circular(20));
  const font = 'Fredoka';
  return ThemeData(
    useMaterial3: true,
    fontFamily: font,
    colorScheme: scheme,
    scaffoldBackgroundColor: Colors.transparent,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      foregroundColor: Colors.white,
      titleTextStyle: TextStyle(
        fontFamily: font,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: AppColors.text,
      ),
    ),
    textTheme: const TextTheme(
      displayLarge: TextStyle(
        fontWeight: FontWeight.w700,
        color: AppColors.text,
      ),
      headlineMedium: TextStyle(
        fontWeight: FontWeight.w700,
        color: AppColors.text,
      ),
      titleLarge: TextStyle(fontWeight: FontWeight.w700, color: AppColors.text),
      titleMedium: TextStyle(
        fontWeight: FontWeight.w600,
        color: AppColors.text,
      ),
      bodyLarge: TextStyle(color: AppColors.text, fontWeight: FontWeight.w500),
      bodyMedium: TextStyle(color: AppColors.text, fontWeight: FontWeight.w500),
      bodySmall: TextStyle(
        color: AppColors.textMuted,
        fontWeight: FontWeight.w500,
      ),
      labelLarge: TextStyle(fontWeight: FontWeight.w600),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceHigh,
      contentPadding: EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: AppColors.outline, width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: Colors.white, width: 2.5),
      ),
      hintStyle: TextStyle(color: Color(0x99FFFFFF)),
      prefixIconColor: Colors.white,
      suffixIconColor: Colors.white,
    ),
    chipTheme: const ChipThemeData(
      backgroundColor: AppColors.surface,
      selectedColor: Colors.white,
      side: BorderSide(color: AppColors.outline, width: 1.5),
      labelStyle: TextStyle(
        fontFamily: font,
        color: _chipLabel,
        fontWeight: FontWeight.w600,
      ),
      secondaryLabelStyle: TextStyle(
        fontFamily: font,
        color: AppColors.bgBottom,
        fontWeight: FontWeight.w700,
      ),
      checkmarkColor: AppColors.bgBottom,
      shape: StadiumBorder(),
      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.panel,
      indicatorColor: Colors.white.withValues(alpha: 0.22),
      iconTheme: const WidgetStatePropertyAll(
        IconThemeData(color: Colors.white),
      ),
      labelTextStyle: const WidgetStatePropertyAll(
        TextStyle(
          fontFamily: font,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: AppColors.panel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(28)),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.panel,
      modalBackgroundColor: AppColors.panel,
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Colors.white,
      contentTextStyle: TextStyle(
        fontFamily: font,
        color: AppColors.bgBottom,
        fontWeight: FontWeight.w600,
      ),
      behavior: SnackBarBehavior.floating,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(Colors.white),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? AppColors.greenFace
            : AppColors.outline,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.bgBottom,
        textStyle: const TextStyle(
          fontFamily: font,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Colors.white,
        textStyle: const TextStyle(
          fontFamily: font,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? Colors.white
              : AppColors.surface,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.bgBottom
              : Colors.white,
        ),
        side: const WidgetStatePropertyAll(
          BorderSide(color: AppColors.outline),
        ),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: Colors.white,
    ),
  );
}
