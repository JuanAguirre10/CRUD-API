import 'package:flutter/material.dart';
import '../../db/database_helper.dart';
import '../../models/pokemon.dart';
import '../../services/pokeapi_service.dart';
import '../../utils/pokemon_types.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/pokemon_image.dart';
import '../../main.dart' show kPokemonRed;

class PokemonFormScreen extends StatefulWidget {
  final Pokemon? pokemon;
  const PokemonFormScreen({super.key, this.pokemon});

  @override
  State<PokemonFormScreen> createState() => _PokemonFormScreenState();
}

class _PokemonFormScreenState extends State<PokemonFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = PokeApiService();

  final _nameCtrl = TextEditingController();
  final _hpCtrl = TextEditingController(text: '50');
  final _attackCtrl = TextEditingController(text: '50');
  final _defenseCtrl = TextEditingController(text: '50');
  final _heightCtrl = TextEditingController(text: '0');
  final _weightCtrl = TextEditingController(text: '0');
  final _descCtrl = TextEditingController();

  String _type1 = 'normal';
  String? _type2;
  String? _imageUrl;
  bool _saving = false;
  bool _fetching = false;

  bool get _isEditing => widget.pokemon != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final p = widget.pokemon!;
      _nameCtrl.text = p.name;
      _hpCtrl.text = '${p.hp}';
      _attackCtrl.text = '${p.attack}';
      _defenseCtrl.text = '${p.defense}';
      _heightCtrl.text = '${p.height}';
      _weightCtrl.text = '${p.weight}';
      _descCtrl.text = p.description ?? '';
      _type1 = p.type1;
      _type2 = p.type2;
      _imageUrl = p.imageUrl;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _hpCtrl.dispose();
    _attackCtrl.dispose();
    _defenseCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _autofill() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      _snack('Escribe primero el nombre del Pokémon', Colors.orange);
      return;
    }
    setState(() => _fetching = true);
    try {
      final d = await _service.fetchDetail(name);
      setState(() {
        _nameCtrl.text = _capitalize(d.name);
        _type1 = d.types.isNotEmpty ? d.types[0] : 'normal';
        _type2 = d.types.length > 1 ? d.types[1] : null;
        _hpCtrl.text = '${d.stat('hp')}';
        _attackCtrl.text = '${d.stat('attack')}';
        _defenseCtrl.text = '${d.stat('defense')}';
        _heightCtrl.text = '${d.heightMeters}';
        _weightCtrl.text = '${d.weightKg}';
        _imageUrl = d.imageUrl;
        _fetching = false;
      });
      _snack('Datos cargados desde la PokeAPI', const Color(0xFF10B981));
    } catch (e) {
      setState(() => _fetching = false);
      _snack(e.toString().replaceFirst('Exception: ', ''), Colors.red);
    }
  }

  void _snack(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final pokemon = Pokemon(
      id: widget.pokemon?.id,
      name: _nameCtrl.text.trim(),
      type1: _type1,
      type2: _type2,
      hp: int.tryParse(_hpCtrl.text) ?? 50,
      attack: int.tryParse(_attackCtrl.text) ?? 50,
      defense: int.tryParse(_defenseCtrl.text) ?? 50,
      height: double.tryParse(_heightCtrl.text.replaceAll(',', '.')) ?? 0,
      weight: double.tryParse(_weightCtrl.text.replaceAll(',', '.')) ?? 0,
      imageUrl: _imageUrl,
      description:
          _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
      createdAt: widget.pokemon?.createdAt,
    );

    if (_isEditing) {
      await DatabaseHelper.instance.updatePokemon(pokemon);
    } else {
      await DatabaseHelper.instance.insertPokemon(pokemon);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = PokemonTypes.color(_type1);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Pokémon' : 'Nuevo Pokémon',
            style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: PokemonImage(url: _imageUrl, size: 110),
                ),
              ),
              const SizedBox(height: 20),
              CustomTextField(
                label: 'Nombre del Pokémon',
                controller: _nameCtrl,
                prefixIcon: Icons.catching_pokemon,
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Ingresa un nombre'
                    : null,
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _fetching ? null : _autofill,
                  icon: _fetching
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.cloud_download_outlined),
                  label: Text(_fetching
                      ? 'Buscando...'
                      : 'Autocompletar desde la PokeAPI'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: kPokemonRed,
                    side: const BorderSide(color: kPokemonRed),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text('Tipos',
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _typeDropdown(
                      label: 'Tipo principal',
                      value: _type1,
                      onChanged: (v) => setState(() => _type1 = v!),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _typeDropdown(
                      label: 'Tipo secundario',
                      value: _type2,
                      includeNone: true,
                      onChanged: (v) => setState(() => _type2 = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text('Estadísticas',
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _numField(_hpCtrl, 'HP', Icons.favorite)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _numField(
                          _attackCtrl, 'Ataque', Icons.local_fire_department)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _numField(_defenseCtrl, 'Defensa', Icons.shield)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                      child: _numField(_heightCtrl, 'Altura (m)',
                          Icons.straighten,
                          decimal: true)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _numField(_weightCtrl, 'Peso (kg)',
                          Icons.monitor_weight_outlined,
                          decimal: true)),
                ],
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Descripción (opcional)',
                controller: _descCtrl,
                prefixIcon: Icons.notes_outlined,
                maxLines: 3,
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: kPokemonRed),
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : Text(
                          _isEditing ? 'Guardar cambios' : 'Registrar Pokémon',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _typeDropdown({
    required String label,
    required String? value,
    required ValueChanged<String?> onChanged,
    bool includeNone = false,
  }) {
    final theme = Theme.of(context);
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: theme.colorScheme.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: [
        if (includeNone)
          const DropdownMenuItem<String>(
              value: null, child: Text('Ninguno')),
        ...PokemonTypes.all.map(
          (t) => DropdownMenuItem<String>(
            value: t,
            child: Row(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: PokemonTypes.color(t),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(PokemonTypes.label(t)),
              ],
            ),
          ),
        ),
      ],
      onChanged: onChanged,
    );
  }

  Widget _numField(TextEditingController ctrl, String label, IconData icon,
      {bool decimal = false}) {
    final theme = Theme.of(context);
    return TextFormField(
      controller: ctrl,
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 18),
        isDense: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: theme.colorScheme.surface,
      ),
      validator: (v) {
        if (v == null || v.trim().isEmpty) return 'Req.';
        final n = double.tryParse(v.replaceAll(',', '.'));
        if (n == null || n < 0) return 'Inv.';
        return null;
      },
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
}
