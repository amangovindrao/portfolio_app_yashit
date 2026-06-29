import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_os/features/projects/domain/entities/project.dart';
import 'package:portfolio_os/shared/models/enums.dart';

void main() {
  group('Project mapping', () {
    test('draft has a generated id and draft status', () {
      final p = Project.draft(workspaceId: 'ws-1', createdBy: 'user-1');
      expect(p.id, isNotEmpty);
      expect(p.workspaceId, 'ws-1');
      expect(p.status, RecordStatus.draft);
      expect(p.visibility, Visibility.private);
    });

    test('toMap nests link metadata under links', () {
      final p = Project.draft(workspaceId: 'ws-1').copyWith(
        title: 'My App',
        repoUrl: 'https://github.com/x',
        techStack: ['Flutter', 'Supabase'],
      );
      final map = p.toMap();
      final links = map['links'] as Map<String, dynamic>;
      expect(map['title'], 'My App');
      expect(links['repo'], 'https://github.com/x');
      expect(links['tech_stack'], ['Flutter', 'Supabase']);
    });

    test('fromMap reconstructs an equivalent entity', () {
      final original = Project.draft(workspaceId: 'ws-1').copyWith(
        title: 'Roundtrip',
        liveUrl: 'https://live.example',
        tags: ['a', 'b'],
        isFeatured: true,
      );
      final map = original.toMap()
        ..['created_at'] = DateTime.now().toIso8601String()
        ..['updated_at'] = DateTime.now().toIso8601String();

      final restored = Project.fromMap(map);
      expect(restored.title, 'Roundtrip');
      expect(restored.liveUrl, 'https://live.example');
      expect(restored.tags, ['a', 'b']);
      expect(restored.isFeatured, isTrue);
      expect(restored.isPublished, isFalse);
    });

    test('isPublished requires active status and public visibility', () {
      final published = Project.draft(
        workspaceId: 'ws-1',
      ).copyWith(status: RecordStatus.active, visibility: Visibility.public);
      expect(published.isPublished, isTrue);
    });
  });
}
