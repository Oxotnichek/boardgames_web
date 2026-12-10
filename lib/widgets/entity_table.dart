import 'package:material_ui/material_ui.dart';

class TableColumnSpec<T> {
  final String label;
  final String? sortField;
  final bool numeric;
  final Widget Function(T item) build;

  const TableColumnSpec({
    required this.label,
    required this.build,
    this.sortField,
    this.numeric = false,
  });
}

class EntityTable<T> extends StatelessWidget {
  final List<TableColumnSpec<T>> columns;
  final List<T> items;
  final int Function(T item) idOf;
  final Set<int> selected;
  final ValueChanged<int>? onToggleSelect;
  final String? sortField;
  final bool sortAscending;
  final void Function(String field)? onSort;
  final List<Widget> Function(T item)? actions;

  const EntityTable({
    super.key,
    required this.columns,
    required this.items,
    required this.idOf,
    this.selected = const {},
    this.onToggleSelect,
    this.sortField,
    this.sortAscending = true,
    this.onSort,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final showSelection = onToggleSelect != null;
    final showActions = actions != null;

    return LayoutBuilder(
      builder: (context, constraints) {
        return Scrollbar(
          thumbVisibility: true,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: SingleChildScrollView(
                child: DataTable(
                  sortColumnIndex: _sortColumnIndex(showSelection),
                  sortAscending: sortAscending,
                  columns: [
                    if (showSelection) const DataColumn(label: Text('')),
                    ...columns.map((col) {
                      return DataColumn(
                        label: Text(col.label),
                        numeric: col.numeric,
                        onSort: col.sortField == null || onSort == null
                            ? null
                            : (_, _) => onSort!(col.sortField!),
                      );
                    }),
                    if (showActions) const DataColumn(label: Text('Действия')),
                  ],
                  rows: items.map((item) {
                    final id = idOf(item);
                    final isSelected = selected.contains(id);
                    return DataRow(
                      selected: isSelected,
                      cells: [
                        if (showSelection)
                          DataCell(
                            Checkbox(
                              value: isSelected,
                              onChanged: (_) => onToggleSelect!(id),
                            ),
                          ),
                        ...columns.map(
                          (col) => DataCell(
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 280),
                              child: col.build(item),
                            ),
                          ),
                        ),
                        if (showActions)
                          DataCell(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: actions!(item),
                            ),
                          ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  int? _sortColumnIndex(bool showSelection) {
    if (sortField == null) return null;
    final offset = showSelection ? 1 : 0;
    for (var i = 0; i < columns.length; i++) {
      if (columns[i].sortField == sortField) {
        return i + offset;
      }
    }
    return null;
  }
}
