import 'package:material_ui/material_ui.dart';

class ChipOption {
  final int id;
  final String label;

  const ChipOption({required this.id, required this.label});
}

class MultiIdChipsField extends FormField<List<int>> {
  MultiIdChipsField({
    super.key,
    required List<ChipOption> options,
    required String label,
    List<int>? initialValue,
    super.validator,
    ValueChanged<List<int>>? onSelectionChanged,
    bool enabled = true,
  }) : super(
          initialValue: initialValue ?? const <int>[],
          builder: (state) {
            final selected = state.value ?? const <int>[];
            return InputDecorator(
              decoration: InputDecoration(
                labelText: label,
                border: const OutlineInputBorder(),
                errorText: state.errorText,
              ),
              child: options.isEmpty
                  ? Text(
                      'Нет доступных вариантов',
                      style: TextStyle(
                        color: Theme.of(state.context)
                            .colorScheme
                            .onSurfaceVariant,
                      ),
                    )
                  : Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final option in options)
                          FilterChip(
                            label: Text(option.label),
                            selected: selected.contains(option.id),
                            onSelected: enabled
                                ? (value) {
                                    final next = List<int>.from(selected);
                                    if (value) {
                                      if (!next.contains(option.id)) {
                                        next.add(option.id);
                                      }
                                    } else {
                                      next.remove(option.id);
                                    }
                                    state.didChange(next);
                                    onSelectionChanged?.call(next);
                                  }
                                : null,
                          ),
                      ],
                    ),
            );
          },
        );
}