import 'package:material_ui/material_ui.dart';

class PokemonTypeStyle {
  static const Map<String, Color> _colors = {
    'normal': Color(0xFFA8A77A),
    'fire': Color(0xFFEE8130),
    'water': Color(0xFF6390F0),
    'electric': Color(0xFFF7D02C),
    'grass': Color(0xFF7AC74C),
    'ice': Color(0xFF96D9D6),
    'fighting': Color(0xFFC22E28),
    'poison': Color(0xFFA33EA1),
    'ground': Color(0xFFE2BF65),
    'flying': Color(0xFFA98FF3),
    'psychic': Color(0xFFF95587),
    'bug': Color(0xFFA6B91A),
    'rock': Color(0xFFB6A136),
    'ghost': Color(0xFF735797),
    'dragon': Color(0xFF6F35FC),
    'dark': Color(0xFF705746),
    'steel': Color(0xFFB7B7CE),
    'fairy': Color(0xFFD685AD),
  };

  static Color colorOf(String type) =>
      _colors[type.toLowerCase()] ?? Colors.blueGrey;

  /// Texto legible (blanco o negro) sobre el color del tipo.
  static Color onColor(Color color) {
    final luminance = color.computeLuminance() + 0.05;
    final whiteContrast = 1.05 / luminance;
    final blackContrast = luminance / 0.05;
    return whiteContrast > blackContrast ? Colors.white : Colors.black;
  }

  static String capitalize(String value) =>
      value.isEmpty ? value : value[0].toUpperCase() + value.substring(1);
}

/// Pastilla de tipo con color sólido y texto con buen contraste.
class TypeChip extends StatelessWidget {
  final String type;
  final String? label;
  final double fontSize;

  const TypeChip({
    super.key,
    required this.type,
    this.label,
    this.fontSize = 10,
  });

  @override
  Widget build(BuildContext context) {
    final color = PokemonTypeStyle.colorOf(type);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black.withValues(alpha: 0.25)),
      ),
      child: Text(
        label ?? PokemonTypeStyle.capitalize(type),
        style: TextStyle(
          color: PokemonTypeStyle.onColor(color),
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
