import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:boardgames_web/main.dart';
import 'package:boardgames_web/repositories/board_game_repository.dart';
import 'package:boardgames_web/repositories/in_memory_board_game_repository.dart';
import 'package:boardgames_web/repositories/in_memory_publisher_repository.dart';
import 'package:boardgames_web/repositories/publisher_repository.dart';
import 'package:boardgames_web/state/board_game_list_notifier.dart';
import 'package:boardgames_web/state/publisher_list_notifier.dart';

void main() {
  testWidgets('home screen opens', (tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<BoardGameRepository>(
            create: (_) => InMemoryBoardGameRepository(),
          ),
          Provider<PublisherRepository>(
            create: (_) => InMemoryPublisherRepository(),
          ),
          ChangeNotifierProvider(
            create: (context) =>
                BoardGameListNotifier(context.read<BoardGameRepository>()),
          ),
          ChangeNotifierProvider(
            create: (context) =>
                PublisherListNotifier(context.read<PublisherRepository>()),
          ),
        ],
        child: const BoardGamesApp(),
      ),
    );

    expect(find.text('Практика 2'), findsOneWidget);
    expect(find.text('Каталог игр'), findsOneWidget);
  });
}
