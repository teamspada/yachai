import 'package:flutter/material.dart';

import '../../app/router.dart';
import '../../core/widgets/pill_button.dart';
import '../../core/widgets/profile_avatar.dart';
import 'avatar_catalog.dart';
import 'profile_scope.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _nameController = TextEditingController();
  String? _selectedAvatarId;
  bool _submitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  bool get _isValid => _nameController.text.trim().isNotEmpty && _selectedAvatarId != null;

  Future<void> _submit() async {
    if (!_isValid || _submitting) return;
    setState(() => _submitting = true);
    await ProfileScope.of(context).createProfile(
      name: _nameController.text,
      avatarId: _selectedAvatarId!,
    );
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.shell, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('¿Cómo te llamas?', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                'Elige un nombre y un avatar para tu perfil.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _nameController,
                maxLength: 20,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(hintText: 'Tu nombre'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),
              Text('Elige tu avatar', style: theme.textTheme.titleLarge),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: [
                  for (final avatar in avatarCatalog)
                    GestureDetector(
                      onTap: () => setState(() => _selectedAvatarId = avatar.id),
                      child: ProfileAvatar(
                        color: avatar.color,
                        imageAsset: avatar.imageAsset,
                        size: 64,
                        selected: _selectedAvatarId == avatar.id,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 32),
              PillButton(
                label: _submitting ? 'Creando perfil...' : 'Crear perfil',
                onPressed: _isValid && !_submitting ? _submit : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
