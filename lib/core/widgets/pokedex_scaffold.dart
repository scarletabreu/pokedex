import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import 'pokedex_app_bar.dart';

/// Carcasa roja con una "pantalla" enmarcada donde vive el contenido.
class PokedexScaffold extends StatelessWidget {
  final String title;
  final List<Widget> actions;
  final Widget body;

  const PokedexScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: dark ? const Color(0xFF3B0D0D) : PokedexColors.redDark,
      appBar: PokedexAppBar(context, title: title, actions: actions),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: dark
                        ? PokedexColors.screenDark
                        : PokedexColors.screenLight,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: PokedexColors.ink, width: 4),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black38,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Material(color: Colors.transparent, child: body),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const _Footer(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    Widget dot(Color c) => Container(
      width: 12,
      height: 12,
      margin: const EdgeInsets.only(right: 6),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: c,
        border: Border.all(color: PokedexColors.ink, width: 2),
      ),
    );

    return SizedBox(
      height: 20,
      child: Row(
        children: [
          dot(const Color(0xFFFF8A80)),
          dot(const Color(0xFFFFE082)),
          const Spacer(),
          for (var i = 0; i < 4; i++)
            Container(
              width: 4,
              height: 18,
              margin: const EdgeInsets.only(left: 5),
              decoration: BoxDecoration(
                color: PokedexColors.ink,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
        ],
      ),
    );
  }
}
