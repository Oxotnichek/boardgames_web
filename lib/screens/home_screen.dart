import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/app_shell.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppShell(
      title: 'Каталог настольных игр',
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Практика 2–3',
                  style: textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Пять сущностей каталога: игры, дизайнеры, жанры, '
                  'издательства и участники клуба. Списки с поиском, '
                  'фильтрами, пагинацией и формами создания/редактирования. '
                  'Данные сохраняются локально (SharedPreferences).',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    FilledButton.icon(
                      onPressed: () => context.go('/games'),
                      icon: const Icon(Icons.casino),
                      label: const Text('Игры'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => context.go('/designers'),
                      icon: const Icon(Icons.brush),
                      label: const Text('Дизайнеры'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => context.go('/genres'),
                      icon: const Icon(Icons.category),
                      label: const Text('Жанры'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => context.go('/publishers'),
                      icon: const Icon(Icons.business),
                      label: const Text('Издательства'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => context.go('/members'),
                      icon: const Icon(Icons.groups),
                      label: const Text('Участники'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}