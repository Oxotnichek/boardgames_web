import 'package:go_router/go_router.dart';

import 'models/board_game_query.dart';
import 'models/club_member_query.dart';
import 'models/designer_query.dart';
import 'models/genre_query.dart';
import 'models/publisher_query.dart';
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
import 'screens/not_found_screen.dart';
import 'screens/publishers/publisher_detail_screen.dart';
import 'screens/publishers/publisher_form_screen.dart';
import 'screens/publishers/publisher_list_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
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