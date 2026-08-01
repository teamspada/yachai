import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/src/features/onboarding/profile_model.dart';
import 'package:mobile/src/features/onboarding/profile_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('load() returns null when nothing was saved yet', () async {
    final repository = LocalProfileRepository();
    expect(await repository.load(), isNull);
  });

  test('save() then load() round-trips the profile', () async {
    final repository = LocalProfileRepository();
    final profile = Profile(
      profileId: 'profile_1',
      name: 'Luna',
      avatarId: 'yachi_blue',
      createdAt: DateTime.utc(2026, 8, 1, 10),
    );

    await repository.save(profile);
    final loaded = await repository.load();

    expect(loaded, isNotNull);
    expect(loaded!.profileId, profile.profileId);
    expect(loaded.name, profile.name);
    expect(loaded.avatarId, profile.avatarId);
    expect(loaded.createdAt, profile.createdAt);
  });
}
