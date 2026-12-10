import 'package:material_ui/material_ui.dart';

class EntityCardList<T> extends StatelessWidget {
  final List<T> items;
  final int Function(T item) idOf;
  final Set<int> selected;
  final ValueChanged<int>? onToggleSelect;
  final String Function(T item) titleOf;
  final String Function(T item) subtitleOf;
  final List<Widget> Function(T item)? trailing;
  final VoidCallback Function(T item)? onOpen;

  const EntityCardList({
    super.key,
    required this.items,
    required this.idOf,
    required this.titleOf,
    required this.subtitleOf,
    this.selected = const {},
    this.onToggleSelect,
    this.trailing,
    this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final item = items[index];
        final id = idOf(item);
        final isSelected = selected.contains(id);

        return Card(
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            leading: onToggleSelect == null
                ? null
                : Checkbox(
                    value: isSelected,
                    onChanged: (_) => onToggleSelect!(id),
                  ),
            title: Text(titleOf(item)),
            subtitle: Text(subtitleOf(item)),
            trailing: trailing == null
                ? null
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: trailing!(item),
                  ),
            onTap: onOpen == null ? null : onOpen!(item),
          ),
        );
      },
    );
  }
}
