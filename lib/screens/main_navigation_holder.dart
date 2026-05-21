import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme/app_colors.dart';
import '../providers/theme_provider.dart';
import 'dashboard_screen.dart';
import 'insights_screen.dart';
import 'mindful_scroll_screen.dart';

class MainNavigationHolder extends ConsumerStatefulWidget {
  const MainNavigationHolder({super.key});

  @override
  ConsumerState<MainNavigationHolder> createState() => _MainNavigationHolderState();
}

class _MainNavigationHolderState extends ConsumerState<MainNavigationHolder> {
  int _currentIndex = 0;



  @override
  Widget build(BuildContext context) {
    // Watch themeProvider so the background gradient and colors update dynamically
    ref.watch(themeProvider);

    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.backgroundGradient,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: IndexedStack(
          index: _currentIndex,
          children: const [
            DashboardScreen(),
            InsightsScreen(),
            MindfulScrollScreen(),
          ],
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: AppColors.glassBorder, width: 1.0),
            ),
          ),
          child: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(LucideIcons.layoutDashboard),
                label: 'Dashboard',
              ),
              NavigationDestination(
                icon: Icon(LucideIcons.barChart2),
                label: 'Insights',
              ),
              NavigationDestination(
                icon: Icon(LucideIcons.leaf),
                label: 'Mindful Feed',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

