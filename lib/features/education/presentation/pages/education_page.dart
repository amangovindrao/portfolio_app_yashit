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
import '../../domain/entities/education.dart';
import '../controllers/education_controller.dart';

/// Education CMS screen on the generic [CmsListScaffold].
class EducationPage extends StatelessWidget {
  const EducationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return CmsListScaffold<Education>(
      provider: educationControllerProvider,
      tableName: 'education',
      title: 'Education',
      addLabel: 'Add education',
      searchHint: 'Search education…',
      emptyIcon: Icons.school_rounded,
      emptyTitle: 'No education yet',
      rowBuilder: (context, e) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            e.institution.isEmpty ? 'Untitled' : e.institution,
            style: context.textStyles.titleMedium,
          ),
          Text(
            [e.degree, e.field, e.grade].where((s) => s.isNotEmpty).join(' · '),
            style: context.textStyles.bodySmall?.copyWith(
              color: context.colors.onSurface.withValues(alpha: 0.6),
            ),
          ),
          if (e.startDate != null)
            Padding(
              padding: const EdgeInsets.only(top: Spacing.xxs),
              child: Text(
                '${e.startDate!.monthYear} — ${e.endDate?.monthYear ?? '—'}',
                style: context.textStyles.labelSmall,
              ),
            ),
        ],
      ),
      editorBuilder: (context, existing) =>
          _EducationEditor(existing: existing),
    );
  }
}

class _EducationEditor extends ConsumerStatefulWidget {
  const _EducationEditor({this.existing});
  final Education? existing;

  @override
  ConsumerState<_EducationEditor> createState() => _EducationEditorState();
}

class _EducationEditorState extends ConsumerState<_EducationEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _institution;
  late final TextEditingController _degree;
  late final TextEditingController _field;
  late final TextEditingController _location;
  late final TextEditingController _grade;
  late final TextEditingController _description;
  DateTime? _start;
  DateTime? _end;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _institution = TextEditingController(text: e?.institution ?? '');
    _degree = TextEditingController(text: e?.degree ?? '');
    _field = TextEditingController(text: e?.field ?? '');
    _location = TextEditingController(text: e?.location ?? '');
    _grade = TextEditingController(text: e?.grade ?? '');
    _description = TextEditingController(text: e?.description ?? '');
    _start = e?.startDate;
    _end = e?.endDate;
  }

  @override
  void dispose() {
    for (final c in [
      _institution,
      _degree,
      _field,
      _location,
      _grade,
      _description,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pick({required bool start}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: (start ? _start : _end) ?? DateTime.now(),
      firstDate: DateTime(1970),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => start ? _start = picked : _end = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final ws = ref.read(activeWorkspaceIdProvider);
    if (ws == null) return;
    setState(() => _saving = true);
    final uid = ref.read(supabaseServiceProvider).currentUser?.id;
    final base =
        widget.existing ?? Education.draft(workspaceId: ws, createdBy: uid);
    final entity = base.copyWith(
      institution: _institution.text.trim(),
      degree: _degree.text.trim(),
      field: _field.text.trim(),
      location: _location.text.trim(),
      grade: _grade.text.trim(),
      description: _description.text.trim(),
      startDate: _start,
      endDate: _end,
    );
    final c = ref.read(educationControllerProvider.notifier);
    final failure = widget.existing == null
        ? await c.createEntity(entity)
        : await c.updateEntity(entity);
    if (!mounted) return;
    setState(() => _saving = false);
    if (failure == null) {
      AppSnackbar.show(
        context,
        'Education saved',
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
                  widget.existing == null ? 'Add education' : 'Edit education',
                  style: context.textStyles.titleLarge,
                ),
                const SizedBox(height: Spacing.lg),
                AppTextField(
                  label: 'Institution',
                  controller: _institution,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Institution is required'
                      : null,
                ),
                const SizedBox(height: Spacing.md),
                AppTextField(label: 'Degree', controller: _degree),
                const SizedBox(height: Spacing.md),
                AppTextField(label: 'Field of study', controller: _field),
                const SizedBox(height: Spacing.md),
                AppTextField(label: 'Grade / CGPA', controller: _grade),
                const SizedBox(height: Spacing.md),
                AppTextField(label: 'Location', controller: _location),
                const SizedBox(height: Spacing.md),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _pick(start: true),
                        child: Text(_start?.monthYear ?? 'Start date'),
                      ),
                    ),
                    const SizedBox(width: Spacing.md),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _pick(start: false),
                        child: Text(_end?.monthYear ?? 'End date'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Spacing.md),
                AppTextField(
                  label: 'Description',
                  controller: _description,
                  maxLines: 4,
                  minLines: 2,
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
