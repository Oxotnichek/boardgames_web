import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../repositories/publisher_repository.dart';
import '../../auth/permissions.dart';
import '../../state/auth_notifier.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/list_states.dart';

class PublisherDetailScreen extends StatelessWidget {
  final int publisherId;

  const PublisherDetailScreen({super.key, required this.publisherId});

  @override
  Widget build(BuildContext context) {
    final repo = context.read<PublisherRepository>();
    final canEdit =
        canUseCrudForms(context.watch<AuthNotifier>().user!.role);

    return AppShell(
      title: 'Карточка издательства',
      body: FutureBuilder(
        future: repo.findById(publisherId),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingStateView();
          }
          if (snapshot.hasError) {
            return ErrorStateView(
              message: '${snapshot.error}',
              onRetry: () => context.go('/publishers/$publisherId'),
            );
          }

          final publisher = snapshot.data;
          if (publisher == null) {
            return EmptyStateView(
              title: 'Издательство не найдено',
              message: 'Запись с id=$publisherId отсутствует в памяти.',
              onReset: () => context.go('/publishers'),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                publisher.name,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              if (publisher.isDeleted)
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
              _row('Страна', publisher.country),
              _row('Город', publisher.city),
              _row('Основано', '${publisher.foundedYear}'),
              _row('Сайт', publisher.website),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                children: [
                  OutlinedButton(
                    onPressed: () => context.go('/publishers'),
                    child: const Text('К списку'),
                  ),
                  if (canEdit)
                    FilledButton.tonal(
                      onPressed: () =>
                          context.go('/publishers/${publisher.id}/edit'),
                      child: const Text('Редактировать'),
                    ),
                  FilledButton.tonal(
                    onPressed: () => context.go(
                      Uri(
                        path: '/games',
                        queryParameters: {
                          'publisherId': '${publisher.id}',
                        },
                      ).toString(),
                    ),
                    child: const Text('Игры издательства'),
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
