import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boardgames_web/auth/auth_api.dart';
import 'package:boardgames_web/main.dart';
import 'package:boardgames_web/repositories/board_game_repository.dart';
import 'package:boardgames_web/repositories/club_member_repository.dart';
import 'package:boardgames_web/repositories/designer_repository.dart';
import 'package:boardgames_web/repositories/genre_repository.dart';
import 'package:boardgames_web/repositories/persistent_board_game_repository.dart';
import 'package:boardgames_web/repositories/persistent_club_member_repository.dart';
import 'package:boardgames_web/repositories/persistent_designer_repository.dart';
import 'package:boardgames_web/repositories/persistent_genre_repository.dart';
import 'package:boardgames_web/repositories/persistent_publisher_repository.dart';
import 'package:boardgames_web/repositories/publisher_repository.dart';
import 'package:boardgames_web/state/auth_notifier.dart';
import 'package:boardgames_web/state/board_game_list_notifier.dart';
import 'package:boardgames_web/state/club_member_list_notifier.dart';
import 'package:boardgames_web/state/designer_list_notifier.dart';
import 'package:boardgames_web/state/genre_list_notifier.dart';
import 'package:boardgames_web/state/network_status.dart';
import 'package:boardgames_web/state/publisher_list_notifier.dart';

void main() {
  testWidgets('shows login when not authenticated', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test'));
    final auth = AuthNotifier(prefs, AuthApi(dio));
    await auth.restore();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthNotifier>.value(value: auth),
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
        child: BoardGamesApp(auth: auth, network: NetworkStatus()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Вход'), findsOneWidget);
    expect(find.textContaining('Каталог настольных игр'), findsOneWidget);
  });
}
