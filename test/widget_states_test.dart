import 'package:boardgames_web/auth/permissions.dart';
import 'package:boardgames_web/models/role.dart';
import 'package:boardgames_web/widgets/list_states.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('состояние загрузки показывает индикатор', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: LoadingStateView())),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('пустой результат показывает сообщение', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmptyStateView(title: 'Игр не найдено', onReset: () {}),
        ),
      ),
    );
    expect(find.text('Игр не найдено'), findsOneWidget);
    expect(find.text('Сбросить фильтры'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('ошибка показывает кнопку повтора', (tester) async {
    var retried = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorStateView(
            message: 'Сервер недоступен',
            onRetry: () => retried = true,
          ),
        ),
      ),
    );
    expect(find.text('Ошибка загрузки'), findsOneWidget);
    expect(find.text('Сервер недоступен'), findsOneWidget);
    await tester.tap(find.text('Повторить'));
    await tester.pump();
    expect(retried, isTrue);
  });

  testWidgets('валидация формы срабатывает на пустом поле', (tester) async {
    final key = GlobalKey<FormState>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Form(
            key: key,
            child: Column(
              children: [
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Название'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Укажите название'
                      : null,
                ),
                FilledButton(
                  onPressed: () => key.currentState!.validate(),
                  child: const Text('Сохранить'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Сохранить'));
    await tester.pump();
    expect(find.text('Укажите название'), findsOneWidget);
  });

  testWidgets('элемент скрыт при недостаточной роли', (tester) async {
    Widget buildFor(Role role) {
      return MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              const Text('Каталог'),
              if (canUseCrudForms(role))
                FloatingActionButton.extended(
                  onPressed: () {},
                  label: const Text('Добавить'),
                  icon: const Icon(Icons.add),
                ),
              if (canAccessAdminUsers(role))
                IconButton(
                  tooltip: 'Пользователи',
                  onPressed: () {},
                  icon: const Icon(Icons.admin_panel_settings_outlined),
                ),
            ],
          ),
        ),
      );
    }

    await tester.pumpWidget(buildFor(Role.member));
    expect(find.text('Добавить'), findsNothing);
    expect(find.byTooltip('Пользователи'), findsNothing);

    await tester.pumpWidget(buildFor(Role.staff));
    expect(find.text('Добавить'), findsOneWidget);
    expect(find.byTooltip('Пользователи'), findsNothing);

    await tester.pumpWidget(buildFor(Role.admin));
    expect(find.text('Добавить'), findsOneWidget);
    expect(find.byTooltip('Пользователи'), findsOneWidget);
  });
}
