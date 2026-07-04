# 🔴 Pokédex — Flutter + SQLite + PokeAPI

Aplicación móvil multiplataforma desarrollada en **Flutter** que combina un
**CRUD local** (usuarios y pokémones con SQLite) con el consumo de la
**[PokeAPI](https://pokeapi.co) real** para explorar una Pokédex en línea.

> Proyecto del curso *Aplicaciones Móviles Multiplataforma* — TECSUP, 5° ciclo.

---

## ✨ Características

- 🔐 **Autenticación** con registro e inicio de sesión (contraseñas cifradas con SHA‑256).
- 👤 **CRUD de usuarios** con roles (`entrenador` / `maestro`).
- ⚡ **CRUD de pokémones** propios almacenados localmente (nombre, tipos, stats, imagen, descripción).
- 🌐 **Pokédex en línea** que consume la PokeAPI real (listado paginado + detalle completo).
- 📊 **Dashboard** con estadísticas (total de usuarios y pokémones).
- 🎨 **Material 3** con tema rojo Pokémon y chips de tipos coloreados.
- 💾 Persistencia local con **SQLite** (`sqflite`).

---

## 🛠️ Stack técnico

| Área | Tecnología |
|------|------------|
| Framework | Flutter (Dart SDK `>=3.11.0`) |
| Estado | `provider` |
| Base de datos | `sqflite` + `path` |
| Red / API | `http` → PokeAPI |
| Seguridad | `crypto` (SHA‑256) |
| Formato | `intl` |

---

## 📁 Estructura del proyecto

```
lib/
├── main.dart                     # Punto de entrada y tema de la app
├── db/
│   └── database_helper.dart      # SQLite: auth, CRUD usuarios y pokémones
├── models/                       # User, Pokemon, ApiPokemon
├── providers/
│   └── auth_provider.dart        # Estado de sesión
├── services/
│   └── pokeapi_service.dart      # Cliente de la PokeAPI
├── screens/                      # Login, Home, Pokédex, MyPokémon, Users, Profile
├── widgets/                      # Componentes reutilizables (chips, imágenes, inputs)
└── utils/
    └── pokemon_types.dart        # Colores y utilidades de tipos
```

---

## 🚀 Cómo ejecutar

Requisitos: **Flutter SDK** instalado y un emulador o dispositivo conectado.

```bash
# 1. Clonar el repositorio
git clone <url-del-repo>
cd pokemon

# 2. Instalar dependencias
flutter pub get

# 3. Ejecutar
flutter run
```

---

## 🔑 Usuario de prueba

La base de datos se crea con un usuario semilla:

| Campo | Valor |
|-------|-------|
| Email | `ash@pokedex.pe` |
| Contraseña | `pikachu` |
| Rol | `maestro` |

También se cargan **Pikachu** y **Charizard** como pokémones de ejemplo.

---

## 📱 Plataformas soportadas

Android · iOS · Web · Windows · macOS · Linux

---

## 👤 Autor

**Juan Aguirre** — TECSUP, Aplicaciones Móviles Multiplataforma.
