import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_theme.dart';
import '../../features/auth/presentation/auth_controller.dart';

class AppTopBar extends ConsumerWidget {
  final String subtitle;

  const AppTopBar({
    super.key,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(authControllerProvider);
    final auth = ref.read(authControllerProvider.notifier);
    final isManager = role == UserRole.manager;

    return Container(
      height: 96,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFEDEDED)),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.room_service_outlined,
            size: 42,
            color: AppTheme.primary,
          ),
          const SizedBox(width: 12),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'TIMBI FOOD',
                style: TextStyle(
                  color: AppTheme.primary,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Color(0xFF6B7280),
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF8EE),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              children: [
                Icon(Icons.wifi_off_rounded, color: Color(0xFF168A3A)),
                SizedBox(width: 8),
                Text(
                  'HORS-LIGNE',
                  style: TextStyle(
                    color: Color(0xFF168A3A),
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          OutlinedButton.icon(
            onPressed: isManager ? auth.logoutManager : null,
            icon: Icon(isManager ? Icons.logout : Icons.lock_outline),
            label: Text(isManager ? 'Manager' : 'Caissier'),
            style: OutlinedButton.styleFrom(
              foregroundColor: isManager ? AppTheme.primary : const Color(0xFF111827),
              side: const BorderSide(color: Color(0xFFEDEDED)),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}