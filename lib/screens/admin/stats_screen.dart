import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../auth/auth_api.dart';
import '../../widgets/app_shell.dart';

class AdminStatsScreen extends StatefulWidget {
  const AdminStatsScreen({super.key});

  @override
  State<AdminStatsScreen> createState() => _AdminStatsScreenState();
}

class _AdminStatsScreenState extends State<AdminStatsScreen> {
  late Future<AdminStats> _future;

  @override
  void initState() {
    super.initState();
    _future = context.read<AuthApi>().fetchStats();
  }

  Widget _statCard(String title, int value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(icon, size: 36),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  '$value',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Статистика',
      body: FutureBuilder<AdminStats>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('${snapshot.error}'));
          }
          final stats = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _statCard('Пользователи', stats.users, Icons.people_outline),
              _statCard('Игры', stats.games, Icons.casino_outlined),
              _statCard(
                'Участники клуба',
                stats.members,
                Icons.groups_outlined,
              ),
              _statCard(
                'Издательства',
                stats.publishers,
                Icons.business_outlined,
              ),
            ],
          );
        },
      ),
    );
  }
}
