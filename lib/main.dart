import 'package:material_ui/material_ui.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:provider/provider.dart';

import 'repositories/board_game_repository.dart';
import 'repositories/in_memory_board_game_repository.dart';
import 'repositories/in_memory_publisher_repository.dart';
import 'repositories/publisher_repository.dart';
import 'router.dart';
import 'state/board_game_list_notifier.dart';
import 'state/publisher_list_notifier.dart';

void main() {
  usePathUrlStrategy();
  runApp(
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
}

class BoardGamesApp extends StatelessWidget {
  const BoardGamesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Каталог настольных игр',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2F6F4E),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      routerConfig: appRouter,
    );
  }
}
