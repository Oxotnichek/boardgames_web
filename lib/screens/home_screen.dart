import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../auth/permissions.dart';
import '../models/role.dart';
import '../state/auth_notifier.dart';
import '../widgets/app_shell.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final auth = context.watch<AuthNotifier>();
    final role = auth.user?.role ?? Role.member;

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
                  'Практика 5',
                  style: textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Авторизация, роли (участник / кладовщик / администратор), '
                  'защита маршрутов и действий в UI. Данные с REST API '
                  '(mock-server :8080).',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge,
                ),
                if (auth.user != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Вы вошли как ${auth.user!.displayName} '
                    '(${auth.user!.role.label})',
                    textAlign: TextAlign.center,
                  ),
                ],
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
                    if (canAccessMembers(role))
                      OutlinedButton.icon(
                        onPressed: () => context.go('/members'),
                        icon: const Icon(Icons.groups),
                        label: const Text('Участники'),
                      ),
                    OutlinedButton.icon(
                      onPressed: () => context.go('/my'),
                      icon: const Icon(Icons.badge_outlined),
                      label: const Text('Мой профиль'),
                    ),
                    if (canAccessAdminUsers(role))
                      OutlinedButton.icon(
                        onPressed: () => context.go('/admin/users'),
                        icon: const Icon(Icons.admin_panel_settings_outlined),
                        label: const Text('Пользователи'),
                      ),
                    if (canAccessAdminStats(role))
                      OutlinedButton.icon(
                        onPressed: () => context.go('/admin/stats'),
                        icon: const Icon(Icons.insights_outlined),
                        label: const Text('Статистика'),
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