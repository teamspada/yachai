import 'package:flutter/foundation.dart';

import 'profile_model.dart';
import 'profile_repository.dart';

/// Holds the current local profile and exposes it to the widget tree via
/// [ProfileScope]. Backed by a [ProfileRepository] so the storage mechanism
/// can change without touching the rest of the app.
class ProfileController extends ChangeNotifier {
  ProfileController({ProfileRepository? repository})
      : _repository = repository ?? LocalProfileRepository();

  final ProfileRepository _repository;

  Profile? _profile;
  bool _isLoading = true;

  Profile? get profile => _profile;
  bool get isLoading => _isLoading;
  bool get hasProfile => _profile != null;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    _profile = await _repository.load();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> createProfile({required String name, required String avatarId}) async {
    final profile = Profile(
      profileId: 'profile_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      avatarId: avatarId,
      createdAt: DateTime.now(),
    );
    await _repository.save(profile);
    _profile = profile;
    notifyListeners();
  }

  /// Actualiza el nombre y/o el avatar del perfil existente y lo persiste.
  /// No hace nada si todavía no hay perfil creado.
  Future<void> updateProfile({String? name, String? avatarId}) async {
    final current = _profile;
    if (current == null) return;
    final updated = current.copyWith(name: name?.trim(), avatarId: avatarId);
    await _repository.save(updated);
    _profile = updated;
    notifyListeners();
  }
}
