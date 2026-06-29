import '../../dashboard/presentation/cms_sections.dart';

/// A single unified hit from global search, normalized across every section so
/// one list can render results from Projects, Skills, Vault, etc.
class SearchResult {
  const SearchResult({
    required this.section,
    required this.id,
    required this.title,
    this.subtitle,
  });

  /// The section this result belongs to (drives the icon + navigation target).
  final CmsSection section;
  final String id;
  final String title;
  final String? subtitle;
}
