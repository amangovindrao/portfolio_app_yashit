import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_os/core/error/failures.dart';
import 'package:portfolio_os/core/result/result.dart';
import 'package:portfolio_os/shared/models/enums.dart';

void main() {
  group('Result', () {
    test('success carries its value and folds onSuccess', () {
      const result = Result<int>.success(42);
      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull, 42);
      expect(result.fold((_) => 'fail', (v) => 'ok:$v'), 'ok:42');
    });

    test('failure carries its failure and folds onFailure', () {
      const result = Result<int>.failure(UnknownFailure());
      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<UnknownFailure>());
    });

    test('map transforms success and preserves failure', () {
      const ok = Result<int>.success(2);
      expect(ok.map((v) => v * 10).valueOrNull, 20);

      const err = Result<int>.failure(CacheFailure(message: 'x'));
      expect(err.map((v) => v * 10).isFailure, isTrue);
    });
  });

  group('WorkspaceRole', () {
    test('privilege ordering is respected', () {
      expect(WorkspaceRole.owner.canManageMembers, isTrue);
      expect(WorkspaceRole.editor.canEdit, isTrue);
      expect(WorkspaceRole.viewer.canEdit, isFalse);
      expect(WorkspaceRole.guest.canView, isTrue);
      expect(WorkspaceRole.owner.outranks(WorkspaceRole.guest), isTrue);
    });

    test('fromString falls back to viewer', () {
      expect(WorkspaceRole.fromString('nonsense'), WorkspaceRole.viewer);
      expect(WorkspaceRole.fromString('admin'), WorkspaceRole.admin);
    });
  });
}
