import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/app_providers.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/extensions/date_extensions.dart';
import '../../../../design_system/components/feedback/app_snackbar.dart';
import '../../../../design_system/components/inputs/app_text_field.dart';
import '../../../../design_system/components/inputs/tags_field.dart';
import '../../../../design_system/tokens/spacing.dart';
import '../../../../shared/presentation/cms_list_scaffold.dart';
import '../../../workspace/presentation/controllers/workspace_controller.dart';
import '../../domain/entities/experience.dart';
import '../controllers/experience_controller.dart';

/// Experience CMS screen, built entirely on the generic [CmsListScaffold].
class ExperiencePage extends StatelessWidget {
  const ExperiencePage({super.key});

  @override
  Widget build(BuildContext context) {
    return CmsListScaffold<Experience>(
      provider: experienceControllerProvider,
      tableName: 'experience',
      title: 'Experience',
      addLabel: 'Add experience',
      searchHint: 'Search experience…',
      emptyIcon: Icons.work_rounded,
      emptyTitle: 'No experience yet',
      rowBuilder: (context, e) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            e.role.isEmpty ? 'Untitled role' : e.role,
            style: context.textStyles.titleMedium,
          ),
          Text(
            [
              e.company,
              e.employmentType,
              e.location,
            ].where((s) => s.isNotEmpty).join(' · '),
            style: context.textStyles.bodySmall?.copyWith(
              color: context.colors.onSurface.withValues(alpha: 0.6),
            ),
          ),
          if (e.startDate != null)
            Padding(
              padding: const EdgeInsets.only(top: Spacing.xxs),
              child: Text(
                '${e.startDate!.monthYear} — '
                '${e.isCurrent ? 'Present' : e.endDate?.monthYear ?? '—'}',
                style: context.textStyles.labelSmall,
              ),
            ),
        ],
      ),
      editorBuilder: (context, existing) =>
          _ExperienceEditor(existing: existing),
    );
  }
}

class _ExperienceEditor extends ConsumerStatefulWidget {
  const _ExperienceEditor({this.existing});
  final Experience? existing;

  @override
  ConsumerState<_ExperienceEditor> createState() => _ExperienceEditorState();
}

class _ExperienceEditorState extends ConsumerState<_ExperienceEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _company;
  late final TextEditingController _role;
  late final TextEditingController _location;
  late final TextEditingController _website;
  late final TextEditingController _description;
  late List<String> _tech;
  late String _employmentType;
  DateTime? _start;
  DateTime? _end;
  late bool _current;
  bool _saving = false;

  static const _types = [
    'Full-time',
    'Part-time',
    'Contract',
    'Internship',
    'Freelance',
  ];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _company = TextEditingController(text: e?.company ?? '');
    _role = TextEditingController(text: e?.role ?? '');
    _location = TextEditingController(text: e?.location ?? '');
    _website = TextEditingController(text: e?.website ?? '');
    _description = TextEditingController(text: e?.description ?? '');
    _tech = List.of(e?.technologies ?? const []);
    _employmentType = e?.employmentType.isNotEmpty ?? false
        ? e!.employmentType
        : _types.first;
    if (!_types.contains(_employmentType)) _employmentType = _types.first;
    _start = e?.startDate;
    _end = e?.endDate;
    _current = e?.isCurrent ?? false;
  }

  @override
  void dispose() {
    for (final c in [_company, _role, _location, _website, _description]) {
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
    if (picked != null) {
      setState(() => start ? _start = picked : _end = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final ws = ref.read(activeWorkspaceIdProvider);
    if (ws == null) return;
    setState(() => _saving = true);
    final uid = ref.read(supabaseServiceProvider).currentUser?.id;
    final base =
        widget.existing ?? Experience.draft(workspaceId: ws, createdBy: uid);
    final entity = base.copyWith(
      company: _company.text.trim(),
      role: _role.text.trim(),
      location: _location.text.trim(),
      website: _website.text.trim(),
      description: _description.text.trim(),
      technologies: _tech,
      employmentType: _employmentType,
      startDate: _start,
      endDate: _current ? null : _end,
      isCurrent: _current,
    );
    final c = ref.read(experienceControllerProvider.notifier);
    final failure = widget.existing == null
        ? await c.createEntity(entity)
        : await c.updateEntity(entity);
    if (!mounted) return;
    setState(() => _saving = false);
    if (failure == null) {
      AppSnackbar.show(
        context,
        'Experience saved',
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
                      ? 'Add experience'
                      : 'Edit experience',
                  style: context.textStyles.titleLarge,
                ),
                const SizedBox(height: Spacing.lg),
                AppTextField(
                  label: 'Role',
                  controller: _role,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Role is required'
                      : null,
                ),
                const SizedBox(height: Spacing.md),
                AppTextField(
                  label: 'Company',
                  controller: _company,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Company is required'
                      : null,
                ),
                const SizedBox(height: Spacing.md),
                DropdownButtonFormField<String>(
                  value: _employmentType,
                  decoration: const InputDecoration(
                    labelText: 'Employment type',
                  ),
                  items: _types
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) =>
                      setState(() => _employmentType = v ?? _employmentType),
                ),
                const SizedBox(height: Spacing.md),
                AppTextField(label: 'Location', controller: _location),
                const SizedBox(height: Spacing.md),
                AppTextField(label: 'Website', controller: _website),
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
                        onPressed: _current ? null : () => _pick(start: false),
                        child: Text(
                          _current ? 'Present' : _end?.monthYear ?? 'End date',
                        ),
                      ),
                    ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('I currently work here'),
                  value: _current,
                  onChanged: (v) => setState(() => _current = v),
                ),
                const SizedBox(height: Spacing.sm),
                AppTextField(
                  label: 'Description',
                  controller: _description,
                  maxLines: 5,
                  minLines: 3,
                ),
                const SizedBox(height: Spacing.md),
                TagsField(
                  label: 'Technologies',
                  values: _tech,
                  onChanged: (v) => setState(() => _tech = v),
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
