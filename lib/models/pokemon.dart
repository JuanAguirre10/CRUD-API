/// Pokémon guardado localmente (CRUD del usuario en SQLite).
/// Puede autocompletarse desde la PokeAPI real, pero vive en el dispositivo.
class Pokemon {
  final int? id;
  final String name;
  final String type1;
  final String? type2;
  final int hp;
  final int attack;
  final int defense;
  final double height; // en metros
  final double weight; // en kg
  final String? imageUrl;
  final String? description;
  final DateTime createdAt;

  Pokemon({
    this.id,
    required this.name,
    required this.type1,
    this.type2,
    this.hp = 50,
    this.attack = 50,
    this.defense = 50,
    this.height = 0,
    this.weight = 0,
    this.imageUrl,
    this.description,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'type1': type1,
        'type2': type2,
        'hp': hp,
        'attack': attack,
        'defense': defense,
        'height': height,
        'weight': weight,
        'image_url': imageUrl,
        'description': description,
        'created_at': createdAt.toIso8601String(),
      };

  factory Pokemon.fromMap(Map<String, dynamic> m) => Pokemon(
        id: m['id'] as int?,
        name: m['name'] as String,
        type1: m['type1'] as String,
        type2: m['type2'] as String?,
        hp: (m['hp'] as num?)?.toInt() ?? 50,
        attack: (m['attack'] as num?)?.toInt() ?? 50,
        defense: (m['defense'] as num?)?.toInt() ?? 50,
        height: (m['height'] as num?)?.toDouble() ?? 0,
        weight: (m['weight'] as num?)?.toDouble() ?? 0,
        imageUrl: m['image_url'] as String?,
        description: m['description'] as String?,
        createdAt: DateTime.parse(m['created_at'] as String),
      );

  List<String> get types => [type1, if (type2 != null && type2!.isNotEmpty) type2!];

  Pokemon copyWith({
    int? id,
    String? name,
    String? type1,
    String? type2,
    int? hp,
    int? attack,
    int? defense,
    double? height,
    double? weight,
    String? imageUrl,
    String? description,
  }) =>
      Pokemon(
        id: id ?? this.id,
        name: name ?? this.name,
        type1: type1 ?? this.type1,
        type2: type2 ?? this.type2,
        hp: hp ?? this.hp,
        attack: attack ?? this.attack,
        defense: defense ?? this.defense,
        height: height ?? this.height,
        weight: weight ?? this.weight,
        imageUrl: imageUrl ?? this.imageUrl,
        description: description ?? this.description,
        createdAt: createdAt,
      );
}
