import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../auth/permissions.dart';
import '../core/breakpoints.dart';
import '../models/role.dart';
import '../state/auth_notifier.dart';

class _NavItem {
  final String path;
  final String label;
  final IconData icon;
  final IconData selectedIcon;

  const _NavItem({
    required this.path,
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });
}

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

  List<_NavItem> _navItems(AuthNotifier auth) {
    final items = <_NavItem>[
      const _NavItem(
        path: '/games',
        label: 'Игры',
        icon: Icons.casino_outlined,
        selectedIcon: Icons.casino,
      ),
      const _NavItem(
        path: '/designers',
        label: 'Дизайнеры',
        icon: Icons.brush_outlined,
        selectedIcon: Icons.brush,
      ),
      const _NavItem(
        path: '/genres',
        label: 'Жанры',
        icon: Icons.category_outlined,
        selectedIcon: Icons.category,
      ),
      const _NavItem(
        path: '/publishers',
        label: 'Издательства',
        icon: Icons.business_outlined,
        selectedIcon: Icons.business,
      ),
    ];
    if (canAccessMembers(auth.user?.role ?? Role.member)) {
      items.add(
        const _NavItem(
          path: '/members',
          label: 'Участники',
          icon: Icons.groups_outlined,
          selectedIcon: Icons.groups,
        ),
      );
    }
    return items;
  }

  int _selectedIndex(String location, List<_NavItem> items) {
    for (var i = 0; i < items.length; i++) {
      if (location.startsWith(items[i].path)) return i;
    }
    return -1;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();
    final location = GoRouterState.of(context).uri.path;
    final items = _navItems(auth);
    final selected = _selectedIndex(location, items);
    final bottom = useBottomNavigation(context);
    final extended = useExtendedRail(context);
    final compact = layoutSizeOf(context) == AppLayoutSize.compact;
    final user = auth.user;

    final authActions = <Widget>[
      if (user != null && !compact)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 220),
              child: Text(
                '${user.displayName} · ${user.role.label}',
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ),
        ),
      IconButton(
        tooltip: 'Мой профиль',
        onPressed: () => context.go('/my'),
        icon: const Icon(Icons.badge_outlined),
      ),
      if (canAccessAdminUsers(user?.role ?? Role.member))
        IconButton(
          tooltip: 'Пользователи',
          onPressed: () => context.go('/admin/users'),
          icon: const Icon(Icons.admin_panel_settings_outlined),
        ),
      if (canAccessAdminStats(user?.role ?? Role.member))
        IconButton(
          tooltip: 'Статистика',
          onPressed: () => context.go('/admin/stats'),
          icon: const Icon(Icons.insights_outlined),
        ),
      IconButton(
        tooltip: 'Выход',
        onPressed: () async {
          await auth.logout();
          if (context.mounted) context.go('/login');
        },
        icon: const Icon(Icons.logout),
      ),
    ];

    final mergedActions = [...?actions, ...authActions];

    void onSelect(int index) => context.go(items[index].path);

    final content = constrainPageContent(body);

    if (!bottom) {
      return Scaffold(
        appBar: AppBar(
          title: Text(title, overflow: TextOverflow.ellipsis),
          actions: mergedActions,
        ),
        floatingActionButton: floatingActionButton,
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: selected < 0 ? 0 : selected,
              onDestinationSelected: onSelect,
              extended: extended,
              labelType: extended
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              destinations: items
                  .map(
                    (e) => NavigationRailDestination(
                      icon: Tooltip(message: e.label, child: Icon(e.icon)),
                      selectedIcon: Tooltip(
                        message: e.label,
                        child: Icon(e.selectedIcon),
                      ),
                      label: Text(e.label),
                    ),
                  )
                  .toList(growable: false),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: content),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(title, overflow: TextOverflow.ellipsis),
        actions: mergedActions,
      ),
      floatingActionButton: floatingActionButton,
      body: content,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected < 0 ? 0 : selected,
        onDestinationSelected: onSelect,
        destinations: items
            .map(
              (e) => NavigationDestination(
                icon: Icon(e.icon),
                selectedIcon: Icon(e.selectedIcon),
                label: e.label,
                tooltip: e.label,
              ),
            )
            .toList(growable: false),
      ),
    );
  }
}
