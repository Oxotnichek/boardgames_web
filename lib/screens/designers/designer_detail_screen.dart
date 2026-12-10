import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../repositories/designer_repository.dart';
import '../../auth/permissions.dart';
import '../../state/auth_notifier.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/list_states.dart';

class DesignerDetailScreen extends StatelessWidget {
  final int designerId;

  const DesignerDetailScreen({super.key, required this.designerId});

  @override
  Widget build(BuildContext context) {
    final repo = context.read<DesignerRepository>();
    final canEdit =
        canUseCrudForms(context.watch<AuthNotifier>().user!.role);

    return AppShell(
      title: 'Карточка дизайнера',
      body: FutureBuilder(
        future: repo.findById(designerId),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingStateView();
          }
          if (snapshot.hasError) {
            return ErrorStateView(
              message: '${snapshot.error}',
              onRetry: () => context.go('/designers/$designerId'),
            );
          }

          final designer = snapshot.data;
          if (designer == null) {
            return EmptyStateView(
              title: 'Дизайнер не найден',
              message: 'Запись с id=$designerId отсутствует.',
              onReset: () => context.go('/designers'),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                designer.fullName,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              if (designer.isDeleted)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Запись логически удалена',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              _row('Страна', designer.country),
              _row('E-mail', designer.email),
              _row('Биография', designer.bio.isEmpty ? '—' : designer.bio),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                children: [
                  OutlinedButton(
                    onPressed: () => context.go('/designers'),
                    child: const Text('К списку'),
                  ),
                  if (canEdit)
                    FilledButton.tonal(
                      onPressed: () =>
                          context.go('/designers/${designer.id}/edit'),
                      child: const Text('Редактировать'),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}