import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pawhub/src/features/auth/presentation/providers/auth_provider.dart';
import 'package:pawhub/src/features/auth/domain/entities/user.dart';

class UserProfile {
  final String id;
  final String name;
  final String? avatarUrl;
  final int points;
  final String tier;

  UserProfile(
      {required this.id,
      required this.name,
      this.avatarUrl,
      this.points = 0,
      this.tier = 'Rookie'});
}

class ProfileState {
  final UserProfile user;
  final List<dynamic> myPets; // could be AdoptablePet
  final List<dynamic> mySightings;

  ProfileState(
      {required this.user, List<dynamic>? myPets, List<dynamic>? mySightings})
      : myPets = myPets ?? [],
        mySightings = mySightings ?? [];
}

class ProfileNotifier extends AsyncNotifier<ProfileState> {
  @override
  FutureOr<ProfileState> build() async {
    // Derive profile from current authenticated user (if any).
    final authState = ref.read(authNotifierProvider);
    final user = authState.asData?.value;

    // Listen for future auth changes and update profile state accordingly.
    ref.listen<AsyncValue<User?>>(authNotifierProvider, (previous, next) {
      final newUser = next.asData?.value;
      state = AsyncValue.data(ProfileState(user: _profileFromUser(newUser)));
    });

    // No artificial delay — derive profile immediately from auth state.
    return ProfileState(user: _profileFromUser(user));
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    try {
      final s = await build();
      state = AsyncValue.data(s);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

UserProfile _profileFromUser(User? user) {
  if (user == null) {
    return UserProfile(
        id: 'guest', name: 'Guest', avatarUrl: null, points: 0, tier: 'Rookie');
  }

  return UserProfile(
    id: user.id.isNotEmpty ? user.id : 'u0',
    name: user.name.isNotEmpty ? user.name : 'User',
    avatarUrl: null,
    points: 0,
    tier: 'Paw Star',
  );
}

final profileProvider = AsyncNotifierProvider<ProfileNotifier, ProfileState>(
    () => ProfileNotifier());
