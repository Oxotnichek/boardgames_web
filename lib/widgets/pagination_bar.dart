import 'package:material_ui/material_ui.dart';

import '../models/page_result.dart';

class PaginationBar extends StatelessWidget {
  final PageResult<dynamic> result;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<int> onSizeChanged;
  final List<int> sizeOptions;

  const PaginationBar({
    super.key,
    required this.result,
    required this.onPageChanged,
    required this.onSizeChanged,
    this.sizeOptions = const [10, 25, 50],
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('Всего: ${result.total}'),
        Text('Стр. ${result.page} / ${result.totalPages}'),
        IconButton(
          tooltip: 'Первая',
          onPressed: result.hasPrevious ? () => onPageChanged(1) : null,
          icon: const Icon(Icons.first_page),
        ),
        IconButton(
          tooltip: 'Предыдущая',
          onPressed: result.hasPrevious
              ? () => onPageChanged(result.page - 1)
              : null,
          icon: const Icon(Icons.chevron_left),
        ),
        IconButton(
          tooltip: 'Следующая',
          onPressed: result.hasNext
              ? () => onPageChanged(result.page + 1)
              : null,
          icon: const Icon(Icons.chevron_right),
        ),
        IconButton(
          tooltip: 'Последняя',
          onPressed: result.hasNext
              ? () => onPageChanged(result.totalPages)
              : null,
          icon: const Icon(Icons.last_page),
        ),
        const SizedBox(width: 8),
        const Text('На странице:'),
        DropdownButton<int>(
          value: sizeOptions.contains(result.size)
              ? result.size
              : sizeOptions.first,
          items: sizeOptions
              .map(
                (size) => DropdownMenuItem(value: size, child: Text('$size')),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) onSizeChanged(value);
          },
        ),
      ],
    );
  }
}
