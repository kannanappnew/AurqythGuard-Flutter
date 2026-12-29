import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'api_client.dart';

/// Client-side navigation guard for manager-only screens.
///
/// This is a presentation gate only. Every manager API continues to enforce
/// the corresponding server-side permission policy.
const Map<String, Set<String>> managerRoutePermissions = {
  '/manager-dashboard': {
    'employee.read', 'employee.manage', 'request.manage', 'schedule.manage',
    'schedule.review', 'leave.review', 'attendance.review', 'expense.manage',
    'task.manage', 'visit.manage', 'branch.manage', 'notifications.manage',
  },
  '/manager-approvals': {'request.manage'},
  '/manager-workforce': {'attendance.review', 'leave.review'},
  '/manager-assignments': {'request.manage'},
  '/manager-schedules': {'schedule.manage'},
  '/manager-schedule-exceptions': {'schedule.manage'},
};

/// Additional permissions required together with a route's primary capability.
/// These protect selectors and supporting reads that execute when the screen loads.
const Map<String, Set<String>> managerRouteRequiredPermissions = {
  '/manager-assignments': {'employee.read'},
  '/manager-schedules': {'employee.read', 'branch.directory.read'},
  '/manager-schedule-exceptions': {'employee.read'},
};

Set<String> parsePermissionCodes(Map<String, dynamic>? profile) {
  final raw = profile?['permissions'];
  if (raw is! List) return const <String>{};
  return raw.whereType<String>().map((value) => value.trim()).where((value) => value.isNotEmpty).toSet();
}

bool hasManagerRouteAccess(String path, Set<String> permissionCodes) {
  final requiredAny = managerRoutePermissions[path];
  if (requiredAny == null) return true;
  if (!requiredAny.any(permissionCodes.contains)) return false;
  final requiredAll = managerRouteRequiredPermissions[path] ?? const <String>{};
  return requiredAll.every(permissionCodes.contains);
}

final managerPermissionCodesProvider = FutureProvider<Set<String>>((ref) async {
  final profile = await ref.watch(sessionStoreProvider).readProfile();
  return parsePermissionCodes(profile);
});
