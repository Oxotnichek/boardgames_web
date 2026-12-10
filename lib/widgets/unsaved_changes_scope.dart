import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class UnsavedChangesScope extends StatelessWidget {
  final bool dirty;
  final Widget child;

  const UnsavedChangesScope({
    super.key,
    required this.dirty,
    required this.child,
  });

  Future<bool> _confirmLeave(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Несохранённые изменения'),
        content: const Text(
          'Есть несохранённые изменения. Закрыть форму без сохранения?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Остаться'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Закрыть'),
          ),
        ],
      ),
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
