import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../db/database_helper.dart';
import '../../models/user.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_text_field.dart';
import '../../main.dart' show kPokemonRed;

class UserFormScreen extends StatefulWidget {
  final User? user;
  const UserFormScreen({super.key, this.user});

  @override
  State<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends State<UserFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  String _role = 'entrenador';
  bool _obscure = true;
  bool _saving = false;
  bool _changePassword = false;

  static const _roles = ['entrenador', 'lider', 'maestro'];

  bool get _isEditing => widget.user != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final u = widget.user!;
      _nameCtrl.text = u.name;
      _emailCtrl.text = u.email;
      _role = _roles.contains(u.role) ? u.role : 'entrenador';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final db = DatabaseHelper.instance;
    final auth = context.read<AuthProvider>();
    final email = _emailCtrl.text.trim();

    final duplicated =
        await db.emailExists(email, excludeId: widget.user?.id);
    if (!mounted) return;
    if (duplicated) {
      setState(() => _saving = false);
      _snack('Ese correo ya está en uso', Colors.orange);
      return;
    }

    if (_isEditing) {
      final updated = User(
        id: widget.user!.id,
        name: _nameCtrl.text.trim(),
        email: email,
        passwordHash: widget.user!.passwordHash,
        role: _role,
      );
      await db.updateUser(updated);
      if (_changePassword && _passCtrl.text.isNotEmpty) {
        await db.updatePassword(widget.user!.id!, _passCtrl.text);
      }
      // Si edité mi propia cuenta, refresco el provider.
      if (auth.currentUser?.id == widget.user!.id) {
        await auth.refreshUser();
      }
    } else {
      await db.createUser(
          _nameCtrl.text.trim(), email, _passCtrl.text, _role);
    }

    if (!mounted) return;
    setState(() => _saving = false);
    _snack(
        _isEditing ? 'Usuario actualizado' : 'Usuario creado',
        const Color(0xFF10B981));
    Navigator.pop(context);
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final showPassword = !_isEditing || _changePassword;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar usuario' : 'Nuevo usuario',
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
                child: CircleAvatar(
                  radius: 44,
                  backgroundColor: kPokemonRed.withValues(alpha: 0.15),
                  child: Text(
                    _nameCtrl.text.isNotEmpty
                        ? _nameCtrl.text.trim()[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                        fontSize: 34,
                        color: kPokemonRed,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              CustomTextField(
                label: 'Nombre completo',
                controller: _nameCtrl,
                prefixIcon: Icons.person_outline,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Requerido' : null,
              ),
              const SizedBox(height: 14),
              CustomTextField(
                label: 'Correo electrónico',
                controller: _emailCtrl,
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Requerido';
                  if (!v.contains('@')) return 'Correo inválido';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _role,
                decoration: InputDecoration(
                  labelText: 'Rol',
                  prefixIcon: const Icon(Icons.badge_outlined),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: theme.colorScheme.surface,
                ),
                items: _roles
                    .map((r) => DropdownMenuItem(
                        value: r,
                        child: Text(
                            '${r[0].toUpperCase()}${r.substring(1)}')))
                    .toList(),
                onChanged: (v) => setState(() => _role = v!),
              ),
              if (_isEditing) ...[
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Cambiar contraseña'),
                  value: _changePassword,
                  onChanged: (v) => setState(() => _changePassword = v),
                ),
              ],
              if (showPassword) ...[
                const SizedBox(height: 6),
                CustomTextField(
                  label: _isEditing ? 'Nueva contraseña' : 'Contraseña',
                  controller: _passCtrl,
                  obscureText: _obscure,
                  prefixIcon: Icons.lock_outline,
                  suffixIcon: IconButton(
                    icon: Icon(
                        _obscure ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                  validator: (v) {
                    if (!showPassword) return null;
                    if (v == null || v.isEmpty) return 'Requerido';
                    if (v.length < 6) return 'Mínimo 6 caracteres';
                    return null;
                  },
                ),
              ],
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
                          _isEditing ? 'Guardar cambios' : 'Crear usuario',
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
}
