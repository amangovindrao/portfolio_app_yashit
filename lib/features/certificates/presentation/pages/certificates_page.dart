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
import '../../domain/entities/certificate.dart';
import '../controllers/certificates_controller.dart';

/// Certificates CMS screen on the generic [CmsListScaffold].
class CertificatesPage extends StatelessWidget {
  const CertificatesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return CmsListScaffold<Certificate>(
      provider: certificatesControllerProvider,
      tableName: 'certificates',
      title: 'Certificates',
      addLabel: 'Add certificate',
      searchHint: 'Search certificates…',
      emptyIcon: Icons.verified_rounded,
      emptyTitle: 'No certificates yet',
      rowBuilder: (context, c) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            c.title.isEmpty ? 'Untitled' : c.title,
            style: context.textStyles.titleMedium,
          ),
          Text(
            c.issuer,
            style: context.textStyles.bodySmall?.copyWith(
              color: context.colors.onSurface.withValues(alpha: 0.6),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: Spacing.xxs),
            child: Text(
              [
                if (c.issuedAt != null) 'Issued ${c.issuedAt!.monthYear}',
                if (c.expiresAt != null)
                  c.isExpired
                      ? 'Expired ${c.expiresAt!.monthYear}'
                      : 'Expires ${c.expiresAt!.monthYear}',
              ].join(' · '),
              style: context.textStyles.labelSmall,
            ),
          ),
        ],
      ),
      editorBuilder: (context, existing) =>
          _CertificateEditor(existing: existing),
    );
  }
}

class _CertificateEditor extends ConsumerStatefulWidget {
  const _CertificateEditor({this.existing});
  final Certificate? existing;

  @override
  ConsumerState<_CertificateEditor> createState() => _CertificateEditorState();
}

class _CertificateEditorState extends ConsumerState<_CertificateEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _issuer;
  late final TextEditingController _credentialId;
  late final TextEditingController _credentialUrl;
  DateTime? _issued;
  DateTime? _expires;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final c = widget.existing;
    _title = TextEditingController(text: c?.title ?? '');
    _issuer = TextEditingController(text: c?.issuer ?? '');
    _credentialId = TextEditingController(text: c?.credentialId ?? '');
    _credentialUrl = TextEditingController(text: c?.credentialUrl ?? '');
    _issued = c?.issuedAt;
    _expires = c?.expiresAt;
  }

  @override
  void dispose() {
    for (final c in [_title, _issuer, _credentialId, _credentialUrl]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pick({required bool issued}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: (issued ? _issued : _expires) ?? DateTime.now(),
      firstDate: DateTime(1970),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => issued ? _issued = picked : _expires = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final ws = ref.read(activeWorkspaceIdProvider);
    if (ws == null) return;
    setState(() => _saving = true);
    final uid = ref.read(supabaseServiceProvider).currentUser?.id;
    final base =
        widget.existing ?? Certificate.draft(workspaceId: ws, createdBy: uid);
    final entity = base.copyWith(
      title: _title.text.trim(),
      issuer: _issuer.text.trim(),
      credentialId: _credentialId.text.trim(),
      credentialUrl: _credentialUrl.text.trim(),
      issuedAt: _issued,
      expiresAt: _expires,
    );
    final c = ref.read(certificatesControllerProvider.notifier);
    final failure = widget.existing == null
        ? await c.createEntity(entity)
        : await c.updateEntity(entity);
    if (!mounted) return;
    setState(() => _saving = false);
    if (failure == null) {
      AppSnackbar.show(
        context,
        'Certificate saved',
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
                      ? 'Add certificate'
                      : 'Edit certificate',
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
                AppTextField(label: 'Issuer', controller: _issuer),
                const SizedBox(height: Spacing.md),
                AppTextField(label: 'Credential ID', controller: _credentialId),
                const SizedBox(height: Spacing.md),
                AppTextField(
                  label: 'Verification URL',
                  controller: _credentialUrl,
                ),
                const SizedBox(height: Spacing.md),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _pick(issued: true),
                        child: Text(_issued?.monthYear ?? 'Issued date'),
                      ),
                    ),
                    const SizedBox(width: Spacing.md),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _pick(issued: false),
                        child: Text(_expires?.monthYear ?? 'Expiry date'),
                      ),
                    ),
                  ],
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
