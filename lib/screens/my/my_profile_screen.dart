import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/role.dart';
import '../../state/auth_notifier.dart';
import '../../widgets/app_shell.dart';

class MyProfileScreen extends StatelessWidget {
  const MyProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();
    final user = auth.user;
    final theme = Theme.of(context);

    return AppShell(
      title: 'Мой билет',
      body: user == null
          ? const Center(child: Text('Нет данных пользователя'))
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Card(
                  margin: const EdgeInsets.all(24),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          user.displayName,
                          style: theme.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text('@${user.username}'),
                        const SizedBox(height: 16),
                        Chip(
                          avatar: const Icon(Icons.badge_outlined, size: 18),
                          label: Text(user.role.label),
                        ),
                        const SizedBox(height: 24),
                        if (user.role == Role.member) ...[
                          const Text(
                            'Как участник клуба вы можете просматривать каталог '
                            'и свой профиль. Управление данными доступно '
                            'кладовщику и администратору.',
                          ),
                          const SizedBox(height: 16),
                          FilledButton.tonal(
                            onPressed: () => context.go('/games'),
                            child: const Text('Открыть каталог игр'),
                          ),
                        ] else ...[
                          const Text(
                            'Используйте навигацию для работы с каталогом '
                            'в соответствии с вашей ролью.',
                          ),
                        ],
                        const SizedBox(height: 24),
                        const Divider(),
                        const SizedBox(height: 8),
                        Text(
                          'Демо пункта 17 (клиент ≠ защита)',
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          '1) DevTools → Application → Local Storage → '
                          'ключ auth_user_json → role: "admin".\n'
                          '2) Нажмите кнопку ниже — UI подхватит подмену.\n'
                          '3) Попробуйте hard delete: сервер ответит 403.',
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: () => context
                              .read<AuthNotifier>()
                              .applyUserFromLocalStorage(),
                          child: const Text(
                            'Применить пользователя из localStorage',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
