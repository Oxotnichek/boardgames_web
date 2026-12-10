import '../models/role.dart';

bool canViewCatalog(Role role) => role.has(Role.member);

bool canUseCrudForms(Role role) => role.has(Role.staff);

bool canSoftDelete(Role role) => role.has(Role.staff);

bool canBulkSoftDelete(Role role) => role.has(Role.staff);

bool canHardDelete(Role role) => role.has(Role.admin);

bool canRestore(Role role) => role.has(Role.admin);

bool canCheckoutGame(Role role) => role.has(Role.staff);

bool canAccessMembers(Role role) => role.has(Role.staff);

bool canAccessAdminUsers(Role role) => role.has(Role.admin);

bool canAccessAdminStats(Role role) => role.has(Role.admin);

bool canAccessMyProfile(Role role) => role.has(Role.member);

/// Staff+ catalog mutation routes (new/edit).
bool routeRequiresStaff(String location) {
  final path = Uri.parse(location).path;
  if (path.startsWith('/members')) {
    if (path == '/members') return true;
    if (path.endsWith('/new')) return true;
    if (path.contains('/edit')) return true;
    return true;
  }
  for (final segment in ['games', 'designers', 'genres', 'publishers']) {
    if (path.startsWith('/$segment')) {
      if (path.endsWith('/new')) return true;
      if (path.contains('/edit')) return true;
    }
  }
  return false;
}

bool routeRequiresAdmin(String location) {
  final path = Uri.parse(location).path;
  return path.startsWith('/admin/users') || path.startsWith('/admin/stats');
}

bool routeRequiresAuth(String location) {
  final path = Uri.parse(location).path;
  return path == '/my' ||
      path.startsWith('/games') ||
      path.startsWith('/designers') ||
      path.startsWith('/genres') ||
      path.startsWith('/publishers') ||
      path.startsWith('/members') ||
      path.startsWith('/admin') ||
      path == '/' ||
      path == '/forbidden';
}

bool isPublicAuthRoute(String location) {
  final path = Uri.parse(location).path;
  return path == '/login' || path == '/register';
}
