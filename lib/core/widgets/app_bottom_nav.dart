import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/pin_dialog.dart';
import '../theme/app_theme.dart';

class AppBottomNav extends ConsumerWidget {
  final int currentIndex;

  const AppBottomNav({
    super.key,
    required this.currentIndex,
  });

  Future<void> _goProtectedRoute({
    required BuildContext context,
    required WidgetRef ref,
    required String route,
  }) async {
    final auth = ref.read(authControllerProvider.notifier);

    if (auth.isManager) {
      context.go(route);
      return;
    }

    final accepted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PinDialog(),
    );

    if (accepted == true) {
      ref.read(authControllerProvider.notifier).loginManager();

      if (context.mounted) {
        context.go(route);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(authControllerProvider);
    final isManager = role == UserRole.manager;

    final items = [
      _NavItem('Caisse', Icons.point_of_sale, '/', false),
      _NavItem('Historique', Icons.history, '/history', false),
      _NavItem('Produits', Icons.inventory_2_outlined, '/products', true),
      _NavItem('Rapports', Icons.bar_chart_rounded, '/reports', true),
    ];

    return Container(
      height: 76,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Color(0xFFEDEDED)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (index) {
          final item = items[index];
          final selected = index == currentIndex;
          final locked = item.managerOnly && !isManager;

          return InkWell(
            onTap: () {
              if (item.managerOnly) {
                _goProtectedRoute(
                  context: context,
                  ref: ref,
                  route: item.route,
                );
              } else {
                context.go(item.route);
              }
            },
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              child: Row(
                children: [
                  Icon(
                    locked ? Icons.lock_outline : item.icon,
                    color: selected ? AppTheme.primary : const Color(0xFF7B7F89),
                    size: 26,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    item.label,
                    style: TextStyle(
                      color: selected ? AppTheme.primary : const Color(0xFF7B7F89),
                      fontSize: 16,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _NavItem {
  final String label;
  final IconData icon;
  final String route;
  final bool managerOnly;

  _NavItem(this.label, this.icon, this.route, this.managerOnly);
}