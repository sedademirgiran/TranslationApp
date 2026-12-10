import 'package:material_ui/material_ui.dart';

/// "Klasik sözlük" görünümü: krem kâğıt zemin, lacivert ana renk, bordo vurgu.
/// Kelimeler ve başlıklar basılı sözlüklerdeki gibi serif (Libre Baskerville),
/// arayüz metinleri sistem yazı tipiyle gösterilir.
class AppTheme {
  AppTheme._();

  static const String serif = 'LibreBaskerville';

  static const Color navy = Color(0xFF1F3A5F);
  static const Color burgundy = Color(0xFF8C2F39);
  static const Color paper = Color(0xFFFBF7EF);
  static const Color cream = Color(0xFFF6EBD5);

  static const ColorScheme _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: navy,
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFDCE4EF),
    onPrimaryContainer: Color(0xFF0F2440),
    secondary: burgundy,
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFF3DDDD),
    onSecondaryContainer: Color(0xFF4A1219),
    tertiary: Color(0xFF6B5B3E),
    onTertiary: Colors.white,
    tertiaryContainer: Color(0xFFEFE4CC),
    onTertiaryContainer: Color(0xFF2E2414),
    error: Color(0xFFB3261E),
    onError: Colors.white,
    errorContainer: Color(0xFFF9DEDC),
    onErrorContainer: Color(0xFF410E0B),
    surface: paper,
    onSurface: Color(0xFF1E1B16),
    onSurfaceVariant: Color(0xFF5C564B),
    surfaceContainerLowest: Color(0xFFFFFDF8),
    surfaceContainerLow: Color(0xFFF7F2E7),
    surfaceContainer: Color(0xFFF3EDE0),
    surfaceContainerHigh: Color(0xFFEEE7D8),
    surfaceContainerHighest: Color(0xFFE8E0CF),
    outline: Color(0xFFA79E8C),
    outlineVariant: Color(0xFFDDD4C2),
    inverseSurface: Color(0xFF33302A),
    onInverseSurface: Color(0xFFF6F0E4),
    inversePrimary: Color(0xFFA9C2E3),
    shadow: Colors.black,
    scrim: Colors.black,
  );

  static const ColorScheme _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFA9C2E3),
    onPrimary: Color(0xFF0E2440),
    primaryContainer: Color(0xFF23395A),
    onPrimaryContainer: Color(0xFFD6E3F5),
    secondary: Color(0xFFE8A7AE),
    onSecondary: Color(0xFF4F151C),
    secondaryContainer: Color(0xFF6A2530),
    onSecondaryContainer: Color(0xFFF7DADC),
    tertiary: Color(0xFFD8C6A0),
    onTertiary: Color(0xFF3A2F18),
    tertiaryContainer: Color(0xFF52462D),
    onTertiaryContainer: Color(0xFFF2E3C4),
    error: Color(0xFFF2B8B5),
    onError: Color(0xFF601410),
    errorContainer: Color(0xFF8C1D18),
    onErrorContainer: Color(0xFFF9DEDC),
    surface: Color(0xFF14181F),
    onSurface: Color(0xFFE8E4DA),
    onSurfaceVariant: Color(0xFFB8B2A6),
    surfaceContainerLowest: Color(0xFF101318),
    surfaceContainerLow: Color(0xFF1A1F27),
    surfaceContainer: Color(0xFF1E232C),
    surfaceContainerHigh: Color(0xFF252B35),
    surfaceContainerHighest: Color(0xFF2E3440),
    outline: Color(0xFF847E73),
    outlineVariant: Color(0xFF3B414C),
    inverseSurface: Color(0xFFE8E4DA),
    onInverseSurface: Color(0xFF2A2E36),
    inversePrimary: navy,
    shadow: Colors.black,
    scrim: Colors.black,
  );

  /// Listelerdeki kelimeler için serif stil (basılı sözlükteki madde başı gibi).
  static const TextStyle headword = TextStyle(fontFamily: serif, fontSize: 17, fontWeight: FontWeight.w700);

  static ThemeData light() => _build(_lightScheme);
  static ThemeData dark() => _build(_darkScheme);

  static ThemeData _build(ColorScheme scheme) {
    final base = ThemeData(colorScheme: scheme, useMaterial3: true);
    final text = _textTheme(base.textTheme);
    final rounded = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));

    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        titleTextStyle: text.titleLarge?.copyWith(color: scheme.onSurface),
        shape: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      cardTheme: CardThemeData(
        margin: EdgeInsets.zero,
        elevation: 0,
        color: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        shape: rounded.copyWith(side: BorderSide(color: scheme.outlineVariant)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: scheme.outlineVariant),
        backgroundColor: scheme.surfaceContainerLowest,
        labelStyle: TextStyle(color: scheme.onSurface),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          side: WidgetStatePropertyAll(BorderSide(color: scheme.outlineVariant)),
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? scheme.primary : scheme.surfaceContainerLowest,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? scheme.onPrimary : scheme.onSurface,
          ),
          iconColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? scheme.onPrimary : scheme.onSurfaceVariant,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(color: s.contains(WidgetState.selected) ? scheme.onPrimaryContainer : scheme.onSurfaceVariant),
        ),
        elevation: 0,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: scheme.primary,
        unselectedLabelColor: scheme.onSurfaceVariant,
        indicatorColor: scheme.secondary,
        dividerColor: scheme.outlineVariant,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: text.titleLarge?.copyWith(color: scheme.onSurface),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
      listTileTheme: ListTileThemeData(iconColor: scheme.primary),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }

  /// Büyük başlıklar serif, gövde ve düğme metinleri sistem yazı tipi.
  static TextTheme _textTheme(TextTheme t) {
    TextStyle? s(TextStyle? style, double size, {FontWeight weight = FontWeight.w700}) =>
        style?.copyWith(fontFamily: serif, fontSize: size, fontWeight: weight, height: 1.2, letterSpacing: 0);
    return t.copyWith(
      displayLarge: s(t.displayLarge, 48),
      displayMedium: s(t.displayMedium, 40),
      displaySmall: s(t.displaySmall, 34),
      headlineLarge: s(t.headlineLarge, 30),
      headlineMedium: s(t.headlineMedium, 26),
      headlineSmall: s(t.headlineSmall, 22),
      titleLarge: s(t.titleLarge, 20),
    );
  }
}
