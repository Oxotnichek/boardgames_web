import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../widgets/app_shell.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Каталог настольных игр',
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Практика 2',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Списки, поиск, фильтрация и пагинация. '
                  'Данные хранятся в памяти.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => context.go('/games'),
                  icon: const Icon(Icons.casino),
                  label: const Text('Каталог игр'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => context.go('/publishers'),
                  icon: const Icon(Icons.business),
                  label: const Text('Издательства'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
