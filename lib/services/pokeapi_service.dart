import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/api_pokemon.dart';

/// Cliente de la PokeAPI real (https://pokeapi.co).
class PokeApiService {
  static const String _base = 'https://pokeapi.co/api/v2';

  /// Lista paginada de pokémones. Devuelve items con id + nombre.
  Future<List<ApiPokemonListItem>> fetchList({
    int limit = 30,
    int offset = 0,
  }) async {
    final uri = Uri.parse('$_base/pokemon?limit=$limit&offset=$offset');
    final res = await http.get(uri).timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) {
      throw Exception('Error al cargar la Pokédex (${res.statusCode})');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final results = data['results'] as List;
    return results
        .map((r) => ApiPokemonListItem.fromResult(r as Map<String, dynamic>))
        .toList();
  }

  /// Detalle completo por nombre o id.
  Future<ApiPokemonDetail> fetchDetail(String nameOrId) async {
    final uri = Uri.parse('$_base/pokemon/${nameOrId.toLowerCase().trim()}');
    final res = await http.get(uri).timeout(const Duration(seconds: 15));
    if (res.statusCode == 404) {
      throw Exception('No se encontró ese Pokémon');
    }
    if (res.statusCode != 200) {
      throw Exception('Error al cargar el Pokémon (${res.statusCode})');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return ApiPokemonDetail.fromJson(data);
  }
}
