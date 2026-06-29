import '../../../core/constants/db_tables.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/result/result.dart';
import '../../../infrastructure/supabase/supabase_service.dart';
import '../domain/dashboard_stats.dart';

/// Computes home-dashboard metrics from live Supabase data.
///
/// Counts are derived from lightweight id projections (and capped) rather than
/// a server COUNT to keep the SDK surface simple; at scale these move to SQL
/// views / RPC. Scores are deterministic heuristics over real content.
class DashboardRepository {
  DashboardRepository(this._supa);

  final SupabaseService _supa;
  static const int _cap = 1000;

  Future<Result<DashboardStats>> load(String workspaceId) async {
    try {
      final counts = await Future.wait([
        _count(DbTables.projects, workspaceId),
        _count(DbTables.skills, workspaceId),
        _count(DbTables.certificates, workspaceId),
        _count(DbTables.experience, workspaceId),
        _count(DbTables.education, workspaceId),
        _count(DbTables.blogs, workspaceId),
      ]);

      final projects = await _supa.client
          .from(DbTables.projects)
          .select('status, visibility, is_featured')
          .eq('workspace_id', workspaceId)
          .neq('status', 'deleted')
          .limit(_cap);

      var published = 0;
      var featured = 0;
      var draft = 0;
      for (final p in projects.cast<Map<String, dynamic>>()) {
        if (p['status'] == 'active' && p['visibility'] == 'public') published++;
        if (p['is_featured'] == true) featured++;
        if (p['status'] == 'draft') draft++;
      }

      final profileCompletion = await _profileCompletion(workspaceId);
      final visitorsToday = await _events(workspaceId, since: _startOfDay());
      final visitorsWeek = await _events(workspaceId, since: _daysAgo(7));
      final visitorsMonth = await _events(workspaceId, since: _daysAgo(30));
      final downloads = await _events(
        workspaceId,
        since: _daysAgo(365),
        event: 'resume_download',
      );
      final activity = await _recentActivity(workspaceId);

      final portfolioScore = _portfolioScore(
        projects: counts[0],
        skills: counts[1],
        experience: counts[3],
        education: counts[4],
        profileCompletion: profileCompletion,
      );

      return Result.success(
        DashboardStats(
          profileCompletion: profileCompletion,
          portfolioScore: portfolioScore,
          seoScore: published == 0
              ? 0
              : ((published / counts[0]) * 100).round(),
          geoScore: counts[5] == 0 ? 0 : 60,
          totalProjects: counts[0],
          publishedProjects: published,
          featuredProjects: featured,
          draftProjects: draft,
          totalSkills: counts[1],
          totalCertificates: counts[2],
          totalExperience: counts[3],
          totalEducation: counts[4],
          totalBlogs: counts[5],
          visitorsToday: visitorsToday,
          visitorsWeek: visitorsWeek,
          visitorsMonth: visitorsMonth,
          resumeDownloads: downloads,
          recentActivity: activity,
        ),
      );
    } on Object catch (e, s) {
      return Result.failure(ErrorMapper.map(e, s));
    }
  }

  Future<int> _count(String table, String ws) async {
    final rows = await _supa.client
        .from(table)
        .select('id')
        .eq('workspace_id', ws)
        .neq('status', 'deleted')
        .limit(_cap);
    return rows.length;
  }

  Future<int> _events(
    String ws, {
    required DateTime since,
    String event = 'page_view',
  }) async {
    final rows = await _supa.client
        .from(DbTables.analytics)
        .select('id')
        .eq('workspace_id', ws)
        .eq('event', event)
        .gte('occurred_at', since.toUtc().toIso8601String())
        .limit(_cap);
    return rows.length;
  }

  Future<List<ActivityEntry>> _recentActivity(String ws) async {
    final rows = await _supa.client
        .from(DbTables.activityLogs)
        .select('action, entity_table, created_at')
        .eq('workspace_id', ws)
        .order('created_at', ascending: false)
        .limit(8);
    return rows
        .cast<Map<String, dynamic>>()
        .map(ActivityEntry.fromMap)
        .toList(growable: false);
  }

  Future<int> _profileCompletion(String ws) async {
    // Profile is tied to the user, not the workspace; we read the owner's row.
    final owner = await _supa.client
        .from(DbTables.workspaces)
        .select('owner_id')
        .eq('id', ws)
        .maybeSingle();
    final ownerId = owner?['owner_id'] as String?;
    if (ownerId == null) return 0;

    final profile = await _supa.client
        .from(DbTables.profiles)
        .select('display_name, handle, avatar_url, bio')
        .eq('user_id', ownerId)
        .maybeSingle();
    if (profile == null) return 0;

    final fields = ['display_name', 'handle', 'avatar_url', 'bio'];
    final filled = fields.where((f) {
      final v = profile[f];
      return v != null && v.toString().trim().isNotEmpty;
    }).length;
    return ((filled / fields.length) * 100).round();
  }

  int _portfolioScore({
    required int projects,
    required int skills,
    required int experience,
    required int education,
    required int profileCompletion,
  }) {
    // Weighted, deterministic heuristic over real content presence.
    var score = 0;
    score += (profileCompletion * 0.30).round();
    score += projects > 0 ? (projects >= 3 ? 25 : 12) : 0;
    score += skills > 0 ? (skills >= 5 ? 20 : 10) : 0;
    score += experience > 0 ? 15 : 0;
    score += education > 0 ? 10 : 0;
    return score.clamp(0, 100);
  }

  DateTime _startOfDay() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  DateTime _daysAgo(int days) => DateTime.now().subtract(Duration(days: days));
}
