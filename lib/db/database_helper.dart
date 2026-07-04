import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:crypto/crypto.dart';
import '../models/user.dart';
import '../models/pokemon.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('pokedex.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  String _hash(String value) => sha256.convert(utf8.encode(value)).toString();

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT 'entrenador'
      )
    ''');

    await db.execute('''
      CREATE TABLE pokemons (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type1 TEXT NOT NULL,
        type2 TEXT,
        hp INTEGER NOT NULL DEFAULT 50,
        attack INTEGER NOT NULL DEFAULT 50,
        defense INTEGER NOT NULL DEFAULT 50,
        height REAL NOT NULL DEFAULT 0,
        weight REAL NOT NULL DEFAULT 0,
        image_url TEXT,
        description TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    // Entrenador por defecto
    await db.insert('users', {
      'name': 'Ash Ketchum',
      'email': 'ash@pokedex.pe',
      'password_hash': _hash('pikachu'),
      'role': 'maestro',
    });

    // Pokémones de ejemplo
    final now = DateTime.now().toIso8601String();
    await db.insert('pokemons', {
      'name': 'Pikachu',
      'type1': 'electric',
      'type2': null,
      'hp': 35,
      'attack': 55,
      'defense': 40,
      'height': 0.4,
      'weight': 6.0,
      'image_url':
          'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/25.png',
      'description': 'El Pokémon ratón. Almacena electricidad en sus mejillas.',
      'created_at': now,
    });
    await db.insert('pokemons', {
      'name': 'Charizard',
      'type1': 'fire',
      'type2': 'flying',
      'hp': 78,
      'attack': 84,
      'defense': 78,
      'height': 1.7,
      'weight': 90.5,
      'image_url':
          'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/6.png',
      'description': 'Escupe un fuego tan caliente que funde las rocas.',
      'created_at': now,
    });
  }

  // ── AUTH ───────────────────────────────────────────────
  Future<User?> login(String email, String password) async {
    final db = await database;
    final result = await db.query('users',
        where: 'email = ? AND password_hash = ?',
        whereArgs: [email, _hash(password)]);
    if (result.isEmpty) return null;
    return User.fromMap(result.first);
  }

  Future<bool> registerUser(String name, String email, String password,
      {String role = 'entrenador'}) async {
    final db = await database;
    final existing =
        await db.query('users', where: 'email = ?', whereArgs: [email]);
    if (existing.isNotEmpty) return false;
    await db.insert('users', {
      'name': name,
      'email': email,
      'password_hash': _hash(password),
      'role': role,
    });
    return true;
  }

  // ── USERS CRUD ─────────────────────────────────────────
  Future<List<User>> getUsers() async {
    final db = await database;
    final result = await db.query('users', orderBy: 'name ASC');
    return result.map((m) => User.fromMap(m)).toList();
  }

  Future<User?> getUserById(int id) async {
    final db = await database;
    final result = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (result.isEmpty) return null;
    return User.fromMap(result.first);
  }

  /// Crea un usuario con contraseña (para el CRUD de usuarios).
  /// Devuelve el id, o -1 si el correo ya existe.
  Future<int> createUser(
      String name, String email, String password, String role) async {
    final db = await database;
    final existing =
        await db.query('users', where: 'email = ?', whereArgs: [email]);
    if (existing.isNotEmpty) return -1;
    return await db.insert('users', {
      'name': name,
      'email': email,
      'password_hash': _hash(password),
      'role': role,
    });
  }

  Future<int> updateUser(User user) async {
    final db = await database;
    return await db.update('users', user.toMap(),
        where: 'id = ?', whereArgs: [user.id]);
  }

  Future<bool> updatePassword(int userId, String newPassword) async {
    final db = await database;
    final count = await db.update(
      'users',
      {'password_hash': _hash(newPassword)},
      where: 'id = ?',
      whereArgs: [userId],
    );
    return count > 0;
  }

  Future<int> deleteUser(int id) async {
    final db = await database;
    return await db.delete('users', where: 'id = ?', whereArgs: [id]);
  }

  Future<bool> emailExists(String email, {int? excludeId}) async {
    final db = await database;
    final result = excludeId == null
        ? await db.query('users', where: 'email = ?', whereArgs: [email])
        : await db.query('users',
            where: 'email = ? AND id != ?', whereArgs: [email, excludeId]);
    return result.isNotEmpty;
  }

  // ── POKEMONS CRUD ──────────────────────────────────────
  Future<int> insertPokemon(Pokemon p) async {
    final db = await database;
    return await db.insert('pokemons', p.toMap());
  }

  Future<List<Pokemon>> getPokemons() async {
    final db = await database;
    final result = await db.query('pokemons', orderBy: 'id DESC');
    return result.map((m) => Pokemon.fromMap(m)).toList();
  }

  Future<int> updatePokemon(Pokemon p) async {
    final db = await database;
    return await db.update('pokemons', p.toMap(),
        where: 'id = ?', whereArgs: [p.id]);
  }

  Future<int> deletePokemon(int id) async {
    final db = await database;
    return await db.delete('pokemons', where: 'id = ?', whereArgs: [id]);
  }

  // ── DASHBOARD ──────────────────────────────────────────
  Future<Map<String, int>> getDashboardStats() async {
    final db = await database;
    final users = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM users')) ??
        0;
    final pokemons = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM pokemons')) ??
        0;
    return {'users': users, 'pokemons': pokemons};
  }
}
