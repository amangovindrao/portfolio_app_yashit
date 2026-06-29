import 'base_entity.dart';

/// Contract for any entity managed by the generic CMS engine.
///
/// Extends [BaseEntity] with the presentation/lifecycle affordances every CMS
/// section shares — a display [title], explicit [position] for manual
/// ordering, and [isPinned] / [isFeatured] flags. Because all content entities
/// satisfy this, a single set of generic widgets, controllers and repository
/// methods drives every section (Projects, Skills, Experience, …).
abstract interface class CmsEntity implements BaseEntity {
  /// Human-readable title used in lists, search and version labels.
  String get title;

  /// Manual sort order within its collection.
  int get position;

  bool get isPinned;
  bool get isFeatured;
}
