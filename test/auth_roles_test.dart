import 'package:boardgames_web/auth/permissions.dart';
import 'package:boardgames_web/models/role.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Role levels and has()', () {
    test('levels increase member < staff < admin', () {
      expect(Role.member.level, 1);
      expect(Role.staff.level, 2);
      expect(Role.admin.level, 3);
    });

    test('has() compares minimum required role', () {
      expect(Role.member.has(Role.member), isTrue);
      expect(Role.member.has(Role.staff), isFalse);

      expect(Role.staff.has(Role.member), isTrue);
      expect(Role.staff.has(Role.staff), isTrue);
      expect(Role.staff.has(Role.admin), isFalse);

      expect(Role.admin.has(Role.admin), isTrue);
      expect(Role.admin.has(Role.member), isTrue);
    });

    test('parse role from string', () {
      expect(Role.parse('staff'), Role.staff);
      expect(Role.tryParse('admin'), Role.admin);
    });
  });

  group('permission matrix', () {
    test('member can view catalog only', () {
      expect(canViewCatalog(Role.member), isTrue);
      expect(canUseCrudForms(Role.member), isFalse);
      expect(canSoftDelete(Role.member), isFalse);
      expect(canHardDelete(Role.member), isFalse);
      expect(canAccessMembers(Role.member), isFalse);
      expect(canAccessAdminUsers(Role.member), isFalse);
    });

    test('staff can CRUD and soft delete but not hard delete/admin', () {
      expect(canUseCrudForms(Role.staff), isTrue);
      expect(canSoftDelete(Role.staff), isTrue);
      expect(canRestore(Role.staff), isFalse);
      expect(canHardDelete(Role.staff), isFalse);
      expect(canAccessMembers(Role.staff), isTrue);
      expect(canAccessAdminStats(Role.staff), isFalse);
    });

    test('admin has destructive and admin screens', () {
      expect(canHardDelete(Role.admin), isTrue);
      expect(canRestore(Role.admin), isTrue);
      expect(canAccessAdminUsers(Role.admin), isTrue);
      expect(canAccessAdminStats(Role.admin), isTrue);
    });

    test('route guards align with roles', () {
      expect(routeRequiresStaff('/games/new'), isTrue);
      expect(routeRequiresStaff('/games/1'), isFalse);
      expect(routeRequiresAdmin('/admin/users'), isTrue);
      expect(routeRequiresStaff('/members'), isTrue);
      expect(isPublicAuthRoute('/login'), isTrue);
    });
  });
}
