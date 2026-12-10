import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/genre.dart';
import '../../models/genre_query.dart';
import '../../state/genre_list_notifier.dart';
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

class GenreListScreen extends StatefulWidget {
  final GenreQuery initialQuery;

  const GenreListScreen({super.key, required this.initialQuery});

  @override
  State<GenreListScreen> createState() => _GenreListScreenState();
}

class _GenreListScreenState extends State<GenreListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GenreListNotifier>().applyQuery(widget.initialQuery);
    });
  }

  @override
  void didUpdateWidget(covariant GenreListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialQuery.toQueryParameters().toString() !=
        widget.initialQuery.toQueryParameters().toString()) {
      context.read<GenreListNotifier>().applyQuery(widget.initialQuery);
    }
  }

  void _syncUrl(GenreQuery query) {
    final params = query.toQueryParameters();
    final uri = Uri(
      path: '/genres',
      queryParameters: params.isEmpty ? null : params,
    );
    context.go(uri.toString());
  }

  List<Widget> _rowActions(Genre genre) {
    final notifier = context.read<GenreListNotifier>();
    final role = context.read<AuthNotifier>().user!.role;
    final staff = canUseCrudForms(role);
    final admin = canHardDelete(role);
    if (genre.isDeleted) {
      return [
        if (canRestore(role))
          IconButton(
            tooltip: 'Восстановить',
            onPressed: () => runWithApiFeedback(
              context,
              () => notifier.restore(genre.id),
            ),
            icon: const Icon(Icons.restore),
          ),
        if (admin)
          IconButton(
            tooltip: 'Удалить навсегда',
            onPressed: () => runWithApiFeedback(
              context,
              () => notifier.hardDelete(genre.id),
            ),
            icon: const Icon(Icons.delete_forever),
          ),
      ];
    }
    return [
      IconButton(
        tooltip: 'Карточка',
        onPressed: () => context.go('/genres/${genre.id}'),
        icon: const Icon(Icons.visibility_outlined),
      ),
      if (staff)
        IconButton(
          tooltip: 'Редактировать',
          onPressed: () => context.go('/genres/${genre.id}/edit'),
          icon: const Icon(Icons.edit_outlined),
        ),
      if (canSoftDelete(role))
        IconButton(
          tooltip: 'Логическое удаление',
          onPressed: () => runWithApiFeedback(
            context,
            () => notifier.softDelete(genre.id),
          ),
          icon: const Icon(Icons.delete_outline),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<GenreListNotifier>();
    final role = context.watch<AuthNotifier>().user!.role;
    final query = notifier.query;
    final narrow = MediaQuery.sizeOf(context).width < 600;

    return AppShell(
      title: 'Жанры',
      floatingActionButton: canUseCrudForms(role)
          ? FloatingActionButton.extended(
              onPressed: () => context.go('/genres/new'),
              icon: const Icon(Icons.add),
              label: const Text('Добавить'),
            )
          : null,
      actions: [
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
            hintText: 'Поиск по названию или описанию',
            onChanged: (value) => _syncUrl(query.copyWith(search: value)),
          ),
          const SizedBox(height: 12),
          FilterChip(
            label: const Text('Показывать удалённые'),
            selected: query.includeDeleted,
            onSelected: (value) =>
                _syncUrl(query.copyWith(includeDeleted: value)),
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
            EmptyStateView(onReset: () => _syncUrl(const GenreQuery()))
          else ...[
            if (narrow)
              EntityCardList<Genre>(
                items: notifier.result.items,
                idOf: (g) => g.id,
                selected: notifier.selected,
                onToggleSelect: notifier.toggleSelection,
                titleOf: (g) =>
                    g.isDeleted ? '${g.name} (удалён)' : g.name,
                subtitleOf: (g) => g.description,
                trailing: _rowActions,
                onOpen: (g) => () => context.go('/genres/${g.id}'),
              )
            else
              EntityTable<Genre>(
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
                    sortField: 'name',
                    build: (g) => Text(
                      g.isDeleted ? '${g.name} (удалён)' : g.name,
                    ),
                  ),
                  TableColumnSpec(
                    label: 'Описание',
                    build: (g) => Text(
                      g.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                actions: _rowActions,
              ),
            const SizedBox(height: 16),
            PaginationBar(
              result: notifier.result,
              onPageChanged: (page) => _syncUrl(query.copyWith(page: page)),
              onSizeChanged: (size) =>
                  _syncUrl(query.copyWith(size: size, page: 1)),
            ),
          ],
        ],
      ),
    );
  }
}