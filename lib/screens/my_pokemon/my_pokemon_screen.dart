import 'package:flutter/material.dart';
import '../../db/database_helper.dart';
import '../../models/pokemon.dart';
import '../../utils/pokemon_types.dart';
import '../../widgets/pokemon_image.dart';
import '../../widgets/type_chip.dart';
import '../../main.dart' show kPokemonRed;
import 'pokemon_form_screen.dart';

class MyPokemonScreen extends StatefulWidget {
  const MyPokemonScreen({super.key});

  @override
  State<MyPokemonScreen> createState() => _MyPokemonScreenState();
}

class _MyPokemonScreenState extends State<MyPokemonScreen> {
  List<Pokemon> _pokemons = [];
  List<Pokemon> _filtered = [];
  bool _loading = true;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
    _searchCtrl.addListener(_filter);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final data = await DatabaseHelper.instance.getPokemons();
    if (mounted) {
      setState(() {
        _pokemons = data;
        _loading = false;
      });
      _filter();
    }
  }

  void _filter() {
    final q = _searchCtrl.text.toLowerCase();
    setState(() {
      _filtered = _pokemons
          .where((p) =>
              p.name.toLowerCase().contains(q) ||
              p.types.any((t) => PokemonTypes.label(t).toLowerCase().contains(q)))
          .toList();
    });
  }

  Future<void> _delete(Pokemon p) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Liberar Pokémon'),
        content: Text('¿Eliminar a ${p.name}? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await DatabaseHelper.instance.deletePokemon(p.id!);
      _load();
    }
  }

  Future<void> _openForm([Pokemon? pokemon]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PokemonFormScreen(pokemon: pokemon)),
    );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Pokémon',
            style: TextStyle(fontWeight: FontWeight.bold)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Buscar por nombre o tipo...',
                prefixIcon: const Icon(Icons.search_rounded),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest,
                contentPadding: const EdgeInsets.symmetric(vertical: 6),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kPokemonRed,
        foregroundColor: Colors.white,
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _filtered.isEmpty
              ? _emptyState(theme)
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    itemCount: _filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _pokemonTile(theme, _filtered[i]),
                  ),
                ),
    );
  }

  Widget _emptyState(ThemeData theme) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.catching_pokemon,
                size: 72, color: theme.colorScheme.outlineVariant),
            const SizedBox(height: 12),
            Text('Aún no tienes pokémones',
                style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text('Pulsa "Nuevo" para registrar el primero',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ],
        ),
      );

  Widget _pokemonTile(ThemeData theme, Pokemon p) {
    final color = PokemonTypes.color(p.type1);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openForm(p),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: PokemonImage(url: p.imageUrl, size: 56),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name,
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      children:
                          p.types.map((t) => TypeChip(type: t, small: true)).toList(),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded,
                    color: Colors.red),
                onPressed: () => _delete(p),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
