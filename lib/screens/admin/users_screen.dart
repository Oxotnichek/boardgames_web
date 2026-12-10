import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../auth/auth_api.dart';
import '../../core/api_messages.dart';
import '../../core/api_exceptions.dart';
import '../../models/app_user.dart';
import '../../models/role.dart';
import '../../widgets/app_shell.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  late Future<List<AppUser>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<AppUser>> _load() {
    return context.read<AuthApi>().listUsers();
  }

  Future<void> _changeRole(AppUser user, Role role) async {
    try {
      await context.read<AuthApi>().updateUserRole(userId: user.id, role: role);
      setState(() => _future = _load());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Роль ${user.username} → ${role.label}')),
        );
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(apiLoadErrorMessage(e))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Пользователи',
      body: FutureBuilder<List<AppUser>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('${snapshot.error}'));
          }
          final users = snapshot.data ?? const [];
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: users.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final user = users[index];
              return ListTile(
                title: Text(user.displayName),
                subtitle: Text('@${user.username} · ${user.role.label}'),
                trailing: DropdownButton<Role>(
                  value: user.role,
                  items: Role.values
                      .map(
                        (r) => DropdownMenuItem(
                          value: r,
                          child: Text(r.label),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (role) {
                    if (role != null) _changeRole(user, role);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}