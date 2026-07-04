import 'package:flutter/material.dart';
import '../../models/api_pokemon.dart';
import '../../models/pokemon.dart';
import '../../services/pokeapi_service.dart';
import '../../db/database_helper.dart';
import '../../utils/pokemon_types.dart';
import '../../widgets/pokemon_image.dart';
import '../../widgets/type_chip.dart';

class PokemonDetailScreen extends StatefulWidget {
  final String nameOrId;
  const PokemonDetailScreen({super.key, required this.nameOrId});

  @override
  State<PokemonDetailScreen> createState() => _PokemonDetailScreenState();
}

class _PokemonDetailScreenState extends State<PokemonDetailScreen> {
  final _service = PokeApiService();
  ApiPokemonDetail? _detail;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final d = await _service.fetchDetail(widget.nameOrId);
      if (mounted) setState(() { _detail = d; _loading = false; });
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceFirst('Exception: ', '');
          _loading = false;
        });
      }
    }
  }

  Future<void> _saveToMyPokemon() async {
    final d = _detail;
    if (d == null) return;
    setState(() => _saving = true);
    final pokemon = Pokemon(
      name: _capitalize(d.name),
      type1: d.types.isNotEmpty ? d.types[0] : 'normal',
      type2: d.types.length > 1 ? d.types[1] : null,
      hp: d.stat('hp'),
      attack: d.stat('attack'),
      defense: d.stat('defense'),
      height: d.heightMeters,
      weight: d.weightKg,
      imageUrl: d.imageUrl,
      description:
          'Capturado desde la Pokédex. Experiencia base: ${d.baseExperience}.',
    );
    await DatabaseHelper.instance.insertPokemon(pokemon);
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${_capitalize(d.name)} guardado en Mis Pokémon'),
        backgroundColor: const Color(0xFF10B981),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mainColor = _detail != null && _detail!.types.isNotEmpty
        ? PokemonTypes.color(_detail!.types.first)
        : theme.colorScheme.primary;

    return Scaffold(
      backgroundColor: mainColor,
      appBar: AppBar(
        backgroundColor: mainColor,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(_detail != null ? _capitalize(_detail!.name) : 'Cargando...',
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: Colors.white)),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.white))
          : _error != null
              ? _buildError(theme)
              : _buildContent(theme, mainColor),
      floatingActionButton: _detail == null
          ? null
          : FloatingActionButton.extended(
              onPressed: _saving ? null : _saveToMyPokemon,
              backgroundColor: Colors.white,
              foregroundColor: mainColor,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.catching_pokemon),
              label: const Text('Guardar',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
    );
  }

  Widget _buildError(ThemeData theme) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.white, size: 56),
              const SizedBox(height: 12),
              Text(_error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white)),
            ],
          ),
        ),
      );

  Widget _buildContent(ThemeData theme, Color mainColor) {
    final d = _detail!;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Wrap(
                spacing: 8,
                children: d.types.map((t) => TypeChip(type: t)).toList(),
              ),
              Text('#${d.id.toString().padLeft(3, '0')}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900)),
            ],
          ),
        ),
        Hero(
          tag: 'pokemon-${d.id}',
          child: PokemonImage(url: d.imageUrl, size: 200),
        ),
        Expanded(
          child: Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Color(0xFFF6F7FB),
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _infoTile(theme, Icons.straighten, '${d.heightMeters} m',
                          'Altura', mainColor),
                      _infoTile(theme, Icons.monitor_weight_outlined,
                          '${d.weightKg} kg', 'Peso', mainColor),
                      _infoTile(theme, Icons.bolt, '${d.baseExperience}',
                          'Exp. base', mainColor),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text('Habilidades',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: d.abilities
                        .map((a) => Chip(
                              label: Text(_capitalize(a.replaceAll('-', ' '))),
                              backgroundColor: mainColor.withValues(alpha: 0.1),
                              side: BorderSide(
                                  color: mainColor.withValues(alpha: 0.3)),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 24),
                  Text('Estadísticas base',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  _statBar(theme, 'HP', d.stat('hp'), mainColor),
                  _statBar(theme, 'Ataque', d.stat('attack'), mainColor),
                  _statBar(theme, 'Defensa', d.stat('defense'), mainColor),
                  _statBar(theme, 'At. Esp.', d.stat('special-attack'),
                      mainColor),
                  _statBar(theme, 'Def. Esp.', d.stat('special-defense'),
                      mainColor),
                  _statBar(theme, 'Velocidad', d.stat('speed'), mainColor),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _infoTile(ThemeData theme, IconData icon, String value, String label,
      Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 26),
        const SizedBox(height: 6),
        Text(value,
            style: theme.textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.bold)),
        Text(label,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ],
    );
  }

  Widget _statBar(ThemeData theme, String label, int value, Color color) {
    final pct = (value / 200).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 74,
            child: Text(label,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
          SizedBox(
            width: 34,
            child: Text('$value',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: pct,
                minHeight: 8,
                backgroundColor: color.withValues(alpha: 0.15),
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
}
