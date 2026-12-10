import 'package:go_router/go_router.dart';

import 'auth/permissions.dart';
import 'models/board_game_query.dart';
import 'models/club_member_query.dart';
import 'models/designer_query.dart';
import 'models/genre_query.dart';
import 'models/publisher_query.dart';
import 'models/role.dart';
import 'screens/admin/stats_screen.dart';
import 'screens/admin/users_screen.dart';
import 'screens/auth/forbidden_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/designers/designer_detail_screen.dart';
import 'screens/designers/designer_form_screen.dart';
import 'screens/designers/designer_list_screen.dart';
import 'screens/games/game_detail_screen.dart';
import 'screens/games/game_form_screen.dart';
import 'screens/games/game_list_screen.dart';
import 'screens/genres/genre_detail_screen.dart';
import 'screens/genres/genre_form_screen.dart';
import 'screens/genres/genre_list_screen.dart';
import 'screens/home_screen.dart';
import 'screens/members/member_detail_screen.dart';
import 'screens/members/member_form_screen.dart';
import 'screens/members/member_list_screen.dart';
import 'screens/my/my_profile_screen.dart';
import 'screens/not_found_screen.dart';
import 'screens/publishers/publisher_detail_screen.dart';
import 'screens/publishers/publisher_form_screen.dart';
import 'screens/publishers/publisher_list_screen.dart';
import 'state/auth_notifier.dart';

GoRouter buildRouter(AuthNotifier auth) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: auth,
    redirect: (context, state) {
      if (auth.restoring) return null;

      final location = state.uri.path;

      if (isPublicAuthRoute(location)) {
        if (auth.isAuthenticated) {
          return '/';
        }
        return null;
      }

      if (!auth.isAuthenticated) {
        final from = Uri.encodeComponent(state.uri.path);
        return '/login?from=$from';
      }

      if (routeRequiresAdmin(location) && !auth.has(Role.admin)) {
        return '/forbidden';
      }

      if (routeRequiresStaff(location) && !auth.has(Role.staff)) {
        return '/forbidden';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forbidden',
        builder: (context, state) => const ForbiddenScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/my',
        builder: (context, state) => const MyProfileScreen(),
      ),
      GoRoute(
        path: '/admin/users',
        builder: (context, state) => const AdminUsersScreen(),
      ),
      GoRoute(
        path: '/admin/stats',
        builder: (context, state) => const AdminStatsScreen(),
      ),
      GoRoute(
        path: '/games',
        builder: (context, state) {
          final query = BoardGameQuery.fromQueryParameters(
            state.uri.queryParameters,
          );
          return GameListScreen(initialQuery: query);
        },
        routes: [
          GoRoute(
            path: 'new',
            builder: (context, state) => const GameFormScreen(),
          ),
          GoRoute(
            path: ':id/edit',
            builder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
              return GameFormScreen(gameId: id);
            },
          ),
          GoRoute(
            path: ':id',
            builder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
              return GameDetailScreen(gameId: id);
            },
          ),
        ],
      ),
      GoRoute(
        path: '/designers',
        builder: (context, state) {
          final query = DesignerQuery.fromQueryParameters(
            state.uri.queryParameters,
          );
          return DesignerListScreen(initialQuery: query);
        },
        routes: [
          GoRoute(
            path: 'new',
            builder: (context, state) => const DesignerFormScreen(),
          ),
          GoRoute(
            path: ':id/edit',
            builder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
              return DesignerFormScreen(designerId: id);
            },
          ),
          GoRoute(
            path: ':id',
            builder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
              return DesignerDetailScreen(designerId: id);
            },
          ),
        ],
      ),
      GoRoute(
        path: '/genres',
        builder: (context, state) {
          final query = GenreQuery.fromQueryParameters(
            state.uri.queryParameters,
          );
          return GenreListScreen(initialQuery: query);
        },
        routes: [
          GoRoute(
            path: 'new',
            builder: (context, state) => const GenreFormScreen(),
          ),
          GoRoute(
            path: ':id/edit',
            builder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
              return GenreFormScreen(genreId: id);
            },
          ),
          GoRoute(
            path: ':id',
            builder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
              return GenreDetailScreen(genreId: id);
            },
          ),
        ],
      ),
      GoRoute(
        path: '/publishers',
        builder: (context, state) {
          final query = PublisherQuery.fromQueryParameters(
            state.uri.queryParameters,
          );
          return PublisherListScreen(initialQuery: query);
        },
        routes: [
          GoRoute(
            path: 'new',
            builder: (context, state) => const PublisherFormScreen(),
          ),
          GoRoute(
            path: ':id/edit',
            builder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
              return PublisherFormScreen(publisherId: id);
            },
          ),
          GoRoute(
            path: ':id',
            builder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
              return PublisherDetailScreen(publisherId: id);
            },
          ),
        ],
      ),
      GoRoute(
        path: '/members',
        builder: (context, state) {
          final query = ClubMemberQuery.fromQueryParameters(
            state.uri.queryParameters,
          );
          return MemberListScreen(initialQuery: query);
        },
        routes: [
          GoRoute(
            path: 'new',
            builder: (context, state) => const MemberFormScreen(),
          ),
          GoRoute(
            path: ':id/edit',
            builder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
              return MemberFormScreen(memberId: id);
            },
          ),
          GoRoute(
            path: ':id',
            builder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
              return MemberDetailScreen(memberId: id);
            },
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) =>
        NotFoundScreen(location: state.uri.toString()),
  );
}