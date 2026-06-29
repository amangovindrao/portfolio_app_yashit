import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers/app_providers.dart';
import '../../../core/error/failures.dart';
import '../data/profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(supabaseServiceProvider)),
);

class ProfileController extends AsyncNotifier<UserProfile> {
  @override
  Future<UserProfile> build() async {
    ref.watch(currentUserIdProvider);
    final result = await ref.read(profileRepositoryProvider).myProfile();
    return result.fold((failure) => throw failure, (p) => p);
  }

  Future<Failure?> save(UserProfile profile) async {
    final result = await ref.read(profileRepositoryProvider).save(profile);
    final failure = result.failureOrNull;
    if (failure == null) state = AsyncValue.data(profile);
    return failure;
  }
}

final profileControllerProvider =
    AsyncNotifierProvider<ProfileController, UserProfile>(
      ProfileController.new,
    );
