import 'package:flutter/material.dart';

/// Registry of every CMS section shown in the dashboard navigation.
///
/// `isLive` marks sections with a fully implemented screen. New sections plug
/// in by flipping the flag once their feature module is built — the navigation,
/// routing and shell require no other change. This registry is the single
/// source of truth for the CMS information architecture.
enum CmsSection {
  dashboard('Dashboard', Icons.space_dashboard_rounded, isLive: true),
  portfolio('Portfolio', Icons.web_rounded),
  projects('Projects', Icons.rocket_launch_rounded, isLive: true),
  experience('Experience', Icons.work_rounded, isLive: true),
  education('Education', Icons.school_rounded, isLive: true),
  skills('Skills', Icons.bolt_rounded, isLive: true),
  certificates('Certificates', Icons.verified_rounded, isLive: true),
  achievements('Achievements', Icons.emoji_events_rounded, isLive: true),
  resume('Resume', Icons.description_rounded),
  gallery('Gallery', Icons.photo_library_rounded),
  blogs('Blogs', Icons.article_rounded),
  seo('SEO', Icons.travel_explore_rounded),
  geo('GEO', Icons.auto_awesome_rounded),
  analytics('Analytics', Icons.insights_rounded),
  vault('Vault', Icons.lock_rounded, isLive: true),
  search('Search', Icons.search_rounded, isLive: true),
  versionHistory('Version History', Icons.history_rounded),
  theme('Theme', Icons.palette_rounded),
  workspace('Workspace', Icons.workspaces_rounded, isLive: true),
  profile('Profile', Icons.person_rounded, isLive: true),
  settings('Settings', Icons.settings_rounded, isLive: true);

  const CmsSection(this.label, this.icon, {this.isLive = false});

  final String label;
  final IconData icon;

  /// Whether a production screen exists for this section yet.
  final bool isLive;

  /// Primary content sections shown in the main nav group.
  static const List<CmsSection> primary = [
    dashboard,
    portfolio,
    projects,
    experience,
    education,
    skills,
    certificates,
    achievements,
    resume,
    gallery,
    blogs,
  ];

  /// Growth / intelligence sections.
  static const List<CmsSection> growth = [seo, geo, analytics];

  /// System / workspace sections.
  static const List<CmsSection> system = [
    vault,
    search,
    versionHistory,
    theme,
    workspace,
    profile,
    settings,
  ];
}
