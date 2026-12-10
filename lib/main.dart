import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'repositories/board_game_repository.dart';
import 'repositories/club_member_repository.dart';
import 'repositories/designer_repository.dart';
import 'repositories/genre_repository.dart';
import 'repositories/persistent_board_game_repository.dart';
import 'repositories/persistent_club_member_repository.dart';
import 'repositories/persistent_designer_repository.dart';
import 'repositories/persistent_genre_repository.dart';
import 'repositories/persistent_publisher_repository.dart';
import 'repositories/publisher_repository.dart';
import 'router.dart';
import 'state/board_game_list_notifier.dart';
import 'state/club_member_list_notifier.dart';
import 'state/designer_list_notifier.dart';
import 'state/genre_list_notifier.dart';
import 'state/publisher_list_notifier.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    MultiProvider(
      providers: [
        Provider<BoardGameRepository>(
          create: (_) => PersistentBoardGameRepository(prefs),
        ),
        Provider<PublisherRepository>(
          create: (_) => PersistentPublisherRepository(prefs),
        ),
        Provider<DesignerRepository>(
          create: (_) => PersistentDesignerRepository(prefs),
        ),
        Provider<GenreRepository>(
          create: (_) => PersistentGenreRepository(prefs),
        ),
        Provider<ClubMemberRepository>(
          create: (_) => PersistentClubMemberRepository(prefs),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              BoardGameListNotifier(context.read<BoardGameRepository>()),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              PublisherListNotifier(context.read<PublisherRepository>()),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              DesignerListNotifier(context.read<DesignerRepository>()),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              GenreListNotifier(context.read<GenreRepository>()),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              ClubMemberListNotifier(context.read<ClubMemberRepository>()),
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