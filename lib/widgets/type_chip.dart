import 'package:flutter/material.dart';
import '../utils/pokemon_types.dart';

/// Etiqueta de color según el tipo de Pokémon.
class TypeChip extends StatelessWidget {
  final String type;
  final bool small;

  const TypeChip({super.key, required this.type, this.small = false});

  @override
  Widget build(BuildContext context) {
    final color = PokemonTypes.color(type);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 8 : 12,
        vertical: small ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.4),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        PokemonTypes.label(type),
        style: TextStyle(
          color: Colors.white,
          fontSize: small ? 10 : 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
