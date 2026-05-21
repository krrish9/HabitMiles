import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:permission_handler/permission_handler.dart';
import '../providers/permission_provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_container.dart';
import 'main_navigation_holder.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Recheck permissions when returning to the app
      ref.read(permissionProvider.notifier).checkPermissions();
    }
  }

  @override
  Widget build(BuildContext context) {
    final permissionState = ref.watch(permissionProvider);
    ref.watch(themeProvider);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                
                // Logo & Header
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.primaryGradient,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.4),
                          blurRadius: 24,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Icon(
                      LucideIcons.milestone,
                      size: 48,
                      color: Colors.white,
                    ),
                  ),
                ).animate().scale(delay: 200.ms, duration: 600.ms, curve: Curves.easeOutBack),
                
                const SizedBox(height: 24),
                
                Text(
                  "HabitMiles",
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    fontSize: 40,
                    letterSpacing: -1,
                  ),
                ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2),
                
                const SizedBox(height: 8),
                
                Text(
                  "Transform your digital scrolling distance into real-world wellness insights.",
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.2),
                
                const Spacer(),
                
                // Permission Setup Title
                Text(
                  "SET UP PERMISSIONS",
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppColors.textMuted,
                    letterSpacing: 2.0,
                  ),
                ).animate().fadeIn(delay: 700.ms),
                
                const SizedBox(height: 16),

                // Card 1: Steps Tracking
                _buildPermissionCard(
                  context: context,
                  icon: LucideIcons.footprints,
                  iconColor: AppColors.walkingAccent,
                  title: "Walking Movement",
                  description: "Accesses steps sensor to calculate physical walking distance.",
                  isGranted: permissionState.activityPermission.isGranted,
                  onTap: () => ref.read(permissionProvider.notifier).requestActivityPermission(),
                ).animate().fadeIn(delay: 800.ms).slideX(begin: -0.1),

                const SizedBox(height: 16),

                // Card 2: Accessibility Scroll Tracking
                _buildPermissionCard(
                  context: context,
                  icon: LucideIcons.scroll,
                  iconColor: AppColors.scrollAccent,
                  title: "Scroll Tracking",
                  description: "Uses Android Accessibility Service to estimate your digital scroll distance system-wide.",
                  isGranted: permissionState.isAccessibilityGranted,
                  onTap: () => ref.read(permissionProvider.notifier).requestAccessibilityPermission(),
                  isAccessibilityInfo: true,
                ).animate().fadeIn(delay: 1000.ms).slideX(begin: 0.1),
                
                const Spacer(),
                
                // Actions
                ElevatedButton(
                  onPressed: () {
                    // Navigate to dashboard
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const MainNavigationHolder()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: (permissionState.isAccessibilityGranted || permissionState.activityPermission.isGranted)
                          ? AppColors.primaryGradient
                          : LinearGradient(
                              colors: [Colors.grey.shade800, Colors.grey.shade900],
                            ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: (permissionState.isAccessibilityGranted || permissionState.activityPermission.isGranted)
                          ? [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.3),
                                blurRadius: 16,
                                offset: const Offset(0, 4),
                              )
                            ]
                          : null,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      (permissionState.isAccessibilityGranted || permissionState.activityPermission.isGranted)
                          ? "Enter Dashboard"
                          : "Explore App (Read Only Mode)",
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ).animate().fadeIn(delay: 1200.ms),
                
                const SizedBox(height: 8),
                
                Text(
                  "You can change these options anytime in Settings.",
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ).animate().fadeIn(delay: 1300.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPermissionCard({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String description,
    required bool isGranted,
    required VoidCallback onTap,
    bool isAccessibilityInfo = false,
  }) {
    return GlassContainer(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Checkmark or Action Button
          isGranted
              ? Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.walkingAccent,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    LucideIcons.check,
                    color: Colors.white,
                    size: 16,
                  ),
                ).animate().scale(duration: 300.ms, curve: Curves.easeOutBack)
              : OutlinedButton(
                  onPressed: onTap,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: iconColor,
                    side: BorderSide(color: iconColor.withValues(alpha: 0.5)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  child: Text(
                    isAccessibilityInfo ? "Enable" : "Allow",
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
        ],
      ),
    );
  }
}
