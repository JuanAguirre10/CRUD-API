/// Resumen de un Pokémon en el listado de la PokeAPI (name + url).
class ApiPokemonListItem {
  final int id;
  final String name;

  ApiPokemonListItem({required this.id, required this.name});

  /// Artwork oficial en alta resolución a partir del id.
  String get imageUrl =>
      'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/$id.png';

  factory ApiPokemonListItem.fromResult(Map<String, dynamic> m) {
    // url: https://pokeapi.co/api/v2/pokemon/25/
    final url = m['url'] as String;
    final parts = url.split('/').where((e) => e.isNotEmpty).toList();
    final id = int.tryParse(parts.last) ?? 0;
    return ApiPokemonListItem(id: id, name: m['name'] as String);
  }
}

/// Detalle completo de un Pokémon traído de la PokeAPI real.
class ApiPokemonDetail {
  final int id;
  final String name;
  final List<String> types;
  final double heightMeters;
  final double weightKg;
  final Map<String, int> stats; // hp, attack, defense, special-attack...
  final List<String> abilities;
  final int baseExperience;
  final String imageUrl;

  ApiPokemonDetail({
    required this.id,
    required this.name,
    required this.types,
    required this.heightMeters,
    required this.weightKg,
    required this.stats,
    required this.abilities,
    required this.baseExperience,
    required this.imageUrl,
  });

  int stat(String key) => stats[key] ?? 0;

  factory ApiPokemonDetail.fromJson(Map<String, dynamic> j) {
    final typeList = (j['types'] as List)
        .map((t) => (t['type']['name'] as String))
        .toList();

    final abilityList = (j['abilities'] as List)
        .map((a) => (a['ability']['name'] as String))
        .toList();

    final statMap = <String, int>{};
    for (final s in (j['stats'] as List)) {
      statMap[s['stat']['name'] as String] = (s['base_stat'] as num).toInt();
    }

    final sprites = j['sprites'] as Map<String, dynamic>;
    String? artwork;
    try {
      artwork = sprites['other']?['official-artwork']?['front_default']
          as String?;
    } catch (_) {
      artwork = null;
    }
    final id = (j['id'] as num).toInt();

    return ApiPokemonDetail(
      id: id,
      name: j['name'] as String,
      types: typeList,
      heightMeters: ((j['height'] as num).toDouble()) / 10.0, // dm -> m
      weightKg: ((j['weight'] as num).toDouble()) / 10.0, // hg -> kg
      stats: statMap,
      abilities: abilityList,
      baseExperience: (j['base_experience'] as num?)?.toInt() ?? 0,
      imageUrl: artwork ??
          'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/$id.png',
    );
  }
}
