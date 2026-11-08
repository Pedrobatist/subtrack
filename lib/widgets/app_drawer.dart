import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/auth_service.dart';

/// Itens de navegação principais, partilhados pelo menu lateral,
/// pela barra inferior (telemóvel) e pela barra lateral (tablet/web).
class NavItem {
  const NavItem(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

const navItems = [
  NavItem('Subscrições', Icons.list_alt_outlined, Icons.list_alt),
  NavItem('Estatísticas', Icons.insights_outlined, Icons.insights),
  NavItem('Perfil', Icons.person_outline, Icons.person),
];

/// Menu lateral da aplicação.
///
/// As ações (nova subscrição, sobre, terminar sessão) são recebidas como
/// callbacks para serem executadas com o contexto do ecrã principal,
/// depois de o menu fechar.
class AppDrawer extends StatelessWidget {
  const AppDrawer({
    super.key,
    required this.currentIndex,
    required this.onSelect,
    required this.onAdd,
    required this.onAbout,
    required this.onLogout,
  });

  final int currentIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd;
  final VoidCallback onAbout;
  final VoidCallback onLogout;

  /// Fecha o menu e só depois executa a ação.
  void _closeAnd(BuildContext context, VoidCallback action) {
    Navigator.pop(context);
    action();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthService>().currentUser;
    final theme = Theme.of(context);

    return NavigationDrawer(
      selectedIndex: currentIndex,
      onDestinationSelected: (i) => _closeAnd(context, () => onSelect(i)),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 24, 16, 16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                child: Text(user?.initial ?? '?'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user?.name ?? '',
                        style: theme.textTheme.titleMedium,
                        overflow: TextOverflow.ellipsis),
                    Text(user?.email ?? '',
                        style: theme.textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(indent: 28, endIndent: 28),
        for (final item in navItems)
          NavigationDrawerDestination(
            icon: Icon(item.icon),
            selectedIcon: Icon(item.selectedIcon),
            label: Text(item.label),
          ),
        const Divider(indent: 28, endIndent: 28),
        _DrawerAction(
          icon: Icons.add_circle_outline,
          label: 'Nova subscrição',
          onTap: () => _closeAnd(context, onAdd),
        ),
        _DrawerAction(
          icon: Icons.info_outline,
          label: 'Sobre a aplicação',
          onTap: () => _closeAnd(context, onAbout),
        ),
        _DrawerAction(
          icon: Icons.logout,
          label: 'Terminar sessão',
          onTap: () => _closeAnd(context, onLogout),
        ),
      ],
    );
  }
}

class _DrawerAction extends StatelessWidget {
  const _DrawerAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: ListTile(
        leading: Icon(icon),
        title: Text(label),
        shape: const StadiumBorder(),
        onTap: onTap,
      ),
    );
  }
}
