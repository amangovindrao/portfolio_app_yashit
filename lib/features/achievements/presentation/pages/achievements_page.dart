import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/app_providers.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/extensions/date_extensions.dart';
import '../../../../design_system/components/feedback/app_snackbar.dart';
import '../../../../design_system/components/inputs/app_text_field.dart';
import '../../../../design_system/tokens/spacing.dart';
import '../../../../shared/presentation/cms_list_scaffold.dart';
import '../../../workspace/presentation/controllers/workspace_controller.dart';
import '../../domain/entities/achievement.dart';
import '../controllers/achievements_controller.dart';

/// Achievements CMS screen on the generic [CmsListScaffold].
class AchievementsPage extends StatelessWidget {
  const AchievementsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return CmsListScaffold<Achievement>(
      provider: achievementsControllerProvider,
      tableName: 'achievements',
      title: 'Achievements',
      addLabel: 'Add achievement',
      searchHint: 'Search achievements…',
      emptyIcon: Icons.emoji_events_rounded,
      emptyTitle: 'No achievements yet',
      rowBuilder: (context, a) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            a.title.isEmpty ? 'Untitled' : a.title,
            style: context.textStyles.titleMedium,
          ),
          if (a.description.isNotEmpty)
            Text(
              a.description,
              style: context.textStyles.bodySmall?.copyWith(
                color: context.colors.onSurface.withValues(alpha: 0.6),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          if (a.achievedAt != null)
            Padding(
              padding: const EdgeInsets.only(top: Spacing.xxs),
              child: Text(
                a.achievedAt!.yMMMd,
                style: context.textStyles.labelSmall,
              ),
            ),
        ],
      ),
      editorBuilder: (context, existing) =>
          _AchievementEditor(existing: existing),
    );
  }
}

class _AchievementEditor extends ConsumerStatefulWidget {
  const _AchievementEditor({this.existing});
  final Achievement? existing;

  @override
  ConsumerState<_AchievementEditor> createState() => _AchievementEditorState();
}

class _AchievementEditorState extends ConsumerState<_AchievementEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  DateTime? _achievedAt;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.existing?.title ?? '');
    _description = TextEditingController(
      text: widget.existing?.description ?? '',
    );
    _achievedAt = widget.existing?.achievedAt;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _achievedAt ?? DateTime.now(),
      firstDate: DateTime(1970),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _achievedAt = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final ws = ref.read(activeWorkspaceIdProvider);
    if (ws == null) return;
    setState(() => _saving = true);
    final uid = ref.read(supabaseServiceProvider).currentUser?.id;
    final base =
        widget.existing ?? Achievement.draft(workspaceId: ws, createdBy: uid);
    final entity = base.copyWith(
      title: _title.text.trim(),
      description: _description.text.trim(),
      achievedAt: _achievedAt,
    );
    final c = ref.read(achievementsControllerProvider.notifier);
    final failure = widget.existing == null
        ? await c.createEntity(entity)
        : await c.updateEntity(entity);
    if (!mounted) return;
    setState(() => _saving = false);
    if (failure == null) {
      AppSnackbar.show(
        context,
        'Achievement saved',
        type: AppMessageType.success,
      );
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
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.existing == null
                      ? 'Add achievement'
                      : 'Edit achievement',
                  style: context.textStyles.titleLarge,
                ),
                const SizedBox(height: Spacing.lg),
                AppTextField(
                  label: 'Title',
                  controller: _title,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Title is required'
                      : null,
                ),
                const SizedBox(height: Spacing.md),
                AppTextField(
                  label: 'Description',
                  controller: _description,
                  maxLines: 4,
                  minLines: 2,
                ),
                const SizedBox(height: Spacing.md),
                OutlinedButton.icon(
                  onPressed: _pick,
                  icon: const Icon(Icons.event_rounded),
                  label: Text(_achievedAt?.yMMMd ?? 'Date achieved'),
                ),
                const SizedBox(height: Spacing.lg),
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
      ),
    );
  }
}
