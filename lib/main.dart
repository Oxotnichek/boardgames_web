import 'package:dio/dio.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/api_client.dart';
import 'repositories/api_board_game_repository.dart';
import 'repositories/api_club_member_repository.dart';
import 'repositories/api_designer_repository.dart';
import 'repositories/api_genre_repository.dart';
import 'repositories/api_publisher_repository.dart';
import 'repositories/board_game_repository.dart';
import 'repositories/club_member_repository.dart';
import 'repositories/designer_repository.dart';
import 'repositories/genre_repository.dart';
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

  runApp(
    MultiProvider(
      providers: [
        Provider<Dio>(create: (_) => buildDio()),
        ProxyProvider<Dio, BoardGameRepository>(
          update: (context, dio, previous) => ApiBoardGameRepository(dio),
        ),
        ProxyProvider<Dio, PublisherRepository>(
          update: (context, dio, previous) => ApiPublisherRepository(dio),
        ),
        ProxyProvider<Dio, DesignerRepository>(
          update: (context, dio, previous) => ApiDesignerRepository(dio),
        ),
        ProxyProvider<Dio, GenreRepository>(
          update: (context, dio, previous) => ApiGenreRepository(dio),
        ),
        ProxyProvider<Dio, ClubMemberRepository>(
          update: (context, dio, previous) => ApiClubMemberRepository(dio),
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