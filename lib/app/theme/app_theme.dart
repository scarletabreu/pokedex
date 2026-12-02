import 'package:material_ui/material_ui.dart';

/// Paleta inspirada en la Pokédex clásica.
class PokedexColors {
  static const red = Color(0xFFE53935);
  static const redHeader = Color(0xFFD32F2F);
  static const redDark = Color(0xFFB71C1C);
  static const orange = Color(0xFFFF6A2B);
  static const lensBlue = Color(0xFF29B6F6);
  static const ink = Color(0xFF15161A);
  static const screenLight = Color(0xFFEEF3F0);
  static const screenDark = Color(0xFF15201C);
}

class AppFonts {
  /// Fuente pixelada para títulos y etiquetas (Press Start 2P, licencia OFL).
  /// Para usar la tipografía oficial de Pokémon, cambia el nombre de la
  /// familia aquí y registra el archivo en pubspec.yaml.
  static const display = 'PressStart2P';
}

class AppTheme {
  static final light = _build(Brightness.light);
  static final dark = _build(Brightness.dark);

  static final ocean = _build(Brightness.dark, seed: const Color(0xFF38BDF8));

  static ThemeData _build(
    Brightness brightness, {
    Color seed = PokedexColors.red,
  }) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
    );

    final controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: PokedexColors.ink, width: 2),
    );

    return ThemeData(
      useMaterial3: true,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      colorScheme: scheme,
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: controlShape,
          side: BorderSide(color: scheme.outline, width: 1.5),
          backgroundColor: scheme.surfaceContainerLow,
          foregroundColor: scheme.onSurface,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: BorderSide(color: scheme.outline),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: controlShape,
          textStyle: const TextStyle(
            fontFamily: AppFonts.display,
            fontSize: 10,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        ),
      ),
    );
  }
}
