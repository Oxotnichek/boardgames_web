import 'package:go_router/go_router.dart';

import 'models/board_game_query.dart';
import 'models/publisher_query.dart';
import 'screens/games/game_detail_screen.dart';
import 'screens/games/game_list_screen.dart';
import 'screens/home_screen.dart';
import 'screens/not_found_screen.dart';
import 'screens/publishers/publisher_detail_screen.dart';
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
          path: ':id',
          builder: (context, state) {
            final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
            return GameDetailScreen(gameId: id);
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
          path: ':id',
          builder: (context, state) {
            final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
            return PublisherDetailScreen(publisherId: id);
          },
        ),
      ],
    ),
  ],
  errorBuilder: (context, state) =>
      NotFoundScreen(location: state.uri.toString()),
);
