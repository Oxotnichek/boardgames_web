import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/api_exceptions.dart';
import '../../models/publisher.dart';
import '../../models/publisher_query.dart';
import '../../repositories/board_game_repository.dart';
import '../../state/load_status.dart';
import '../../state/publisher_list_notifier.dart';
import '../../auth/permissions.dart';
import '../../state/auth_notifier.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/forbidden_snackbar.dart';
import '../../widgets/debounced_search_field.dart';
import '../../widgets/entity_card_list.dart';
import '../../widgets/entity_table.dart';
import '../../widgets/list_states.dart';
import '../../widgets/pagination_bar.dart';

class PublisherListScreen extends StatefulWidget {
  final PublisherQuery initialQuery;

  const PublisherListScreen({super.key, required this.initialQuery});

  @override
  State<PublisherListScreen> createState() => _PublisherListScreenState();
}

class _PublisherListScreenState extends State<PublisherListScreen> {
  bool _filtersExpanded = false;
  final _foundedFromController = TextEditingController();
  final _foundedToController = TextEditingController();

  static const _countries = [
    'Россия',
    'США',
    'Франция',
    'Германия',
    'Чехия',
    'Польша',
    'Сингапур',
  ];

  @override
  void initState() {
    super.initState();
    _foundedFromController.text =
        widget.initialQuery.foundedFrom?.toString() ?? '';
    _foundedToController.text =
        widget.initialQuery.foundedTo?.toString() ?? '';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PublisherListNotifier>().applyQuery(widget.initialQuery);
    });
  }

  @override
  void didUpdateWidget(covariant PublisherListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialQuery.toQueryParameters().toString() !=
        widget.initialQuery.toQueryParameters().toString()) {
      _foundedFromController.text =
          widget.initialQuery.foundedFrom?.toString() ?? '';
      _foundedToController.text =
          widget.initialQuery.foundedTo?.toString() ?? '';
      context.read<PublisherListNotifier>().applyQuery(widget.initialQuery);
    }
  }

  @override
  void dispose() {
    _foundedFromController.dispose();
    _foundedToController.dispose();
    super.dispose();
  }

  void _syncUrl(PublisherQuery query) {
    final params = query.toQueryParameters();
    final uri = Uri(
      path: '/publishers',
      queryParameters: params.isEmpty ? null : params,
    );
    context.go(uri.toString());
  }

  Future<bool> _canDeletePublisher(int publisherId) async {
    final gamesRepo = context.read<BoardGameRepository>();
    final count = await gamesRepo.countByPublisher(publisherId);
    if (count == 0) return true;
    if (!mounted) return false;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удаление невозможно'),
        content: Text(
          'У издательства есть связанные игры ($count). '
          'Сначала удалите или переназначьте игры.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Понятно'),
          ),
        ],
      ),
    );
    return false;
  }

  Future<void> _confirmSoftDelete(Publisher publisher) async {
    if (!await _canDeletePublisher(publisher.id)) return;
    if (!mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Логическое удаление'),
        content: Text('Скрыть «${publisher.name}»?'),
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
        () => context.read<PublisherListNotifier>().softDelete(publisher.id),
      );
    }
  }

  Future<void> _confirmHardDelete(Publisher publisher) async {
    if (!mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Физическое удаление'),
        content: Text('Удалить «${publisher.name}» навсегда?'),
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
      try {
        await context.read<PublisherListNotifier>().hardDelete(publisher.id);
      } on ConflictException catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      } on ApiException catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    }
  }

  Future<void> _confirmDeleteSelected() async {
    final notifier = context.read<PublisherListNotifier>();
    final count = notifier.selected.length;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить выбранные'),
        content: Text('Логически удалить выбранные записи ($count)?'),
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

  List<Widget> _rowActions(Publisher publisher) {
    final notifier = context.read<PublisherListNotifier>();
    final role = context.read<AuthNotifier>().user!.role;
    final staff = canUseCrudForms(role);
    final admin = canHardDelete(role);
    if (publisher.isDeleted) {
      return [
        if (canRestore(role))
          IconButton(
            tooltip: 'Восстановить',
            onPressed: () => runWithApiFeedback(
              context,
              () => notifier.restore(publisher.id),
            ),
            icon: const Icon(Icons.restore),
          ),
        if (admin)
          IconButton(
            tooltip: 'Удалить навсегда',
            onPressed: () => _confirmHardDelete(publisher),
            icon: const Icon(Icons.delete_forever),
          ),
      ];
    }
    return [
      IconButton(
        tooltip: 'Карточка',
        onPressed: () => context.go('/publishers/${publisher.id}'),
        icon: const Icon(Icons.visibility_outlined),
      ),
      if (staff)
        IconButton(
          tooltip: 'Редактировать',
          onPressed: () => context.go('/publishers/${publisher.id}/edit'),
          icon: const Icon(Icons.edit_outlined),
        ),
      if (canSoftDelete(role))
        IconButton(
          tooltip: 'Логическое удаление',
          onPressed: () => _confirmSoftDelete(publisher),
          icon: const Icon(Icons.delete_outline),
        ),
      if (admin)
        IconButton(
          tooltip: 'Физическое удаление',
          onPressed: () => _confirmHardDelete(publisher),
          icon: const Icon(Icons.delete_forever),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<PublisherListNotifier>();
    final role = context.watch<AuthNotifier>().user!.role;
    final query = notifier.query;
    final narrow = MediaQuery.sizeOf(context).width < 600;

    return AppShell(
      title: 'Издательства',
      floatingActionButton: canUseCrudForms(role)
          ? FloatingActionButton.extended(
              onPressed: () => context.go('/publishers/new'),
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
            hintText: 'Поиск по названию или стране',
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
                      child: DropdownButtonFormField<String?>(
                        // ignore: deprecated_member_use
                        value: query.country,
                        decoration: const InputDecoration(
                          labelText: 'Страна',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('Все страны'),
                          ),
                          ..._countries.map(
                            (c) => DropdownMenuItem<String?>(
                              value: c,
                              child: Text(c),
                            ),
                          ),
                        ],
                        onChanged: (value) =>
                            _syncUrl(query.copyWith(country: value)),
                      ),
                    ),
                    SizedBox(
                      width: 140,
                      child: TextField(
                        controller: _foundedFromController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Основано от',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 140,
                      child: TextField(
                        controller: _foundedToController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Основано до',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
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
                        _foundedFromController.clear();
                        _foundedToController.clear();
                        _syncUrl(const PublisherQuery());
                      },
                      child: const Text('Сбросить'),
                    ),
                    FilledButton.tonal(
                      onPressed: () {
                        _syncUrl(
                          query.copyWith(
                            foundedFrom: int.tryParse(
                              _foundedFromController.text.trim(),
                            ),
                            foundedTo: int.tryParse(
                              _foundedToController.text.trim(),
                            ),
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
                _foundedFromController.clear();
                _foundedToController.clear();
                _syncUrl(const PublisherQuery());
              },
            )
          else ...[
            if (narrow)
              EntityCardList<Publisher>(
                items: notifier.result.items,
                idOf: (p) => p.id,
                selected: notifier.selected,
                onToggleSelect: notifier.toggleSelection,
                titleOf: (p) =>
                    p.isDeleted ? '${p.name} (удалено)' : p.name,
                subtitleOf: (p) =>
                    '${p.country}, ${p.city} · с ${p.foundedYear}',
                trailing: _rowActions,
                onOpen: (p) => () => context.go('/publishers/${p.id}'),
              )
            else
              EntityTable<Publisher>(
                items: notifier.result.items,
                idOf: (p) => p.id,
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
                    sortField: 'name',
                    build: (p) => Text(
                      p.isDeleted ? '${p.name} (удалено)' : p.name,
                    ),
                  ),
                  TableColumnSpec(
                    label: 'Страна',
                    sortField: 'country',
                    build: (p) => Text(p.country),
                  ),
                  TableColumnSpec(
                    label: 'Город',
                    sortField: 'city',
                    build: (p) => Text(p.city),
                  ),
                  TableColumnSpec(
                    label: 'Основано',
                    sortField: 'foundedYear',
                    numeric: true,
                    build: (p) => Text('${p.foundedYear}'),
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
