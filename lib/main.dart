import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'theme/app_theme.dart';
import 'theme/app_colors.dart';
import 'screens/onboarding_screen.dart';
import 'screens/main_navigation_holder.dart';
import 'providers/permission_provider.dart';
import 'providers/theme_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const ProviderScope(
      child: HabitMilesApp(),
    ),
  );
}

class HabitMilesApp extends ConsumerWidget {
  const HabitMilesApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final permissionState = ref.watch(permissionProvider);
    final themeMode = ref.watch(themeProvider);

    // Sync static AppColors state with current ThemeMode
    AppColors.isDark = themeMode == ThemeMode.dark;

    return MaterialApp(
      title: 'HabitMiles',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: _getHomeScreen(permissionState),
    );
  }

  Widget _getHomeScreen(PermissionState state) {
    if (!state.isInitialized) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    
    // Automatically skip onboarding if permissions are already configured
    if (state.isAllGranted) {
      return const MainNavigationHolder();
    }
    
    return const OnboardingScreen();
  }
}
