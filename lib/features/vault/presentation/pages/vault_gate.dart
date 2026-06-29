import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/vault_security_controller.dart';
import 'vault_lock_page.dart';
import 'vault_page.dart';

/// Decides whether to show the lock screen or the Vault. This is what the CMS
/// shell renders for the Vault section, so navigating away does not unlock it.
class VaultGate extends ConsumerWidget {
  const VaultGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locked = ref.watch(
      vaultLockControllerProvider.select((s) => s.isLocked),
    );
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: locked ? const VaultLockPage() : const VaultPage(),
    );
  }
}
