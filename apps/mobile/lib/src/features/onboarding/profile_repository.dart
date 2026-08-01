import '../../core/storage/profile_local_storage.dart';
import 'profile_model.dart';

abstract class ProfileRepository {
  Future<Profile?> load();
  Future<void> save(Profile profile);
}

/// Persists the profile on-device via [ProfileLocalStorage] (shared_preferences).
class LocalProfileRepository implements ProfileRepository {
  LocalProfileRepository({ProfileLocalStorage? storage}) : _storage = storage ?? ProfileLocalStorage();

  final ProfileLocalStorage _storage;

  @override
  Future<Profile?> load() async {
    final json = await _storage.readProfile();
    if (json == null) return null;
    return Profile.fromJson(json);
  }

  @override
  Future<void> save(Profile profile) => _storage.writeProfile(profile.toJson());
}
