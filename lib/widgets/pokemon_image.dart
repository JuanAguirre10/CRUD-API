import 'package:flutter/material.dart';

/// Imagen de un Pokémon con placeholder de carga y fallback si falla la red.
class PokemonImage extends StatelessWidget {
  final String? url;
  final double size;
  final Color? background;

  const PokemonImage({
    super.key,
    required this.url,
    this.size = 80,
    this.background,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (url == null || url!.isEmpty) {
      return _fallback(theme);
    }
    return Image.network(
      url!,
      width: size,
      height: size,
      fit: BoxFit.contain,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return SizedBox(
          width: size,
          height: size,
          child: Center(
            child: SizedBox(
              width: size * 0.3,
              height: size * 0.3,
              child: const CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        );
      },
      errorBuilder: (_, __, ___) => _fallback(theme),
    );
  }

  Widget _fallback(ThemeData theme) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        child: Icon(
          Icons.catching_pokemon,
          size: size * 0.6,
          color: theme.colorScheme.outlineVariant,
        ),
      );
}
