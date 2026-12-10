import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/designer.dart';
import '../../models/designer_query.dart';
import '../../state/designer_list_notifier.dart';
import '../../state/load_status.dart';
import '../../auth/permissions.dart';
import '../../state/auth_notifier.dart';
import '../../core/breakpoints.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/forbidden_snackbar.dart';
import '../../widgets/debounced_search_field.dart';
import '../../widgets/entity_card_list.dart';
import '../../widgets/entity_table.dart';
import '../../widgets/list_states.dart';
import '../../widgets/pagination_bar.dart';

class DesignerListScreen extends StatefulWidget {
  final DesignerQuery initialQuery;

  const DesignerListScreen({super.key, required this.initialQuery});

  @override
  State<DesignerListScreen> createState() => _DesignerListScreenState();
}

class _DesignerListScreenState extends State<DesignerListScreen> {
  bool _filtersExpanded = false;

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DesignerListNotifier>().applyQuery(widget.initialQuery);
    });
  }

  @override
  void didUpdateWidget(covariant DesignerListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialQuery.toQueryParameters().toString() !=
        widget.initialQuery.toQueryParameters().toString()) {
      context.read<DesignerListNotifier>().applyQuery(widget.initialQuery);
    }
  }

  void _syncUrl(DesignerQuery query) {
    final params = query.toQueryParameters();
    final uri = Uri(
      path: '/designers',
      queryParameters: params.isEmpty ? null : params,
    );
    context.go(uri.toString());
  }

  Future<void> _confirmSoftDelete(Designer designer) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Логическое удаление'),
        content: Text('Скрыть «${designer.fullName}»?'),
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
        () => context.read<DesignerListNotifier>().softDelete(designer.id),
      );
    }
  }

  Future<void> _confirmHardDelete(Designer designer) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Физическое удаление'),
        content: Text('Удалить «${designer.fullName}» навсегда?'),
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
        () => context.read<DesignerListNotifier>().hardDelete(designer.id),
      );
    }
  }

  List<Widget> _rowActions(Designer designer) {
    final notifier = context.read<DesignerListNotifier>();
    final role = context.read<AuthNotifier>().user!.role;
    final staff = canUseCrudForms(role);
    final admin = canHardDelete(role);
    if (designer.isDeleted) {
      return [
        if (canRestore(role))
          IconButton(
            tooltip: 'Восстановить',
            onPressed: () => runWithApiFeedback(
              context,
              () => notifier.restore(designer.id),
            ),
            icon: const Icon(Icons.restore),
          ),
        if (admin)
          IconButton(
            tooltip: 'Удалить навсегда',
            onPressed: () => _confirmHardDelete(designer),
            icon: const Icon(Icons.delete_forever),
          ),
      ];
    }
    return [
      IconButton(
        tooltip: 'Карточка',
        onPressed: () => context.go('/designers/${designer.id}'),
        icon: const Icon(Icons.visibility_outlined),
      ),
      if (staff)
        IconButton(
          tooltip: 'Редактировать',
          onPressed: () => context.go('/designers/${designer.id}/edit'),
          icon: const Icon(Icons.edit_outlined),
        ),
      if (canSoftDelete(role))
        IconButton(
          tooltip: 'Логическое удаление',
          onPressed: () => _confirmSoftDelete(designer),
          icon: const Icon(Icons.delete_outline),
        ),
      if (admin)
        IconButton(
          tooltip: 'Физическое удаление',
          onPressed: () => _confirmHardDelete(designer),
          icon: const Icon(Icons.delete_forever),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<DesignerListNotifier>();
    final role = context.watch<AuthNotifier>().user!.role;
    final query = notifier.query;
    final showTable = useTableLayout(context);

    return AppShell(
      title: 'Дизайнеры',
      floatingActionButton: canUseCrudForms(role)
          ? FloatingActionButton.extended(
              onPressed: () => context.go('/designers/new'),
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
            hintText: 'Поиск по имени, e-mail или биографии',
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
                    FilterChip(
                      label: const Text('Показывать удалённые'),
                      selected: query.includeDeleted,
                      onSelected: (value) =>
                          _syncUrl(query.copyWith(includeDeleted: value)),
                    ),
                    TextButton(
                      onPressed: () => _syncUrl(const DesignerQuery()),
                      child: const Text('Сбросить'),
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
            EmptyStateView(onReset: () => _syncUrl(const DesignerQuery()))
          else ...[
            if (!showTable)
              EntityCardList<Designer>(
                items: notifier.result.items,
                idOf: (d) => d.id,
                selected: notifier.selected,
                onToggleSelect: notifier.toggleSelection,
                titleOf: (d) =>
                    d.isDeleted ? '${d.fullName} (удалён)' : d.fullName,
                subtitleOf: (d) => '${d.country} · ${d.email}',
                trailing: _rowActions,
                onOpen: (d) =>
                    () => context.go('/designers/${d.id}'),
              )
            else
              EntityTable<Designer>(
                items: notifier.result.items,
                idOf: (d) => d.id,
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
                    label: 'Фамилия',
                    sortField: 'lastName',
                    build: (d) => Text(
                      d.isDeleted ? '${d.fullName} (удалён)' : d.fullName,
                    ),
                  ),
                  TableColumnSpec(
                    label: 'Страна',
                    sortField: 'country',
                    build: (d) => Text(d.country),
                  ),
                  TableColumnSpec(
                    label: 'E-mail',
                    sortField: 'email',
                    build: (d) => Text(d.email),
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
