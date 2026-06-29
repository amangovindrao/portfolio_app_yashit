/// Aggregated metrics for the home dashboard. Everything here is derived from
/// real Supabase data (content counts, profile completeness, analytics events,
/// activity log) — no hardcoded numbers.
class DashboardStats {
  const DashboardStats({
    required this.profileCompletion,
    required this.portfolioScore,
    required this.seoScore,
    required this.geoScore,
    required this.totalProjects,
    required this.publishedProjects,
    required this.featuredProjects,
    required this.draftProjects,
    required this.totalSkills,
    required this.totalCertificates,
    required this.totalExperience,
    required this.totalEducation,
    required this.totalBlogs,
    required this.visitorsToday,
    required this.visitorsWeek,
    required this.visitorsMonth,
    required this.resumeDownloads,
    required this.recentActivity,
  });

  const DashboardStats.empty()
    : profileCompletion = 0,
      portfolioScore = 0,
      seoScore = 0,
      geoScore = 0,
      totalProjects = 0,
      publishedProjects = 0,
      featuredProjects = 0,
      draftProjects = 0,
      totalSkills = 0,
      totalCertificates = 0,
      totalExperience = 0,
      totalEducation = 0,
      totalBlogs = 0,
      visitorsToday = 0,
      visitorsWeek = 0,
      visitorsMonth = 0,
      resumeDownloads = 0,
      recentActivity = const [];

  final int profileCompletion; // 0..100
  final int portfolioScore; // 0..100
  final int seoScore;
  final int geoScore;

  final int totalProjects;
  final int publishedProjects;
  final int featuredProjects;
  final int draftProjects;
  final int totalSkills;
  final int totalCertificates;
  final int totalExperience;
  final int totalEducation;
  final int totalBlogs;

  final int visitorsToday;
  final int visitorsWeek;
  final int visitorsMonth;
  final int resumeDownloads;

  final List<ActivityEntry> recentActivity;
}

/// A single audit-trail row surfaced under "Latest Activities".
class ActivityEntry {
  const ActivityEntry({
    required this.action,
    required this.entityTable,
    required this.createdAt,
  });

  factory ActivityEntry.fromMap(Map<String, dynamic> map) => ActivityEntry(
    action: map['action'] as String? ?? 'updated',
    entityTable: map['entity_table'] as String? ?? '',
    createdAt:
        DateTime.tryParse(map['created_at'] as String? ?? '') ?? DateTime.now(),
  );

  final String action;
  final String entityTable;
  final DateTime createdAt;
}
