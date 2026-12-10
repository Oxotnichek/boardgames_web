import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../repositories/genre_repository.dart';
import '../../auth/permissions.dart';
import '../../state/auth_notifier.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/list_states.dart';

class GenreDetailScreen extends StatelessWidget {
  final int genreId;

  const GenreDetailScreen({super.key, required this.genreId});

  @override
  Widget build(BuildContext context) {
    final repo = context.read<GenreRepository>();
    final canEdit = canUseCrudForms(context.watch<AuthNotifier>().user!.role);

    return AppShell(
      title: 'Карточка жанра',
      body: FutureBuilder(
        future: repo.findById(genreId),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingStateView();
          }
          if (snapshot.hasError) {
            return ErrorStateView(
              message: '${snapshot.error}',
              onRetry: () => context.go('/genres/$genreId'),
            );
          }

          final genre = snapshot.data;
          if (genre == null) {
            return EmptyStateView(
              title: 'Жанр не найден',
              message: 'Запись с id=$genreId отсутствует.',
              onReset: () => context.go('/genres'),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                genre.name,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              if (genre.isDeleted)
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
              Text(
                genre.description.isEmpty
                    ? 'Описание не задано.'
                    : genre.description,
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                children: [
                  OutlinedButton(
                    onPressed: () => context.go('/genres'),
                    child: const Text('К списку'),
                  ),
                  if (canEdit)
                    FilledButton.tonal(
                      onPressed: () => context.go('/genres/${genre.id}/edit'),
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
}
