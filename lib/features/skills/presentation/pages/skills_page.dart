import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/app_providers.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../design_system/components/dialogs/confirm_dialog.dart';
import '../../../../design_system/components/feedback/app_loading.dart';
import '../../../../design_system/components/feedback/app_snackbar.dart';
import '../../../../design_system/components/feedback/empty_state.dart';
import '../../../../design_system/components/glass/glass_container.dart';
import '../../../../design_system/components/inputs/app_text_field.dart';
import '../../../../design_system/components/layout/responsive_scaffold.dart';
import '../../../../design_system/components/sheets/app_sheet.dart';
import '../../../../design_system/tokens/radii.dart';
import '../../../../design_system/tokens/spacing.dart';
import '../../../../shared/widgets/cms_action_menu.dart';
import '../../../../shared/widgets/cms_search_bar.dart';
import '../../../workspace/presentation/controllers/workspace_controller.dart';
import '../../domain/entities/skill.dart';
import '../controllers/skills_controller.dart';

/// Skills CMS screen. Same engine as Projects — only the entity, card and
/// editor differ — demonstrating the foundation's reuse.
class SkillsPage extends ConsumerWidget {
  const SkillsPage({super.key});

  SkillsController _c(WidgetRef ref) =>
      ref.read(skillsControllerProvider.notifier);

  Future<void> _editor(BuildContext context, {Skill? existing}) =>
      AppSheet.show<bool>(
        context,
        builder: (_) => _SkillEditor(existing: existing),
      );

  Future<void> _action(
    BuildContext context,
    WidgetRef ref,
    CmsAction a,
    Skill s,
  ) async {
    final c = _c(ref);
    switch (a) {
      case CmsAction.edit:
        await _editor(context, existing: s);
      case CmsAction.duplicate:
        await c.duplicate(s.id);
      case CmsAction.publish:
        await c.publish(s.id);
      case CmsAction.unpublish:
        await c.unpublish(s.id);
      case CmsAction.pin:
      case CmsAction.unpin:
        await c.togglePin(s);
      case CmsAction.feature:
      case CmsAction.unfeature:
        await c.toggleFeature(s);
      case CmsAction.archive:
        await c.archive(s.id);
      case CmsAction.restore:
        await c.restore(s.id);
      case CmsAction.delete:
        if (await ConfirmDialog.show(
          context,
          title: 'Delete skill?',
          message: 'Remove "${s.name}" from your portfolio.',
          destructive: true,
          confirmLabel: 'Delete',
        )) {
          await c.delete(s.id);
        }
      case CmsAction.preview:
      case CmsAction.versionHistory:
        break;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(skillsControllerProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editor(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add skill'),
      ),
      body: ResponsiveContent(
        child: Column(
          children: [
            const SizedBox(height: Spacing.md),
            CmsSearchBar(hint: 'Search skills…', onChanged: _c(ref).search),
            const SizedBox(height: Spacing.sm),
            Expanded(
              child: state.when(
                loading: () => const AppLoading(),
                error: (e, _) => EmptyState(
                  icon: Icons.error_outline_rounded,
                  title: 'Could not load skills',
                  message: '$e',
                  action: FilledButton(
                    onPressed: _c(ref).refresh,
                    child: const Text('Retry'),
                  ),
                ),
                data: (s) => s.items.isEmpty
                    ? EmptyState(
                        icon: Icons.bolt_rounded,
                        title: 'No skills yet',
                        message: 'Add your first skill.',
                        action: FilledButton.icon(
                          onPressed: () => _editor(context),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Add skill'),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.only(
                          top: Spacing.sm,
                          bottom: Spacing.huge,
                        ),
                        itemCount: s.items.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: Spacing.sm),
                        itemBuilder: (context, i) {
                          final skill = s.items[i];
                          return GlassContainer(
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            skill.name.isEmpty
                                                ? 'Untitled'
                                                : skill.name,
                                            style:
                                                context.textStyles.titleSmall,
                                          ),
                                          const SizedBox(width: Spacing.sm),
                                          Text(
                                            skill.category,
                                            style: context.textStyles.labelSmall
                                                ?.copyWith(
                                                  color: context
                                                      .colors
                                                      .onSurface
                                                      .withValues(alpha: 0.5),
                                                ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: Spacing.sm),
                                      ClipRRect(
                                        borderRadius: Radii.all(Radii.pill),
                                        child: LinearProgressIndicator(
                                          value: skill.proficiency / 100,
                                          minHeight: 6,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: Spacing.sm),
                                Text(
                                  '${skill.proficiency}%',
                                  style: context.textStyles.labelLarge,
                                ),
                                CmsActionMenu(
                                  entity: skill,
                                  onSelected: (a) =>
                                      _action(context, ref, a, skill),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SkillEditor extends ConsumerStatefulWidget {
  const _SkillEditor({this.existing});
  final Skill? existing;

  @override
  ConsumerState<_SkillEditor> createState() => _SkillEditorState();
}

class _SkillEditorState extends ConsumerState<_SkillEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _category;
  late double _proficiency;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.existing?.name ?? '');
    _category = TextEditingController(
      text: widget.existing?.category ?? 'General',
    );
    _proficiency = (widget.existing?.proficiency ?? 70).toDouble();
  }

  @override
  void dispose() {
    _name.dispose();
    _category.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final ws = ref.read(activeWorkspaceIdProvider);
    if (ws == null) return;
    setState(() => _saving = true);

    final uid = ref.read(supabaseServiceProvider).currentUser?.id;
    final base =
        widget.existing ?? Skill.draft(workspaceId: ws, createdBy: uid);
    final entity = base.copyWith(
      name: _name.text.trim(),
      category: _category.text.trim(),
      proficiency: _proficiency.round(),
    );

    final c = ref.read(skillsControllerProvider.notifier);
    final failure = widget.existing == null
        ? await c.createEntity(entity)
        : await c.updateEntity(entity);

    if (!mounted) return;
    setState(() => _saving = false);
    if (failure == null) {
      AppSnackbar.show(context, 'Skill saved', type: AppMessageType.success);
      Navigator.of(context).pop(true);
    } else {
      AppSnackbar.show(context, failure.message, type: AppMessageType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.existing == null ? 'Add skill' : 'Edit skill',
                style: context.textStyles.titleLarge,
              ),
              const SizedBox(height: Spacing.lg),
              AppTextField(
                label: 'Name',
                controller: _name,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Name is required' : null,
              ),
              const SizedBox(height: Spacing.md),
              AppTextField(label: 'Category', controller: _category),
              const SizedBox(height: Spacing.md),
              Text(
                'Proficiency: ${_proficiency.round()}%',
                style: context.textStyles.labelLarge,
              ),
              Slider(
                value: _proficiency,
                max: 100,
                divisions: 20,
                label: '${_proficiency.round()}%',
                onChanged: (v) => setState(() => _proficiency = v),
              ),
              const SizedBox(height: Spacing.md),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
