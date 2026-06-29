import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/permission.dart';
import '../../features/workspace/presentation/controllers/permission_controller.dart';

/// Renders [child] only when the active role holds [permission]; otherwise shows
/// [fallback] (default: nothing). Use to gate action buttons, menu items and
/// whole sections so UI mirrors the server-side RLS rules.
class PermissionGuard extends ConsumerWidget {
  const PermissionGuard({
    required this.permission,
    required this.child,
    this.fallback = const SizedBox.shrink(),
    super.key,
  });

  final Permission permission;
  final Widget child;
  final Widget fallback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allowed = ref.watch(canProvider(permission));
    return allowed ? child : fallback;
  }
}
