import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../repositories/club_member_repository.dart';
import '../../auth/permissions.dart';
import '../../state/auth_notifier.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/list_states.dart';

class MemberDetailScreen extends StatelessWidget {
  final int memberId;

  const MemberDetailScreen({super.key, required this.memberId});

  static const _statusLabels = {
    'active': 'Активна',
    'expired': 'Истекла',
    'blocked': 'Заблокирована',
  };

  String _fmt(DateTime d) {
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    return '$day.$month.${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.read<ClubMemberRepository>();
    final canEdit =
        canUseCrudForms(context.watch<AuthNotifier>().user!.role);

    return AppShell(
      title: 'Карточка участника',
      body: FutureBuilder(
        future: repo.findById(memberId),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingStateView();
          }
          if (snapshot.hasError) {
            return ErrorStateView(
              message: '${snapshot.error}',
              onRetry: () => context.go('/members/$memberId'),
            );
          }

          final member = snapshot.data;
          if (member == null) {
            return EmptyStateView(
              title: 'Участник не найден',
              message: 'Запись с id=$memberId отсутствует.',
              onReset: () => context.go('/members'),
            );
          }

          final card = member.card;
          final status =
              _statusLabels[card.status] ?? card.status;

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                member.fullName,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              if (member.isDeleted)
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
              _row('E-mail', member.email),
              _row('Телефон', member.phone.isEmpty ? '—' : member.phone),
              const SizedBox(height: 16),
              Text(
                'Членский билет',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              _row('Номер', card.number),
              _row('Выдан', _fmt(card.issuedAt)),
              _row('Действует до', _fmt(card.expiresAt)),
              _row('Статус', status),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                children: [
                  OutlinedButton(
                    onPressed: () => context.go('/members'),
                    child: const Text('К списку'),
                  ),
                  if (canEdit)
                    FilledButton.tonal(
                      onPressed: () =>
                          context.go('/members/${member.id}/edit'),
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