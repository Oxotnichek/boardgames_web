import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'responsive_dialog.dart';

class UnsavedChangesScope extends StatelessWidget {
  final bool dirty;
  final Widget child;

  const UnsavedChangesScope({
    super.key,
    required this.dirty,
    required this.child,
  });

  Future<bool> _confirmLeave(BuildContext context) async {
    final result = await showConfirmDialog(
      context: context,
      title: 'Несохранённые изменения',
      message: 'Есть несохранённые изменения. Закрыть форму без сохранения?',
      cancelLabel: 'Остаться',
      confirmLabel: 'Закрыть',
    );
    return result == true;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !dirty,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop || !dirty) return;
        final leave = await _confirmLeave(context);
        if (leave && context.mounted) {
          context.pop();
        }
      },
      child: child,
    );
  }
}
