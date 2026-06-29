import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../design_system/theme/app_theme_extension.dart';
import '../../../../design_system/tokens/breakpoints.dart';
import '../../../achievements/presentation/pages/achievements_page.dart';
import '../../../certificates/presentation/pages/certificates_page.dart';
import '../../../education/presentation/pages/education_page.dart';
import '../../../experience/presentation/pages/experience_page.dart';
import '../../../profile/presentation/profile_page.dart';
import '../../../projects/presentation/pages/projects_page.dart';
import '../../../search/presentation/search_page.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../../../skills/presentation/pages/skills_page.dart';
import '../../../vault/presentation/pages/vault_gate.dart';
import '../../../workspace/presentation/pages/workspace_page.dart';
import '../cms_sections.dart';
import '../controllers/dashboard_controller.dart';
import '../widgets/cms_sidebar.dart';
import '../widgets/module_scaffold_view.dart';
import 'home_dashboard_page.dart';

/// The CMS dashboard shell. A premium liquid-glass layout: a persistent glass
/// sidebar on tablet/desktop and a drawer on phone, with the active section's
/// screen rendered in the content area. Section ↔ screen mapping lives here.
class CmsShell extends ConsumerWidget {
  const CmsShell({super.key});

  Widget _bodyFor(CmsSection section) {
    // Sections with a dedicated screen render it; the rest use the shared
    // engine view until their screen is surfaced in the shell.
    switch (section) {
      case CmsSection.dashboard:
        return const HomeDashboardPage();
      case CmsSection.projects:
        return const ProjectsPage();
      case CmsSection.experience:
        return const ExperiencePage();
      case CmsSection.education:
        return const EducationPage();
      case CmsSection.skills:
        return const SkillsPage();
      case CmsSection.certificates:
        return const CertificatesPage();
      case CmsSection.achievements:
        return const AchievementsPage();
      case CmsSection.vault:
        return const VaultGate();
      case CmsSection.search:
        return const SearchPage();
      case CmsSection.workspace:
        return const WorkspacePage();
      case CmsSection.profile:
        return const ProfilePage();
      case CmsSection.settings:
        return const SettingsPage();
      case CmsSection.portfolio:
      case CmsSection.resume:
      case CmsSection.gallery:
      case CmsSection.blogs:
      case CmsSection.seo:
      case CmsSection.geo:
      case CmsSection.analytics:
      case CmsSection.versionHistory:
      case CmsSection.theme:
        return ModuleScaffoldView(section: section);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final section = ref.watch(activeSectionProvider);
    final glass =
        Theme.of(context).extension<AppGlassTheme>() ?? AppGlassTheme.fallback;
    final isWide = context.width >= Breakpoints.tablet;

    final background = BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: glass.scaffoldGradient,
      ),
    );

    if (isWide) {
      return DecoratedBox(
        decoration: background,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Row(
              children: [
                const CmsSidebar(),
                const VerticalDivider(width: 1),
                Expanded(child: _bodyFor(section)),
              ],
            ),
          ),
        ),
      );
    }

    return DecoratedBox(
      decoration: background,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(section.label)),
        drawer: Drawer(
          child: SafeArea(
            child: CmsSidebar(onSelect: () => Navigator.pop(context)),
          ),
        ),
        body: _bodyFor(section),
      ),
    );
  }
}
