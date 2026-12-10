import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class AppShell extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;

  const AppShell({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.floatingActionButton,
  });

  int _selectedIndex(String location) {
    if (location.startsWith('/publishers')) return 1;
    if (location.startsWith('/games')) return 0;
    return -1;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final selected = _selectedIndex(location);
    final wide = MediaQuery.sizeOf(context).width >= 900;

    final destinations = const [
      NavigationDestination(
        icon: Icon(Icons.casino_outlined),
        selectedIcon: Icon(Icons.casino),
        label: 'Игры',
      ),
      NavigationDestination(
        icon: Icon(Icons.business_outlined),
        selectedIcon: Icon(Icons.business),
        label: 'Издательства',
      ),
    ];

    void onSelect(int index) {
      switch (index) {
        case 0:
          context.go('/games');
        case 1:
          context.go('/publishers');
      }
    }

    if (wide) {
      return Scaffold(
        appBar: AppBar(
          title: Text(title),
          actions: actions,
        ),
        floatingActionButton: floatingActionButton,
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: selected < 0 ? 0 : selected,
              onDestinationSelected: onSelect,
              labelType: NavigationRailLabelType.all,
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.casino_outlined),
                  selectedIcon: Icon(Icons.casino),
                  label: Text('Игры'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.business_outlined),
                  selectedIcon: Icon(Icons.business),
                  label: Text('Издательства'),
                ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: body),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: actions,
      ),
      floatingActionButton: floatingActionButton,
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected < 0 ? 0 : selected,
        onDestinationSelected: onSelect,
        destinations: destinations,
      ),
    );
  }
}
