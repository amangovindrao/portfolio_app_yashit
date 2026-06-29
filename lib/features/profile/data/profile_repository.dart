import '../../../core/constants/db_tables.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/error/failures.dart';
import '../../../core/result/result.dart';
import '../../../infrastructure/supabase/supabase_service.dart';

/// The signed-in user's public profile. Core identity fields are columns;
/// extended fields (website, location, socials, …) live in the `metadata`
/// JSONB so the profile can grow without migrations.
class UserProfile {
  const UserProfile({
    required this.userId,
    required this.displayName,
    required this.handle,
    required this.avatarUrl,
    required this.bio,
    required this.website,
    required this.location,
  });

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    final meta = (map['metadata'] as Map?)?.cast<String, dynamic>() ?? const {};
    return UserProfile(
      userId: map['user_id'] as String? ?? '',
      displayName: map['display_name'] as String? ?? '',
      handle: map['handle'] as String? ?? '',
      avatarUrl: map['avatar_url'] as String? ?? '',
      bio: map['bio'] as String? ?? '',
      website: meta['website'] as String? ?? '',
      location: meta['location'] as String? ?? '',
    );
  }

  final String userId;
  final String displayName;
  final String handle;
  final String avatarUrl;
  final String bio;
  final String website;
  final String location;

  UserProfile copyWith({
    String? displayName,
    String? handle,
    String? avatarUrl,
    String? bio,
    String? website,
    String? location,
  }) {
    return UserProfile(
      userId: userId,
      displayName: displayName ?? this.displayName,
      handle: handle ?? this.handle,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      website: website ?? this.website,
      location: location ?? this.location,
    );
  }
}

class ProfileRepository {
  ProfileRepository(this._supa);
  final SupabaseService _supa;

  Future<Result<UserProfile>> myProfile() async {
    try {
      final uid = _supa.currentUser?.id;
      if (uid == null) {
        return const Result.failure(
          AuthFailure(message: 'You are signed out.'),
        );
      }
      final row = await _supa.client
          .from(DbTables.profiles)
          .select()
          .eq('user_id', uid)
          .maybeSingle();
      return Result.success(
        row == null
            ? UserProfile.fromMap({'user_id': uid})
            : UserProfile.fromMap(row),
      );
    } on Object catch (e, s) {
      return Result.failure(ErrorMapper.map(e, s));
    }
  }

  Future<Result<void>> save(UserProfile profile) async {
    try {
      await _supa.client.from(DbTables.profiles).upsert({
        'user_id': profile.userId,
        'display_name': profile.displayName,
        'handle': profile.handle.isEmpty ? null : profile.handle,
        'avatar_url': profile.avatarUrl,
        'bio': profile.bio,
        'metadata': {'website': profile.website, 'location': profile.location},
      }, onConflict: 'user_id');
      return const Result.success(null);
    } on Object catch (e, s) {
      return Result.failure(ErrorMapper.map(e, s));
    }
  }
}
