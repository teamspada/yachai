import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/widgets/profile_avatar.dart';
import '../../shared/yachi/yachi_bubble.dart';
import '../../shared/yachi/yachi_poses.dart';
import '../onboarding/avatar_catalog.dart';
import '../onboarding/profile_scope.dart';
import '../settings/edge_server_settings_screen.dart';

/// Pantalla independiente del perfil: muestra avatar y nombre, permite
/// editarlos y explica qué se guarda y dónde.
///
/// A propósito no incluye estrellas, puntos ni medallas: ese resumen de
/// progreso vive en la Biblioteca y lo mantiene otra persona del equipo.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  bool _editing = false;
  String? _draftAvatarId;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _startEditing() {
    final profile = ProfileScope.of(context).profile;
    if (profile == null) return;
    setState(() {
      _editing = true;
      _nameController.text = profile.name;
      _draftAvatarId = profile.avatarId;
    });
  }

  void _cancelEditing() => setState(() => _editing = false);

  bool get _draftIsValid => _nameController.text.trim().isNotEmpty;

  Future<void> _save() async {
    if (!_draftIsValid || _saving) return;
    setState(() => _saving = true);
    await ProfileScope.of(
      context,
    ).updateProfile(name: _nameController.text, avatarId: _draftAvatarId);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _editing = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Listo, guardamos tus cambios.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = ProfileScope.of(context).profile;

    return Scaffold(
      appBar: AppBar(title: const Text('Mi perfil')),
      body: profile == null
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  if (_editing)
                    _EditCard(
                      nameController: _nameController,
                      selectedAvatarId: _draftAvatarId,
                      onAvatarSelected: (id) =>
                          setState(() => _draftAvatarId = id),
                      onNameChanged: () => setState(() {}),
                      onCancel: _cancelEditing,
                      onSave: _draftIsValid && !_saving ? _save : null,
                      saving: _saving,
                    )
                  else
                    _HeaderCard(
                      name: profile.name,
                      avatarId: profile.avatarId,
                      onEdit: _startEditing,
                    ),
                  const SizedBox(height: 20),
                  YachiBubble(
                    pose: YachiPose.reading,
                    message:
                        '¡Me alegra leer contigo, ${profile.name}! '
                        'Cuando quieras puedes cambiar tu nombre o tu avatar.',
                  ),
                  const SizedBox(height: 20),
                  _DetailsCard(
                    avatarLabel: avatarById(profile.avatarId).label,
                    createdAt: profile.createdAt,
                  ),
                  const SizedBox(height: 16),
                  const _PrivacyCard(),
                  const SizedBox(height: 16),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.lan_rounded),
                      title: const Text('Configurar servidor local'),
                      subtitle: const Text(
                        'Opcional: cambiar la conexión del edge para la demo',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const EdgeServerSettingsScreen(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({
    required this.name,
    required this.avatarId,
    required this.onEdit,
  });

  final String name;
  final String avatarId;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final avatar = avatarById(avatarId);

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
        child: Column(
          children: [
            ProfileAvatar(
              color: avatar.color,
              imageAsset: avatar.imageAsset,
              size: 104,
            ),
            const SizedBox(height: 16),
            Text(
              name,
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_rounded, size: 20),
              label: const Text('Editar perfil'),
              style: OutlinedButton.styleFrom(
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditCard extends StatelessWidget {
  const _EditCard({
    required this.nameController,
    required this.selectedAvatarId,
    required this.onAvatarSelected,
    required this.onNameChanged,
    required this.onCancel,
    required this.onSave,
    required this.saving,
  });

  final TextEditingController nameController;
  final String? selectedAvatarId;
  final ValueChanged<String> onAvatarSelected;
  final VoidCallback onNameChanged;
  final VoidCallback onCancel;
  final VoidCallback? onSave;
  final bool saving;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tu nombre', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            TextField(
              controller: nameController,
              maxLength: 20,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(hintText: 'Tu nombre'),
              onChanged: (_) => onNameChanged(),
            ),
            const SizedBox(height: 8),
            Text('Tu avatar', style: theme.textTheme.titleLarge),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                for (final avatar in avatarCatalog)
                  Semantics(
                    label: avatar.label,
                    selected: selectedAvatarId == avatar.id,
                    button: true,
                    child: GestureDetector(
                      onTap: () => onAvatarSelected(avatar.id),
                      child: ProfileAvatar(
                        color: avatar.color,
                        imageAsset: avatar.imageAsset,
                        size: 60,
                        selected: selectedAvatarId == avatar.id,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: saving ? null : onCancel,
                    style: TextButton.styleFrom(
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onSave,
                    child: Text(saving ? 'Guardando...' : 'Guardar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.avatarLabel, required this.createdAt});

  final String avatarLabel;
  final DateTime createdAt;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Column(
          children: [
            _DetailTile(
              icon: Icons.face_retouching_natural_rounded,
              label: 'Avatar',
              value: avatarLabel,
            ),
            _DetailTile(
              icon: Icons.cake_rounded,
              label: 'Aprendiz desde',
              value: formatSpanishDate(createdAt),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(icon, color: YachaiColors.primary),
      title: Text(label, style: theme.textTheme.bodyMedium),
      trailing: Text(
        value,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _PrivacyCard extends StatelessWidget {
  const _PrivacyCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.lock_rounded, color: YachaiColors.success),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tu perfil es privado',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Todo se guarda solo en este dispositivo. YachAI no pide '
                    'correo ni contraseña, y no envía tus datos a internet.',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const _months = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'setiembre',
  'octubre',
  'noviembre',
  'diciembre',
];

/// Formatea una fecha como "1 de agosto de 2026".
///
/// Se hace a mano para no sumar `intl` solo por esto; si más adelante la app
/// necesita más formatos o idiomas, conviene migrar a `intl`.
String formatSpanishDate(DateTime date) =>
    '${date.day} de ${_months[date.month - 1]} de ${date.year}';
