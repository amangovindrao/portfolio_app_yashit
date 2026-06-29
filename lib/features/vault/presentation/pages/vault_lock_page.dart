import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../design_system/components/feedback/app_loading.dart';
import '../../../../design_system/components/feedback/app_snackbar.dart';
import '../../../../design_system/components/glass/glass_container.dart';
import '../../../../design_system/theme/app_theme_extension.dart';
import '../../../../design_system/tokens/spacing.dart';
import '../controllers/vault_security_controller.dart';

/// The Vault gate UI: first-run PIN setup, then PIN / biometric unlock with a
/// failed-attempt counter. Pure Liquid-Glass styling.
class VaultLockPage extends ConsumerStatefulWidget {
  const VaultLockPage({super.key});

  @override
  ConsumerState<VaultLockPage> createState() => _VaultLockPageState();
}

class _VaultLockPageState extends ConsumerState<VaultLockPage> {
  final _pin = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _pin.dispose();
    _confirm.dispose();
    super.dispose();
  }

  VaultLockController get _c => ref.read(vaultLockControllerProvider.notifier);

  Future<void> _submit(VaultLockState lock) async {
    if (_busy) return;
    final pin = _pin.text.trim();
    if (pin.length < 4) {
      AppSnackbar.show(
        context,
        'PIN must be at least 4 digits',
        type: AppMessageType.warning,
      );
      return;
    }
    setState(() => _busy = true);
    if (!lock.hasPin) {
      if (pin != _confirm.text.trim()) {
        setState(() => _busy = false);
        AppSnackbar.show(
          context,
          'PINs do not match',
          type: AppMessageType.error,
        );
        return;
      }
      await _c.setPin(pin);
    } else {
      final ok = await _c.unlockWithPin(pin);
      if (!ok && mounted) {
        _pin.clear();
        AppSnackbar.show(context, 'Incorrect PIN', type: AppMessageType.error);
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final lock = ref.watch(vaultLockControllerProvider);
    final glass =
        Theme.of(context).extension<AppGlassTheme>() ?? AppGlassTheme.fallback;

    if (lock.initializing) return const AppLoading(label: 'Securing Vault…');

    final setup = !lock.hasPin;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: glass.scaffoldGradient,
        ),
      ),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Spacing.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: GlassContainer(
              padding: const EdgeInsets.all(Spacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.lock_rounded,
                    size: 48,
                    color: context.colors.primary,
                  ),
                  const SizedBox(height: Spacing.md),
                  Text(
                    setup ? 'Secure your Vault' : 'Vault locked',
                    style: context.textStyles.titleLarge,
                  ),
                  const SizedBox(height: Spacing.xs),
                  Text(
                    setup
                        ? 'Create a PIN to encrypt and protect your files.'
                        : 'Enter your PIN or use biometrics to continue.',
                    textAlign: TextAlign.center,
                    style: context.textStyles.bodySmall?.copyWith(
                      color: context.colors.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(height: Spacing.lg),
                  TextField(
                    controller: _pin,
                    autofocus: true,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    maxLength: 8,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'PIN',
                      counterText: '',
                    ),
                    onSubmitted: (_) => _submit(lock),
                  ),
                  if (setup) ...[
                    const SizedBox(height: Spacing.md),
                    TextField(
                      controller: _confirm,
                      obscureText: true,
                      keyboardType: TextInputType.number,
                      maxLength: 8,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'Confirm PIN',
                        counterText: '',
                      ),
                      onSubmitted: (_) => _submit(lock),
                    ),
                  ],
                  if (!setup && !lock.lockedOut)
                    Padding(
                      padding: const EdgeInsets.only(top: Spacing.sm),
                      child: Text(
                        '${lock.attemptsRemaining} attempts remaining',
                        style: context.textStyles.labelSmall,
                      ),
                    ),
                  if (lock.lockedOut)
                    Padding(
                      padding: const EdgeInsets.only(top: Spacing.sm),
                      child: Text(
                        'Too many attempts. Use biometrics or try later.',
                        style: context.textStyles.labelSmall?.copyWith(
                          color: context.colors.error,
                        ),
                      ),
                    ),
                  const SizedBox(height: Spacing.lg),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _busy || lock.lockedOut
                          ? null
                          : () => _submit(lock),
                      child: _busy
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(setup ? 'Set PIN & unlock' : 'Unlock'),
                    ),
                  ),
                  if (!setup && lock.biometricAvailable) ...[
                    const SizedBox(height: Spacing.sm),
                    TextButton.icon(
                      onPressed: _busy
                          ? null
                          : () async {
                              final ok = await _c.unlockWithBiometric();
                              if (!ok && context.mounted) {
                                AppSnackbar.show(
                                  context,
                                  'Biometric authentication failed',
                                  type: AppMessageType.error,
                                );
                              }
                            },
                      icon: const Icon(Icons.fingerprint_rounded),
                      label: const Text('Use biometrics'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
