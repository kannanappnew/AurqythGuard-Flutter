import 'package:flutter_test/flutter_test.dart';
import 'package:aurqythguard/core/network/manager_route_access.dart';

void main() {
  group('manager route access', () {
    test('denies manager routes when the profile has no permissions', () {
      expect(hasManagerRouteAccess('/manager-dashboard', const {}), isFalse);
      expect(hasManagerRouteAccess('/manager-approvals', const {}), isFalse);
      expect(hasManagerRouteAccess('/manager-schedules', const {}), isFalse);
    });

    test('matches each manager route to its actual backend permission', () {
      expect(hasManagerRouteAccess('/manager-approvals', {'request.manage'}), isTrue);
      expect(hasManagerRouteAccess('/manager-approvals', {'leave.review'}), isFalse);
      expect(hasManagerRouteAccess('/manager-workforce', {'attendance.review'}), isTrue);
      expect(hasManagerRouteAccess('/manager-workforce', {'leave.review'}), isTrue);
      expect(hasManagerRouteAccess('/manager-assignments', {'request.manage'}), isFalse);
      expect(hasManagerRouteAccess('/manager-assignments', {'request.manage', 'employee.read'}), isTrue);
      expect(hasManagerRouteAccess('/manager-assignments', {'task.manage', 'employee.read'}), isFalse);
      expect(hasManagerRouteAccess('/manager-schedules', {'schedule.manage'}), isFalse);
      expect(hasManagerRouteAccess('/manager-schedules', {'schedule.manage', 'employee.read'}), isFalse);
      expect(hasManagerRouteAccess('/manager-schedules', {'schedule.manage', 'employee.read', 'branch.directory.read'}), isTrue);
      expect(hasManagerRouteAccess('/manager-schedules', {'schedule.review', 'employee.read', 'branch.directory.read'}), isFalse);
      expect(hasManagerRouteAccess('/manager-schedule-exceptions', {'schedule.manage'}), isFalse);
      expect(hasManagerRouteAccess('/manager-schedule-exceptions', {'schedule.manage', 'employee.read'}), isTrue);
      expect(hasManagerRouteAccess('/manager-schedule-exceptions', {'schedule.review', 'employee.read'}), isFalse);
    });

    test('does not treat unrelated permissions as manager access', () {
      expect(hasManagerRouteAccess('/manager-workforce', {'attendance.record'}), isFalse);
      expect(hasManagerRouteAccess('/manager-approvals', {'expense.manage'}), isFalse);
    });

    test('requires team-read permission for manager dashboard metrics', () {
      expect(hasManagerRouteAccess('/manager-dashboard', {'employee.read'}), isTrue);
      expect(hasManagerRouteAccess('/manager-dashboard', {'schedule.manage'}), isFalse);
      expect(hasManagerRouteAccess('/manager-dashboard', {'request.manage', 'leave.review'}), isFalse);
    });

    test('does not restrict non-manager routes', () {
      expect(hasManagerRouteAccess('/attendance', const {}), isTrue);
    });

    test('parses only non-empty string permission codes', () {
      expect(parsePermissionCodes({
        'permissions': ['schedule.manage', '', null, 7, ' leave.review '],
      }), {'schedule.manage', 'leave.review'});
    });

    test('fails closed for absent or malformed permission lists', () {
      expect(parsePermissionCodes(null), isEmpty);
      expect(parsePermissionCodes({'permissions': 'schedule.manage'}), isEmpty);
    });
  });
}
