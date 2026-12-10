import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/seed_data.dart';
import '../../models/board_game.dart';
import '../../models/board_game_query.dart';
import '../../repositories/publisher_repository.dart';
import '../../state/board_game_list_notifier.dart';
import '../../state/load_status.dart';
import '../../auth/permissions.dart';
import '../../state/auth_notifier.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/forbidden_snackbar.dart';
import '../../widgets/debounced_search_field.dart';
import '../../widgets/entity_card_list.dart';
import '../../widgets/entity_table.dart';
import '../../widgets/list_states.dart';
import '../../widgets/pagination_bar.dart';

class GameListScreen extends StatefulWidget {
  final BoardGameQuery initialQuery;

  const GameListScreen({super.key, required this.initialQuery});

  @override
  State<GameListScreen> createState() => _GameListScreenState();
}

class _GameListScreenState extends State<GameListScreen> {
  bool _filtersExpanded = false;
  final _yearFromController = TextEditingController();
  final _yearToController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _yearFromController.text = widget.initialQuery.yearFrom?.toString() ?? '';
    _yearToController.text = widget.initialQuery.yearTo?.toString() ?? '';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = context.read<BoardGameListNotifier>();
      notifier.applyQuery(widget.initialQuery);
    });
  }

  @override
  void didUpdateWidget(covariant GameListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialQuery.toQueryParameters().toString() !=
        widget.initialQuery.toQueryParameters().toString()) {
      _yearFromController.text =
          widget.initialQuery.yearFrom?.toString() ?? '';
      _yearToController.text = widget.initialQuery.yearTo?.toString() ?? '';
      context.read<BoardGameListNotifier>().applyQuery(widget.initialQuery);
    }
  }

  @override
  void dispose() {
    _yearFromController.dispose();
    _yearToController.dispose();
    super.dispose();
  }

  void _syncUrl(BoardGameQuery query) {
    final params = query.toQueryParameters();
    final uri = Uri(path: '/games', queryParameters: params.isEmpty ? null : params);
    context.go(uri.toString());
  }

  Future<void> _confirmSoftDelete(BoardGame game) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Логическое удаление'),
        content: Text('Скрыть «${game.title}» из каталога?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await runWithApiFeedback(
        context,
        () => context.read<BoardGameListNotifier>().softDelete(game.id),
      );
    }
  }

  Future<void> _confirmHardDelete(BoardGame game) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Физическое удаление'),
        content: Text(
          'Удалить «${game.title}» навсегда? Восстановить будет нельзя.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Удалить навсегда'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await runWithApiFeedback(
        context,
        () => context.read<BoardGameListNotifier>().hardDelete(game.id),
      );
    }
  }

  Future<void> _confirmDeleteSelected() async {
    final notifier = context.read<BoardGameListNotifier>();
    final count = notifier.selected.length;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить выбранные'),
        content: Text(
          'Логически удалить выбранные записи ($count)?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await runWithApiFeedback(context, () => notifier.deleteSelected());
    }
  }

  List<Widget> _rowActions(BoardGame game) {
    final notifier = context.read<BoardGameListNotifier>();
    final role = context.read<AuthNotifier>().user!.role;
  final staff = canUseCrudForms(role);
    final admin = canHardDelete(role);
    if (game.isDeleted) {
      return [
        if (canRestore(role))
          IconButton(
            tooltip: 'Восстановить',
            onPressed: () => runWithApiFeedback(
              context,
              () => notifier.restore(game.id),
            ),
            icon: const Icon(Icons.restore),
          ),
        if (admin)
          IconButton(
            tooltip: 'Удалить навсегда',
            onPressed: () => _confirmHardDelete(game),
            icon: const Icon(Icons.delete_forever),
          ),
      ];
    }
    return [
      IconButton(
        tooltip: 'Карточка',
        onPressed: () => context.go('/games/${game.id}'),
        icon: const Icon(Icons.visibility_outlined),
      ),
      if (staff)
        IconButton(
          tooltip: 'Редактировать',
          onPressed: () => context.go('/games/${game.id}/edit'),
          icon: const Icon(Icons.edit_outlined),
        ),
      if (canSoftDelete(role))
        IconButton(
          tooltip: 'Логическое удаление',
          onPressed: () => _confirmSoftDelete(game),
          icon: const Icon(Icons.delete_outline),
        ),
      if (admin)
        IconButton(
          tooltip: 'Физическое удаление',
          onPressed: () => _confirmHardDelete(game),
          icon: const Icon(Icons.delete_forever),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<BoardGameListNotifier>();
    final role = context.watch<AuthNotifier>().user!.role;
    final query = notifier.query;
    final narrow = MediaQuery.sizeOf(context).width < 600;

    return AppShell(
      title: 'Каталог игр',
      floatingActionButton: canUseCrudForms(role)
          ? FloatingActionButton.extended(
              onPressed: () => context.go('/games/new'),
              icon: const Icon(Icons.add),
              label: const Text('Добавить'),
            )
          : null,
      actions: [
        if (notifier.hasSelection && canBulkSoftDelete(role))
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Center(
              child: Text('Выбрано: ${notifier.selected.length}'),
            ),
          ),
        if (notifier.hasSelection)
          IconButton(
            tooltip: 'Удалить выбранные',
            onPressed: _confirmDeleteSelected,
            icon: const Icon(Icons.delete_sweep),
          ),
        IconButton(
          tooltip: 'Симулировать ошибку',
          onPressed: notifier.simulateError,
          icon: const Icon(Icons.bug_report_outlined),
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DebouncedSearchField(
            initialValue: query.search,
            hintText: 'Поиск по названию или артикулу (SKU)',
            onChanged: (value) => _syncUrl(query.copyWith(search: value)),
          ),
          const SizedBox(height: 12),
          ExpansionTile(
            initiallyExpanded: _filtersExpanded,
            onExpansionChanged: (v) => setState(() => _filtersExpanded = v),
            title: const Text('Фильтры'),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 220,
                      child: DropdownButtonFormField<int?>(
                        // ignore: deprecated_member_use
                        value: query.genreId,
                        decoration: const InputDecoration(
                          labelText: 'Жанр',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: [
                          const DropdownMenuItem<int?>(
                            value: null,
                            child: Text('Все жанры'),
                          ),
                          ...seedGenres.map(
                            (g) => DropdownMenuItem<int?>(
                              value: g.id,
                              child: Text(g.name),
                            ),
                          ),
                        ],
                        onChanged: (value) =>
                            _syncUrl(query.copyWith(genreId: value)),
                      ),
                    ),
                    SizedBox(
                      width: 260,
                      child: FutureBuilder(
                        future: context
                            .read<PublisherRepository>()
                            .findAll(includeDeleted: true),
                        builder: (context, snapshot) {
                          final publishers = snapshot.data ?? seedPublishers;
                          return DropdownButtonFormField<int?>(
                            // ignore: deprecated_member_use
                            value: query.publisherId,
                            decoration: const InputDecoration(
                              labelText: 'Издательство',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                            items: [
                              const DropdownMenuItem<int?>(
                                value: null,
                                child: Text('Все издательства'),
                              ),
                              ...publishers.map(
                                (p) => DropdownMenuItem<int?>(
                                  value: p.id,
                                  child: Text(p.name),
                                ),
                              ),
                            ],
                            onChanged: (value) =>
                                _syncUrl(query.copyWith(publisherId: value)),
                          );
                        },
                      ),
                    ),
                    SizedBox(
                      width: 120,
                      child: TextField(
                        controller: _yearFromController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Год от',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        onSubmitted: (value) {
                          final parsed = int.tryParse(value.trim());
                          _syncUrl(query.copyWith(yearFrom: parsed));
                        },
                      ),
                    ),
                    SizedBox(
                      width: 120,
                      child: TextField(
                        controller: _yearToController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Год до',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        onSubmitted: (value) {
                          final parsed = int.tryParse(value.trim());
                          _syncUrl(query.copyWith(yearTo: parsed));
                        },
                      ),
                    ),
                    FilterChip(
                      label: const Text('Показывать удалённые'),
                      selected: query.includeDeleted,
                      onSelected: (value) =>
                          _syncUrl(query.copyWith(includeDeleted: value)),
                    ),
                    TextButton(
                      onPressed: () {
                        _yearFromController.clear();
                        _yearToController.clear();
                        _syncUrl(const BoardGameQuery());
                      },
                      child: const Text('Сбросить'),
                    ),
                    FilledButton.tonal(
                      onPressed: () {
                        _syncUrl(
                          query.copyWith(
                            yearFrom: int.tryParse(
                              _yearFromController.text.trim(),
                            ),
                            yearTo: int.tryParse(_yearToController.text.trim()),
                          ),
                        );
                      },
                      child: const Text('Применить годы'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (notifier.status == LoadStatus.loading)
            const LoadingStateView()
          else if (notifier.status == LoadStatus.error)
            ErrorStateView(
              message: notifier.error ?? 'Неизвестная ошибка',
              onRetry: notifier.load,
            )
          else if (notifier.status == LoadStatus.success &&
              notifier.result.items.isEmpty)
            EmptyStateView(
              onReset: () {
                _yearFromController.clear();
                _yearToController.clear();
                _syncUrl(const BoardGameQuery());
              },
            )
          else ...[
            if (narrow)
              EntityCardList<BoardGame>(
                items: notifier.result.items,
                idOf: (g) => g.id,
                selected: notifier.selected,
                onToggleSelect: notifier.toggleSelection,
                titleOf: (g) => g.isDeleted ? '${g.title} (удалена)' : g.title,
                subtitleOf: (g) =>
                    '${g.year} · ${g.playersLabel} игр. · ${g.playTimeMinutes} мин · SKU ${g.sku}',
                trailing: _rowActions,
                onOpen: (g) => () => context.go('/games/${g.id}'),
              )
            else
              EntityTable<BoardGame>(
                items: notifier.result.items,
                idOf: (g) => g.id,
                selected: notifier.selected,
                onToggleSelect: notifier.toggleSelection,
                sortField: query.sortField,
                sortAscending: query.sortAscending,
                onSort: (field) => _syncUrl(
                  query.copyWith(
                    sortField: field,
                    sortAscending: field == query.sortField
                        ? !query.sortAscending
                        : true,
                    page: 1,
                  ),
                ),
                columns: [
                  TableColumnSpec(
                    label: 'Название',
                    sortField: 'title',
                    build: (g) => Text(
                      g.isDeleted ? '${g.title} (удалена)' : g.title,
                    ),
                  ),
                  TableColumnSpec(
                    label: 'Год',
                    sortField: 'year',
                    numeric: true,
                    build: (g) => Text('${g.year}'),
                  ),
                  TableColumnSpec(
                    label: 'Время',
                    sortField: 'playTimeMinutes',
                    numeric: true,
                    build: (g) => Text('${g.playTimeMinutes}'),
                  ),
                  TableColumnSpec(
                    label: 'Сложность',
                    sortField: 'complexity',
                    numeric: true,
                    build: (g) => Text(g.complexity.toStringAsFixed(1)),
                  ),
                  TableColumnSpec(
                    label: 'Игроки',
                    build: (g) => Text(g.playersLabel),
                  ),
                  TableColumnSpec(
                    label: 'Остаток',
                    sortField: 'stockAvailable',
                    numeric: true,
                    build: (g) => Text('${g.stockAvailable}/${g.stockTotal}'),
                  ),
                ],
                actions: _rowActions,
              ),
            const SizedBox(height: 16),
            PaginationBar(
              result: notifier.result,
              onPageChanged: (page) =>
                  _syncUrl(query.copyWith(page: page)),
              onSizeChanged: (size) =>
                  _syncUrl(query.copyWith(size: size, page: 1)),
            ),
          ],
        ],
      ),
    );
  }
}
