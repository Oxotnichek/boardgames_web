import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/seed_data.dart';
import '../../models/board_game.dart';
import '../../models/designer.dart';
import '../../models/publisher.dart';
import '../../repositories/board_game_repository.dart';
import '../../repositories/designer_repository.dart';
import '../../repositories/publisher_repository.dart';
import '../../auth/permissions.dart';
import '../../state/auth_notifier.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/list_states.dart';

class GameDetailScreen extends StatefulWidget {
  final int gameId;

  const GameDetailScreen({super.key, required this.gameId});

  @override
  State<GameDetailScreen> createState() => _GameDetailScreenState();
}

class _GameDetailScreenState extends State<GameDetailScreen> {
  late Future<
    ({BoardGame? game, Publisher? publisher, List<Designer> designers})
  >
  _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void didUpdateWidget(covariant GameDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.gameId != widget.gameId) {
      _future = _load();
    }
  }

  Future<({BoardGame? game, Publisher? publisher, List<Designer> designers})>
  _load() async {
    final games = context.read<BoardGameRepository>();
    final publishers = context.read<PublisherRepository>();
    final designersRepo = context.read<DesignerRepository>();
    final game = await games.findById(widget.gameId);
    if (game == null) {
      return (game: null, publisher: null, designers: const <Designer>[]);
    }
    final publisher = await publishers.findById(game.publisherId);
    final allDesigners = await designersRepo.findAll(includeDeleted: true);
    final designers = allDesigners
        .where((d) => game.designerIds.contains(d.id))
        .toList(growable: false);
    return (game: game, publisher: publisher, designers: designers);
  }

  @override
  Widget build(BuildContext context) {
    final canEdit = canUseCrudForms(context.watch<AuthNotifier>().user!.role);
    return AppShell(
      title: 'Карточка игры',
      body:
          FutureBuilder<
            ({BoardGame? game, Publisher? publisher, List<Designer> designers})
          >(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const LoadingStateView();
              }
              if (snapshot.hasError) {
                return ErrorStateView(
                  message: '${snapshot.error}',
                  onRetry: () => setState(() => _future = _load()),
                );
              }

              final game = snapshot.data?.game;
              if (game == null) {
                return EmptyStateView(
                  title: 'Игра не найдена',
                  message: 'Запись с id=${widget.gameId} отсутствует в памяти.',
                  onReset: () => context.go('/games'),
                );
              }

              final publisher = snapshot.data?.publisher;
              final genres = game.genreIds
                  .map((id) => genreById(id)?.name ?? '#$id')
                  .join(', ');
              final designerNames = snapshot.data!.designers
                  .map((d) => d.fullName)
                  .join(', ');

              return ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Text(
                    game.title,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  if (game.isDeleted)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'Запись логически удалена',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  _row('SKU', game.sku),
                  _row('Год', '${game.year}'),
                  _row('Игроки', game.playersLabel),
                  _row('Время партии', '${game.playTimeMinutes} мин'),
                  _row('Возраст', 'от ${game.ageFrom}+'),
                  _row('Сложность', game.complexity.toStringAsFixed(1)),
                  _row('Жанры', genres),
                  _row(
                    'Дизайнеры',
                    designerNames.isEmpty ? '—' : designerNames,
                  ),
                  _row(
                    'Издательство',
                    publisher?.name ?? '#${game.publisherId}',
                  ),
                  _row('Склад', '${game.stockAvailable} из ${game.stockTotal}'),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 12,
                    children: [
                      OutlinedButton(
                        onPressed: () => context.go('/games'),
                        child: const Text('К списку'),
                      ),
                      if (canEdit)
                        FilledButton.tonal(
                          onPressed: () => context.go('/games/${game.id}/edit'),
                          child: const Text('Редактировать'),
                        ),
                      if (publisher != null)
                        FilledButton.tonal(
                          onPressed: () =>
                              context.go('/publishers/${publisher.id}'),
                          child: const Text('К издательству'),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
