import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/club_member.dart';
import '../../models/club_member_query.dart';
import '../../state/club_member_list_notifier.dart';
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

class MemberListScreen extends StatefulWidget {
  final ClubMemberQuery initialQuery;

  const MemberListScreen({super.key, required this.initialQuery});

  @override
  State<MemberListScreen> createState() => _MemberListScreenState();
}

class _MemberListScreenState extends State<MemberListScreen> {
  static const _statusLabels = {
    'active': 'Активна',
    'expired': 'Истекла',
    'blocked': 'Заблокирована',
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClubMemberListNotifier>().applyQuery(widget.initialQuery);
    });
  }

  @override
  void didUpdateWidget(covariant MemberListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialQuery.toQueryParameters().toString() !=
        widget.initialQuery.toQueryParameters().toString()) {
      context.read<ClubMemberListNotifier>().applyQuery(widget.initialQuery);
    }
  }

  void _syncUrl(ClubMemberQuery query) {
    final params = query.toQueryParameters();
    final uri = Uri(
      path: '/members',
      queryParameters: params.isEmpty ? null : params,
    );
    context.go(uri.toString());
  }

  String _statusLabel(String status) =>
      _statusLabels[status] ?? status;

  List<Widget> _rowActions(ClubMember member) {
    final notifier = context.read<ClubMemberListNotifier>();
    final role = context.read<AuthNotifier>().user!.role;
    final staff = canUseCrudForms(role);
    final admin = canHardDelete(role);
    if (member.isDeleted) {
      return [
        if (canRestore(role))
          IconButton(
            tooltip: 'Восстановить',
            onPressed: () => runWithApiFeedback(
              context,
              () => notifier.restore(member.id),
            ),
            icon: const Icon(Icons.restore),
          ),
        if (admin)
          IconButton(
            tooltip: 'Удалить навсегда',
            onPressed: () => runWithApiFeedback(
              context,
              () => notifier.hardDelete(member.id),
            ),
            icon: const Icon(Icons.delete_forever),
          ),
      ];
    }
    return [
      IconButton(
        tooltip: 'Карточка',
        onPressed: () => context.go('/members/${member.id}'),
        icon: const Icon(Icons.visibility_outlined),
      ),
      if (staff)
        IconButton(
          tooltip: 'Редактировать',
          onPressed: () => context.go('/members/${member.id}/edit'),
          icon: const Icon(Icons.edit_outlined),
        ),
      if (canSoftDelete(role))
        IconButton(
          tooltip: 'Логическое удаление',
          onPressed: () => runWithApiFeedback(
            context,
            () => notifier.softDelete(member.id),
          ),
          icon: const Icon(Icons.delete_outline),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<ClubMemberListNotifier>();
    final role = context.watch<AuthNotifier>().user!.role;
    final query = notifier.query;
    final narrow = MediaQuery.sizeOf(context).width < 600;

    return AppShell(
      title: 'Участники клуба',
      floatingActionButton: canUseCrudForms(role)
          ? FloatingActionButton.extended(
              onPressed: () => context.go('/members/new'),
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
            hintText: 'Поиск по имени, e-mail или телефону',
            onChanged: (value) => _syncUrl(query.copyWith(search: value)),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 220,
                child: DropdownButtonFormField<String?>(
                  // ignore: deprecated_member_use
                  value: query.cardStatus,
                  decoration: const InputDecoration(
                    labelText: 'Статус карты',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Все статусы'),
                    ),
                    for (final entry in _statusLabels.entries)
                      DropdownMenuItem<String?>(
                        value: entry.key,
                        child: Text(entry.value),
                      ),
                  ],
                  onChanged: (value) =>
                      _syncUrl(query.copyWith(cardStatus: value)),
                ),
              ),
              FilterChip(
                label: const Text('Показывать удалённые'),
                selected: query.includeDeleted,
                onSelected: (value) =>
                    _syncUrl(query.copyWith(includeDeleted: value)),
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
            EmptyStateView(onReset: () => _syncUrl(const ClubMemberQuery()))
          else ...[
            if (narrow)
              EntityCardList<ClubMember>(
                items: notifier.result.items,
                idOf: (m) => m.id,
                selected: notifier.selected,
                onToggleSelect: notifier.toggleSelection,
                titleOf: (m) =>
                    m.isDeleted ? '${m.fullName} (удалён)' : m.fullName,
                subtitleOf: (m) =>
                    '${m.email} · карта ${_statusLabel(m.card.status)}',
                trailing: _rowActions,
                onOpen: (m) => () => context.go('/members/${m.id}'),
              )
            else
              EntityTable<ClubMember>(
                items: notifier.result.items,
                idOf: (m) => m.id,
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
                    label: 'Участник',
                    sortField: 'lastName',
                    build: (m) => Text(
                      m.isDeleted ? '${m.fullName} (удалён)' : m.fullName,
                    ),
                  ),
                  TableColumnSpec(
                    label: 'E-mail',
                    build: (m) => Text(m.email),
                  ),
                  TableColumnSpec(
                    label: 'Телефон',
                    build: (m) => Text(m.phone),
                  ),
                  TableColumnSpec(
                    label: 'Статус карты',
                    build: (m) => Text(_statusLabel(m.card.status)),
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