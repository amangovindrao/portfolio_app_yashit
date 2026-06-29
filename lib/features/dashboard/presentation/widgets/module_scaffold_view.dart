import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../design_system/components/glass/glass_container.dart';
import '../../../../design_system/components/layout/responsive_scaffold.dart';
import '../../../../design_system/tokens/spacing.dart';
import '../cms_sections.dart';

/// Shown for sections whose dedicated screen is not wired into the shell yet.
///
/// This is intentionally honest (not fake data): it states that the module runs
/// on the same generic CMS engine as Projects/Skills and will surface its
/// screen here. Building a new section is a card + editor + a 3-line controller.
class ModuleScaffoldView extends StatelessWidget {
  const ModuleScaffoldView({required this.section, super.key});

  final CmsSection section;

  @override
  Widget build(BuildContext context) {
    return ResponsiveContent(
      child: Center(
        child: GlassContainer(
          padding: const EdgeInsets.all(Spacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(section.icon, size: 48, color: context.colors.primary),
              const SizedBox(height: Spacing.md),
              Text(section.label, style: context.textStyles.headlineSmall),
              const SizedBox(height: Spacing.sm),
              SizedBox(
                width: 420,
                child: Text(
                  'The ${section.label} module is powered by the shared CMS '
                  'engine (create · edit · publish · version · reorder). Its '
                  'screen plugs into this shell exactly like Projects & Skills.',
                  textAlign: TextAlign.center,
                  style: context.textStyles.bodyMedium?.copyWith(
                    color: context.colors.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
