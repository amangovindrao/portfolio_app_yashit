import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_os/features/achievements/domain/entities/achievement.dart';
import 'package:portfolio_os/features/certificates/domain/entities/certificate.dart';
import 'package:portfolio_os/features/education/domain/entities/education.dart';
import 'package:portfolio_os/features/experience/domain/entities/experience.dart';

void main() {
  group('Experience', () {
    test('serializes dates as date-only and round-trips', () {
      final e = Experience.draft(workspaceId: 'ws').copyWith(
        company: 'Acme',
        role: 'Engineer',
        startDate: DateTime(2022, 3, 15),
        isCurrent: true,
      );
      final map = e.toMap();
      expect(map['start_date'], '2022-03-15');
      expect(map['is_current'], true);
      expect(map['role'], 'Engineer');

      final restored = Experience.fromMap(
        map..['created_at'] = DateTime.now().toIso8601String(),
      );
      expect(restored.company, 'Acme');
      expect(restored.title, 'Engineer'); // title maps to role
    });
  });

  group('Education', () {
    test('title falls back to institution', () {
      final ed = Education.draft(
        workspaceId: 'ws',
      ).copyWith(institution: 'MIT', degree: 'BSc');
      expect(ed.title, 'MIT');
      expect(ed.toMap()['degree'], 'BSc');
    });
  });

  group('Certificate', () {
    test('detects expiry', () {
      final expired = Certificate.draft(
        workspaceId: 'ws',
      ).copyWith(title: 'AWS', expiresAt: DateTime(2000));
      expect(expired.isExpired, isTrue);

      final valid = Certificate.draft(
        workspaceId: 'ws',
      ).copyWith(title: 'GCP', expiresAt: DateTime(2999));
      expect(valid.isExpired, isFalse);
    });
  });

  group('Achievement', () {
    test('toMap includes achieved_at as date-only when set', () {
      final a = Achievement.draft(
        workspaceId: 'ws',
      ).copyWith(title: 'Hackathon Winner', achievedAt: DateTime(2023, 11, 5));
      expect(a.toMap()['achieved_at'], '2023-11-05');
      expect(a.title, 'Hackathon Winner');
    });
  });
}
