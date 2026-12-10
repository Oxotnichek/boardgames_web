import 'package:material_ui/material_ui.dart';

import '../core/breakpoints.dart';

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

  Widget _card(BuildContext context, T item) {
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
        title: Text(
          titleOf(item),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          subtitleOf(item),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: trailing == null
            ? null
            : Row(mainAxisSize: MainAxisSize.min, children: trailing!(item)),
        onTap: onOpen == null ? null : onOpen!(item),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final columns = cardGridColumns(context);

    if (columns <= 1) {
      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) => _card(context, items[index]),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisExtent: 96,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemBuilder: (context, index) => _card(context, items[index]),
    );
  }
}
