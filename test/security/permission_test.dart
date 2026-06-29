import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_os/core/auth/permission.dart';
import 'package:portfolio_os/shared/models/enums.dart';

void main() {
  group('WorkspaceRole', () {
    test('privilege ordering owner → guest', () {
      expect(WorkspaceRole.owner.outranks(WorkspaceRole.admin), isTrue);
      expect(WorkspaceRole.admin.outranks(WorkspaceRole.editor), isTrue);
      expect(WorkspaceRole.editor.outranks(WorkspaceRole.guest), isTrue);
      expect(WorkspaceRole.guest.outranks(WorkspaceRole.owner), isFalse);
    });

    test('wireName round-trips for SaaS roles', () {
      expect(WorkspaceRole.superAdmin.wireName, 'super_admin');
      expect(WorkspaceRole.contentWriter.wireName, 'content_writer');
      expect(WorkspaceRole.fromString('super_admin'), WorkspaceRole.superAdmin);
      expect(
        WorkspaceRole.fromString('content_writer'),
        WorkspaceRole.contentWriter,
      );
      expect(WorkspaceRole.fromString('unknown'), WorkspaceRole.viewer);
    });
  });

  group('RbacPolicy', () {
    test('owner has every permission', () {
      for (final p in Permission.values) {
        expect(WorkspaceRole.owner.can(p), isTrue, reason: p.name);
      }
    });

    test('super admin cannot transfer ownership or delete workspace', () {
      expect(
        WorkspaceRole.superAdmin.can(Permission.transferOwnership),
        isFalse,
      );
      expect(WorkspaceRole.superAdmin.can(Permission.deleteWorkspace), isFalse);
      expect(WorkspaceRole.superAdmin.can(Permission.manageMembers), isTrue);
    });

    test('content writer can create/edit but not publish or delete', () {
      expect(WorkspaceRole.contentWriter.can(Permission.createContent), isTrue);
      expect(WorkspaceRole.contentWriter.can(Permission.editContent), isTrue);
      expect(
        WorkspaceRole.contentWriter.can(Permission.publishContent),
        isFalse,
      );
      expect(
        WorkspaceRole.contentWriter.can(Permission.deleteContent),
        isFalse,
      );
    });

    test('viewer and guest are read-only; only admins+ manage members', () {
      expect(WorkspaceRole.viewer.can(Permission.createContent), isFalse);
      expect(WorkspaceRole.guest.can(Permission.viewContent), isTrue);
      expect(WorkspaceRole.guest.can(Permission.manageMembers), isFalse);
      expect(WorkspaceRole.admin.can(Permission.manageMembers), isTrue);
      expect(WorkspaceRole.manager.can(Permission.manageMembers), isFalse);
    });
  });
}
