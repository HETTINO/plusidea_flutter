import 'package:flutter/material.dart';

/// Tema igual al de la app nativa de Plusidea: esquema base de Material 3
/// con el rosa de marca como color principal.
class AppTheme {
  static const rosa = Color(0xFFD84A78);

  static const _claro = ColorScheme(
    brightness: Brightness.light,
    primary: rosa,
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFEADDFF),
    onPrimaryContainer: Color(0xFF21005D),
    secondary: Color(0xFF625B71),
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFE8DEF8),
    onSecondaryContainer: Color(0xFF1D192B),
    tertiary: Color(0xFF7D5260),
    onTertiary: Colors.white,
    tertiaryContainer: Color(0xFFFFD8E4),
    onTertiaryContainer: Color(0xFF31111D),
    error: Color(0xFFB3261E),
    onError: Colors.white,
    errorContainer: Color(0xFFF9DEDC),
    onErrorContainer: Color(0xFF410E0B),
    surface: Color(0xFFFEF7FF),
    onSurface: Color(0xFF1D1B20),
    onSurfaceVariant: Color(0xFF49454F),
    outline: Color(0xFF79747E),
    outlineVariant: Color(0xFFCAC4D0),
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: Color(0xFF322F35),
    onInverseSurface: Color(0xFFF5EFF7),
    inversePrimary: Color(0xFFD0BCFF),
    surfaceTint: rosa,
    surfaceDim: Color(0xFFDED8E1),
    surfaceBright: Color(0xFFFEF7FF),
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: Color(0xFFF7F2FA),
    surfaceContainer: Color(0xFFF3EDF7),
    surfaceContainerHigh: Color(0xFFECE6F0),
    surfaceContainerHighest: Color(0xFFE6E0E9),
  );

  static const _oscuro = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFE06C92),
    onPrimary: Color(0xFF381E72),
    primaryContainer: Color(0xFF4F378B),
    onPrimaryContainer: Color(0xFFEADDFF),
    secondary: Color(0xFFCCC2DC),
    onSecondary: Color(0xFF332D41),
    secondaryContainer: Color(0xFF4A4458),
    onSecondaryContainer: Color(0xFFE8DEF8),
    tertiary: Color(0xFFEFB8C8),
    onTertiary: Color(0xFF492532),
    tertiaryContainer: Color(0xFF633B48),
    onTertiaryContainer: Color(0xFFFFD8E4),
    error: Color(0xFFF2B8B5),
    onError: Color(0xFF601410),
    errorContainer: Color(0xFF8C1D18),
    onErrorContainer: Color(0xFFF9DEDC),
    surface: Color(0xFF141218),
    onSurface: Color(0xFFE6E0E9),
    onSurfaceVariant: Color(0xFFCAC4D0),
    outline: Color(0xFF938F99),
    outlineVariant: Color(0xFF49454F),
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: Color(0xFFE6E0E9),
    onInverseSurface: Color(0xFF322F35),
    inversePrimary: Color(0xFF6750A4),
    surfaceTint: Color(0xFFE06C92),
    surfaceDim: Color(0xFF141218),
    surfaceBright: Color(0xFF3B383E),
    surfaceContainerLowest: Color(0xFF0F0D13),
    surfaceContainerLow: Color(0xFF1D1B20),
    surfaceContainer: Color(0xFF211F26),
    surfaceContainerHigh: Color(0xFF2B2930),
    surfaceContainerHighest: Color(0xFF36343B),
  );

  static ThemeData get claro => _crear(_claro);
  static ThemeData get oscuro => _crear(_oscuro);

  // Se usa la tipografía del sistema, igual que la app nativa.
  static ThemeData _crear(ColorScheme cs) => ThemeData(
        useMaterial3: true,
        colorScheme: cs,
        scaffoldBackgroundColor: cs.surface,
        fontFamily: 'sans-serif',
        snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
        ),
      );

  /// Se conserva por compatibilidad con archivos de versiones anteriores.
  static LinearGradient degradado(BuildContext context) => const LinearGradient(
        colors: [Color(0xFF9A2455), Color(0xFFD84A78)],
      );
}

/// Decoración de los campos de texto, igual a la de la app nativa:
/// fondo blanco, borde suave y esquinas redondeadas.
InputDecoration decoracionNativa(
  BuildContext context,
  String hint, {
  Widget? prefijo,
  Widget? sufijo,
  String? ayuda,
  double radio = 12,
}) {
  final cs = Theme.of(context).colorScheme;
  OutlineInputBorder borde(Color color, [double ancho = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(radio),
        borderSide: BorderSide(color: color, width: ancho),
      );
  return InputDecoration(
    hintText: hint,
    helperText: ayuda,
    prefixIcon: prefijo,
    suffixIcon: sufijo,
    filled: true,
    fillColor: cs.surfaceContainerLowest,
    border: borde(cs.outline),
    enabledBorder: borde(cs.outlineVariant),
    focusedBorder: borde(cs.primary, 2),
    errorBorder: borde(cs.error),
    focusedErrorBorder: borde(cs.error, 2),
  );
}

/// Se conserva por compatibilidad con archivos de versiones anteriores.
InputDecoration decoracionCampo(
  String etiqueta, {
  String? ayuda,
  IconData? icono,
}) =>
    InputDecoration(
      labelText: etiqueta,
      helperText: ayuda,
      prefixIcon: icono == null ? null : Icon(icono),
      filled: true,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
