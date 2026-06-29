import '../../../../shared/models/enums.dart';

/// A member of a workspace: the membership row joined with the user's identity
/// (email) and profile (display name, avatar) for rich team UIs.
class WorkspaceMember {
  const WorkspaceMember({
    required this.id,
    required this.userId,
    required this.role,
    required this.email,
    required this.displayName,
    required this.avatarUrl,
    required this.joinedAt,
  });

  final String id;
  final String userId;
  final WorkspaceRole role;
  final String email;
  final String displayName;
  final String? avatarUrl;
  final DateTime joinedAt;

  /// Initials for a fallback avatar (e.g. "AS").
  String get initials {
    final source = displayName.trim().isNotEmpty ? displayName : email;
    final parts = source.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return source.isNotEmpty ? source[0].toUpperCase() : '?';
  }

  WorkspaceMember copyWith({WorkspaceRole? role}) => WorkspaceMember(
    id: id,
    userId: userId,
    role: role ?? this.role,
    email: email,
    displayName: displayName,
    avatarUrl: avatarUrl,
    joinedAt: joinedAt,
  );
}
