import 'package:dio/dio.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth/auth_api.dart';
import 'auth/demo_auth_api.dart';
import 'auth/permissions.dart';
import 'core/api_client.dart';
import 'core/config.dart';
import 'repositories/api_board_game_repository.dart';
import 'repositories/api_club_member_repository.dart';
import 'repositories/api_designer_repository.dart';
import 'repositories/api_genre_repository.dart';
import 'repositories/api_publisher_repository.dart';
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
import 'state/auth_notifier.dart';
import 'state/board_game_list_notifier.dart';
import 'state/club_member_list_notifier.dart';
import 'state/designer_list_notifier.dart';
import 'state/genre_list_notifier.dart';
import 'state/network_status.dart';
import 'state/publisher_list_notifier.dart';
import 'widgets/inactivity_watcher.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();

  final prefs = await SharedPreferences.getInstance();
  final network = NetworkStatus();
  late AuthNotifier auth;
  late AuthApi authApi;

  if (demoMode) {
    final demoAuth = DemoAuthApi();
    authApi = demoAuth;
    auth = AuthNotifier(prefs, authApi);
    demoAuth.bindAccessToken(prefs.getString(AuthNotifier.accessTokenKey));
    await auth.restore();

    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthNotifier>.value(value: auth),
          ChangeNotifierProvider<NetworkStatus>.value(value: network),
          Provider<AuthApi>.value(value: authApi),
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
        child: BoardGamesApp(auth: auth, network: network),
      ),
    );
    return;
  }

  final dio = buildDio(
    tokenProvider: () => auth.accessToken,
    onUnauthorizedRefresh: () => auth.refreshTokens(),
    onRefreshFailed: () {
      auth.logout();
    },
    onConnectionLost: network.markOffline,
    onConnectionRestored: network.markOnline,
  );
  authApi = AuthApi(dio);
  auth = AuthNotifier(prefs, authApi);
  await auth.restore();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthNotifier>.value(value: auth),
        ChangeNotifierProvider<NetworkStatus>.value(value: network),
        Provider<Dio>.value(value: dio),
        Provider<AuthApi>.value(value: authApi),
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
      child: BoardGamesApp(auth: auth, network: network),
    ),
  );
}

class BoardGamesApp extends StatefulWidget {
  final AuthNotifier auth;
  final NetworkStatus network;

  const BoardGamesApp({super.key, required this.auth, required this.network});

  @override
  State<BoardGamesApp> createState() => _BoardGamesAppState();
}

class _BoardGamesAppState extends State<BoardGamesApp> {
  late final GoRouter _router = buildRouter(widget.auth);
  bool _warnDialogOpen = false;

  @override
  void initState() {
    super.initState();
    if (!demoMode) {
      widget.network.onBecameOnline = _reloadLists;
    }
  }

  void _reloadLists() {
    if (!mounted) return;
    context.read<BoardGameListNotifier>().load();
    context.read<PublisherListNotifier>().load();
    context.read<DesignerListNotifier>().load();
    context.read<GenreListNotifier>().load();
    final role = widget.auth.user?.role;
    if (role != null && canAccessMembers(role)) {
      context.read<ClubMemberListNotifier>().load();
    }
  }

  Future<void> _onInactivityWarn() async {
    if (_warnDialogOpen || !mounted) return;
    _warnDialogOpen = true;
    await showInactivityWarningDialog(context);
    _warnDialogOpen = false;
  }

  Future<void> _onInactivityTimeout() async {
    await widget.auth.logout();
    if (mounted) {
      _router.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthNotifier>(
      builder: (context, auth, _) {
        Widget child = MaterialApp.router(
          title: 'Каталог настольных игр',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF2F6F4E),
              brightness: Brightness.light,
            ),
            useMaterial3: true,
          ),
          routerConfig: _router,
          builder: (context, routed) {
            if (demoMode) {
              return routed ?? const SizedBox.shrink();
            }
            return OfflineBanner(
              status: widget.network,
              child: routed ?? const SizedBox.shrink(),
            );
          },
        );

        if (auth.isAuthenticated) {
          child = InactivityWatcher(
            auth: auth,
            onWarn: _onInactivityWarn,
            onTimeout: _onInactivityTimeout,
            child: child,
          );
        }

        if (auth.restoring) {
          child = const MaterialApp(
            home: Scaffold(body: Center(child: CircularProgressIndicator())),
          );
        }

        return child;
      },
    );
  }
}
