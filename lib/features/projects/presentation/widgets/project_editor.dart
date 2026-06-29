import 'package:flutter/material.dart' hide Visibility;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/app_providers.dart';
import '../../../../core/extensions/string_extensions.dart';
import '../../../../design_system/components/feedback/app_snackbar.dart';
import '../../../../design_system/components/inputs/app_text_field.dart';
import '../../../../design_system/components/inputs/tags_field.dart';
import '../../../../design_system/tokens/spacing.dart';
import '../../../../shared/models/enums.dart';
import '../../../workspace/presentation/controllers/workspace_controller.dart';
import '../../domain/entities/project.dart';
import '../controllers/projects_controller.dart';

/// Create/Edit form for a Project. Passing [existing] switches to edit mode.
/// Slug auto-derives from the title unless the user edits it. Persists through
/// the [ProjectsController] so the list refreshes automatically.
class ProjectEditor extends ConsumerStatefulWidget {
  const ProjectEditor({this.existing, super.key});

  final Project? existing;

  @override
  ConsumerState<ProjectEditor> createState() => _ProjectEditorState();
}

class _ProjectEditorState extends ConsumerState<ProjectEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _slug;
  late final TextEditingController _summary;
  late final TextEditingController _description;
  late final TextEditingController _repo;
  late final TextEditingController _live;
  late final TextEditingController _demo;

  late List<String> _tags;
  late List<String> _techStack;
  late Visibility _visibility;
  late bool _featured;
  late bool _pinned;
  bool _slugEdited = false;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    _title = TextEditingController(text: p?.title ?? '');
    _slug = TextEditingController(text: p?.slug ?? '');
    _summary = TextEditingController(text: p?.summary ?? '');
    _description = TextEditingController(text: p?.description ?? '');
    _repo = TextEditingController(text: p?.repoUrl ?? '');
    _live = TextEditingController(text: p?.liveUrl ?? '');
    _demo = TextEditingController(text: p?.demoUrl ?? '');
    _tags = List.of(p?.tags ?? const []);
    _techStack = List.of(p?.techStack ?? const []);
    _visibility = p?.visibility ?? Visibility.private;
    _featured = p?.isFeatured ?? false;
    _pinned = p?.isPinned ?? false;
    _slugEdited = (p?.slug ?? '').isNotEmpty;
  }

  @override
  void dispose() {
    for (final c in [
      _title,
      _slug,
      _summary,
      _description,
      _repo,
      _live,
      _demo,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save({required bool publish}) async {
    if (!_formKey.currentState!.validate()) return;
    final ws = ref.read(activeWorkspaceIdProvider);
    if (ws == null) {
      AppSnackbar.show(
        context,
        'No active workspace.',
        type: AppMessageType.error,
      );
      return;
    }
    setState(() => _saving = true);

    final uid = ref.read(supabaseServiceProvider).currentUser?.id;
    final base =
        widget.existing ?? Project.draft(workspaceId: ws, createdBy: uid);
    final entity = base.copyWith(
      title: _title.text.trim(),
      slug: _slug.text.trim().isEmpty
          ? _title.text.trim().slug
          : _slug.text.trim().slug,
      summary: _summary.text.trim(),
      description: _description.text.trim(),
      tags: _tags,
      techStack: _techStack,
      repoUrl: _repo.text.trim(),
      liveUrl: _live.text.trim(),
      demoUrl: _demo.text.trim(),
      visibility: publish ? Visibility.public : _visibility,
      status: publish ? RecordStatus.active : base.status,
      isFeatured: _featured,
      isPinned: _pinned,
    );

    final controller = ref.read(projectsControllerProvider.notifier);
    final failure = _isEdit
        ? await controller.updateEntity(entity)
        : await controller.createEntity(entity);

    if (!mounted) return;
    setState(() => _saving = false);
    if (failure == null) {
      AppSnackbar.show(
        context,
        publish ? 'Project published' : 'Project saved',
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
                  _isEdit ? 'Edit project' : 'New project',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: Spacing.lg),
                AppTextField(
                  label: 'Title',
                  controller: _title,
                  hint: 'My amazing project',
                  textInputAction: TextInputAction.next,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Title is required'
                      : null,
                  onChanged: (v) {
                    if (!_slugEdited) _slug.text = v.slug;
                  },
                ),
                const SizedBox(height: Spacing.md),
                AppTextField(
                  label: 'Slug',
                  controller: _slug,
                  hint: 'my-amazing-project',
                  onChanged: (_) => _slugEdited = true,
                ),
                const SizedBox(height: Spacing.md),
                AppTextField(
                  label: 'Summary',
                  controller: _summary,
                  hint: 'One-line description',
                  maxLines: 2,
                ),
                const SizedBox(height: Spacing.md),
                AppTextField(
                  label: 'Description',
                  controller: _description,
                  hint: 'Full description (Markdown supported)',
                  maxLines: 6,
                  minLines: 3,
                ),
                const SizedBox(height: Spacing.md),
                TagsField(
                  label: 'Tags',
                  values: _tags,
                  onChanged: (v) => setState(() => _tags = v),
                ),
                const SizedBox(height: Spacing.md),
                TagsField(
                  label: 'Tech stack',
                  values: _techStack,
                  hint: 'Flutter, Supabase, …',
                  onChanged: (v) => setState(() => _techStack = v),
                ),
                const SizedBox(height: Spacing.md),
                AppTextField(label: 'Repository URL', controller: _repo),
                const SizedBox(height: Spacing.md),
                AppTextField(label: 'Live URL', controller: _live),
                const SizedBox(height: Spacing.md),
                AppTextField(label: 'Demo / video URL', controller: _demo),
                const SizedBox(height: Spacing.md),
                DropdownButtonFormField<Visibility>(
                  value: _visibility,
                  decoration: const InputDecoration(labelText: 'Visibility'),
                  items: Visibility.values
                      .map(
                        (v) => DropdownMenuItem(value: v, child: Text(v.name)),
                      )
                      .toList(),
                  onChanged: (v) =>
                      setState(() => _visibility = v ?? _visibility),
                ),
                const SizedBox(height: Spacing.sm),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Featured'),
                  value: _featured,
                  onChanged: (v) => setState(() => _featured = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Pinned'),
                  value: _pinned,
                  onChanged: (v) => setState(() => _pinned = v),
                ),
                const SizedBox(height: Spacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _saving ? null : () => _save(publish: false),
                        child: const Text('Save draft'),
                      ),
                    ),
                    const SizedBox(width: Spacing.md),
                    Expanded(
                      child: FilledButton(
                        onPressed: _saving ? null : () => _save(publish: true),
                        child: _saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Publish'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
