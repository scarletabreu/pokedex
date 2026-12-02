import 'package:material_ui/material_ui.dart';

import '../widgets/connectivity_banner.dart';
import 'widgets/advanced/pokemon_explorer.dart';
import 'widgets/landscape_frame.dart';

/// Modo avanzado con carcasa Pokédex para la orientación horizontal.
class LandscapePokedexScreen extends StatelessWidget {
  const LandscapePokedexScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LandscapeFrame(
      status: ConnectivityBanner(),
      child: PokemonExplorer(),
    );
  }
}
