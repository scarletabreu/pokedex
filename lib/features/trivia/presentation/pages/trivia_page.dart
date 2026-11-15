import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/coming_soon_view.dart';
import '../../../../core/widgets/pokedex_scaffold.dart';

class TriviaPage extends StatelessWidget {
  const TriviaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PokedexScaffold(
      title: 'Trivia',
      body: ComingSoonView(
        title: 'Trivia Pokémon',
        message: 'Pon a prueba tus conocimientos sobre el mundo Pokémon.',
      ),
    );
  }
}
