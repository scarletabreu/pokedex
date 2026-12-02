import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../features/pokemon/domain/entities/pokemon_cry.dart';
import 'empty_advanced_info.dart';

class PokemonCryPlayer extends StatefulWidget {
  final PokemonCry? cries;
  final String pokemonName;

  const PokemonCryPlayer({
    super.key,
    required this.cries,
    required this.pokemonName,
  });

  @override
  State<PokemonCryPlayer> createState() => _PokemonCryPlayerState();
}

class _PokemonCryPlayerState extends State<PokemonCryPlayer> {
  late final AudioPlayer _player;
  String? _activeUrl;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
  }

  Future<void> _play(String url) async {
    if (_loading) return;

    setState(() {
      _loading = true;
      _activeUrl = url;
    });

    try {
      await _player.stop();
      await _player.play(UrlSource(url));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo reproducir el sonido.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _stop() async {
    await _player.stop();
    if (mounted) {
      setState(() => _activeUrl = null);
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Widget _cryButton({
    required String label,
    required String version,
    required String? url,
  }) {
    final pokemonName = widget.pokemonName;
    if (url == null || url.isEmpty) {
      return _CryControl(
        label: label,
        action: 'Sonido $version de $pokemonName no disponible',
        icon: Icons.music_off,
      );
    }

    return StreamBuilder<PlayerState>(
      stream: _player.onPlayerStateChanged,
      builder: (context, snapshot) {
        final playing =
            snapshot.data == PlayerState.playing && _activeUrl == url;
        final loading = _loading && _activeUrl == url;
        final action = playing
            ? 'Detener sonido $version de $pokemonName'
            : 'Reproducir sonido $version de $pokemonName';

        return _CryControl(
          label: label,
          action: loading ? 'Cargando sonido $version de $pokemonName' : action,
          icon: playing ? Icons.stop : Icons.play_arrow,
          loading: loading,
          onPressed: _loading
              ? null
              : () {
                  if (playing) {
                    _stop();
                  } else {
                    _play(url);
                  }
                },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final latest = widget.cries?.latestUrl;
    final legacy = widget.cries?.legacyUrl;

    if ((latest == null || latest.isEmpty) &&
        (legacy == null || legacy.isEmpty)) {
      return const EmptyAdvancedInfo(
        message: 'No hay sonidos disponibles para este Pokémon.',
      );
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF222E2A),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: const Color(0xFF3E4A45)),
      ),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final latestButton = _cryButton(
                label: 'LATEST',
                version: 'actual',
                url: latest,
              );
              final legacyButton = _cryButton(
                label: 'LEGACY',
                version: 'clásico',
                url: legacy,
              );
              if (constraints.maxWidth <
                  MediaQuery.textScalerOf(context).scale(145)) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    latestButton,
                    const SizedBox(height: 8),
                    legacyButton,
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: latestButton),
                  const SizedBox(width: 9),
                  Expanded(child: legacyButton),
                ],
              );
            },
          ),
          const SizedBox(height: 8),
          const Text(
            'LATEST: sonido actual · LEGACY: grabación clásica',
            style: TextStyle(color: Colors.white38, fontSize: 9),
          ),
        ],
      ),
    );
  }
}

class _CryControl extends StatelessWidget {
  final String label;
  final String action;
  final IconData icon;
  final bool loading;
  final VoidCallback? onPressed;

  const _CryControl({
    required this.label,
    required this.action,
    required this.icon,
    this.onPressed,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      liveRegion: loading,
      label: action,
      child: Material(
        color: enabled ? const Color(0xFF5A211D) : const Color(0xFF1B2723),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: Color(0xFF3E4A45)),
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(8),
          child: ExcludeSemantics(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (loading)
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFFFF7043),
                        ),
                      )
                    else
                      Icon(
                        icon,
                        size: 19,
                        color: enabled
                            ? const Color(0xFFFF7043)
                            : Colors.white24,
                      ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        label,
                        style: TextStyle(
                          color: enabled ? Colors.white : Colors.white38,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
