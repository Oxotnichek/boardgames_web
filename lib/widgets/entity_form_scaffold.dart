import 'package:material_ui/material_ui.dart';

import 'app_shell.dart';
import 'list_states.dart';

class EntityFormScaffold extends StatelessWidget {
  final String title;
  final GlobalKey<FormState> formKey;
  final VoidCallback onSave;
  final Widget child;
  final bool loading;
  final bool saving;

  const EntityFormScaffold({
    super.key,
    required this.title,
    required this.formKey,
    required this.onSave,
    required this.child,
    this.loading = false,
    this.saving = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: title,
      actions: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          child: FilledButton(
            onPressed: loading || saving ? null : onSave,
            child: saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Сохранить'),
          ),
        ),
      ],
      body: loading
          ? const LoadingStateView()
          : Form(
              key: formKey,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: child,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
