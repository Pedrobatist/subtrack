import 'package:flutter/material.dart';

import '../utils/session_actions.dart';
import '../widgets/app_drawer.dart';
import 'profile_screen.dart';
import 'stats_screen.dart';
import 'subscriptions_list_screen.dart';

/// Ecrã principal (área autenticada) com três separadores.
///
/// Adapta a navegação à largura do ecrã:
/// - telemóvel (< 720 px): barra de navegação inferior;
/// - tablet/web (>= 720 px): barra lateral (NavigationRail).
/// O menu lateral (Drawer) está sempre disponível no ícone ☰.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _wideBreakpoint = 720.0;

  int _index = 0;

  final _pages = const [
    SubscriptionsListScreen(),
    StatsScreen(),
    ProfileScreen(),
  ];

  void _select(int index) => setState(() => _index = index);

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'SubTrack',
      applicationVersion: '1.0.0 · Milestone 1',
      applicationIcon: const Icon(Icons.subscriptions_rounded, size: 40),
      applicationLegalese: 'Computação Móvel · ISPGAYA 2026/2027',
      children: const [
        SizedBox(height: 12),
        Text('Aplicação para registar subscrições, saber quanto gasta por '
            'mês e ano e não ser apanhado de surpresa pelas próximas '
            'cobranças. Nesta versão os dados ficam guardados no '
            'dispositivo.'),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= _wideBreakpoint;
    final page = IndexedStack(index: _index, children: _pages);

    return Scaffold(
      appBar: AppBar(title: Text(navItems[_index].label)),
      drawer: AppDrawer(
        currentIndex: _index,
        onSelect: _select,
        onAdd: () => openNewSubscription(context),
        onAbout: _showAbout,
        onLogout: () => confirmLogout(context),
      ),
      body: wide
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _index,
                  onDestinationSelected: _select,
                  extended: width >= 1100,
                  labelType: width >= 1100
                      ? NavigationRailLabelType.none
                      : NavigationRailLabelType.all,
                  destinations: [
                    for (final item in navItems)
                      NavigationRailDestination(
                        icon: Icon(item.icon),
                        selectedIcon: Icon(item.selectedIcon),
                        label: Text(item.label),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: page),
              ],
            )
          : page,
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: _select,
              destinations: [
                for (final item in navItems)
                  NavigationDestination(
                    icon: Icon(item.icon),
                    selectedIcon: Icon(item.selectedIcon),
                    label: item.label,
                  ),
              ],
            ),
      floatingActionButton: _index == 0
          ? FloatingActionButton.extended(
              onPressed: () => openNewSubscription(context),
              icon: const Icon(Icons.add),
              label: const Text('Nova'),
            )
          : null,
    );
  }
}
