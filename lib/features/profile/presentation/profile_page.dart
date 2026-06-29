import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design_system/components/feedback/app_loading.dart';
import '../../../design_system/components/feedback/app_snackbar.dart';
import '../../../design_system/components/feedback/empty_state.dart';
import '../../../design_system/components/glass/glass_container.dart';
import '../../../design_system/components/inputs/app_text_field.dart';
import '../../../design_system/components/layout/responsive_scaffold.dart';
import '../../../design_system/tokens/spacing.dart';
import '../data/profile_repository.dart';
import 'profile_controller.dart';

/// Profile editor for the signed-in user. Persists to the `profiles` table.
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(profileControllerProvider);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ResponsiveContent(
        child: async.when(
          loading: () => const AppLoading(),
          error: (e, _) => EmptyState(
            icon: Icons.person_off_rounded,
            title: 'Could not load profile',
            message: '$e',
          ),
          data: (profile) => _ProfileForm(profile: profile),
        ),
      ),
    );
  }
}

class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm({required this.profile});
  final UserProfile profile;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  late final TextEditingController _name;
  late final TextEditingController _handle;
  late final TextEditingController _bio;
  late final TextEditingController _website;
  late final TextEditingController _location;
  late final TextEditingController _avatar;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.profile;
    _name = TextEditingController(text: p.displayName);
    _handle = TextEditingController(text: p.handle);
    _bio = TextEditingController(text: p.bio);
    _website = TextEditingController(text: p.website);
    _location = TextEditingController(text: p.location);
    _avatar = TextEditingController(text: p.avatarUrl);
  }

  @override
  void dispose() {
    for (final c in [_name, _handle, _bio, _website, _location, _avatar]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final updated = widget.profile.copyWith(
      displayName: _name.text.trim(),
      handle: _handle.text.trim(),
      bio: _bio.text.trim(),
      website: _website.text.trim(),
      location: _location.text.trim(),
      avatarUrl: _avatar.text.trim(),
    );
    final failure = await ref
        .read(profileControllerProvider.notifier)
        .save(updated);
    if (!mounted) return;
    setState(() => _saving = false);
    AppSnackbar.show(
      context,
      failure?.message ?? 'Profile saved',
      type: failure == null ? AppMessageType.success : AppMessageType.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: Spacing.lg),
      children: [
        Center(
          child: CircleAvatar(
            radius: 44,
            backgroundImage: widget.profile.avatarUrl.isNotEmpty
                ? NetworkImage(widget.profile.avatarUrl)
                : null,
            child: widget.profile.avatarUrl.isEmpty
                ? const Icon(Icons.person_rounded, size: 40)
                : null,
          ),
        ),
        const SizedBox(height: Spacing.lg),
        GlassContainer(
          padding: const EdgeInsets.all(Spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(label: 'Display name', controller: _name),
              const SizedBox(height: Spacing.md),
              AppTextField(
                label: 'Username',
                controller: _handle,
                prefixIcon: Icons.alternate_email_rounded,
              ),
              const SizedBox(height: Spacing.md),
              AppTextField(
                label: 'Bio',
                controller: _bio,
                maxLines: 4,
                minLines: 2,
              ),
              const SizedBox(height: Spacing.md),
              AppTextField(label: 'Website', controller: _website),
              const SizedBox(height: Spacing.md),
              AppTextField(label: 'Location', controller: _location),
              const SizedBox(height: Spacing.md),
              AppTextField(label: 'Avatar URL', controller: _avatar),
              const SizedBox(height: Spacing.lg),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save profile'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
