import 'package:flutter/material.dart';

import 'app_bottom_nav.dart';
import 'app_top_bar.dart';

class AppShell extends StatelessWidget {
  final String subtitle;
  final int currentIndex;
  final Widget child;

  const AppShell({
    super.key,
    required this.subtitle,
    required this.currentIndex,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          AppTopBar(subtitle: subtitle),
          Expanded(child: child),
          AppBottomNav(currentIndex: currentIndex),
        ],
      ),
    );
  }
}