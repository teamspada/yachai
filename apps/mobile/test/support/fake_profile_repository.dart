import 'package:mobile/src/features/onboarding/profile_model.dart';
import 'package:mobile/src/features/onboarding/profile_repository.dart';

/// In-memory [ProfileRepository] for tests, avoiding a dependency on the
/// shared_preferences platform channel mock.
class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository({Profile? initial}) : _profile = initial;

  Profile? _profile;
  int saveCallCount = 0;

  @override
  Future<Profile?> load() async => _profile;

  @override
  Future<void> save(Profile profile) async {
    saveCallCount++;
    _profile = profile;
  }
}
