import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habitmiles/main.dart';
import 'package:habitmiles/theme/app_colors.dart';
import 'package:habitmiles/providers/theme_provider.dart';

void main() {
  testWidgets('HabitMiles Theme Toggle Test', (WidgetTester tester) async {
    // Build our app with a ProviderScope
    await tester.pumpWidget(
      const ProviderScope(
        child: HabitMilesApp(),
      ),
    );

    // Initial state: starts with onboarding or dashboard depending on permissions.
    // By default, permissionState is notAllGranted so it shows OnboardingScreen.
    // Let's verify MaterialApp's themeMode is initially dark.
    final MaterialApp app = tester.widget(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(AppColors.isDark, true);

    // To test toggler directly on Dashboard, let's override permissions or trigger a rebuild with themeProvider changed
    final container = ProviderContainer();
    expect(container.read(themeProvider), ThemeMode.dark);
    
    // Toggle the theme provider
    container.read(themeProvider.notifier).state = ThemeMode.light;
    expect(container.read(themeProvider), ThemeMode.light);
  });
}
