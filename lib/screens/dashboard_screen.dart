import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../providers/stats_provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/comparison_ring.dart';
import '../widgets/stats_card.dart';
import '../widgets/glass_container.dart';
 
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});
 
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsState = ref.watch(statsProvider);
    final statsNotifier = ref.read(statsProvider.notifier);
    final themeMode = ref.watch(themeProvider);
    
    final today = statsState.todayStats;
    
    // Formatting distance strings
    String formatDistance(double meters) {
      if (meters >= 1000) {
        return "${(meters / 1000).toStringAsFixed(2)} km";
      }
      return "${meters.toStringAsFixed(0)} m";
    }
 
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => statsNotifier.refresh(),
          color: AppColors.primary,
          backgroundColor: AppColors.backgroundLight,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Today's Balance",
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          "Walk distance vs scroll distance",
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(
                            themeMode == ThemeMode.dark ? LucideIcons.sun : LucideIcons.moon,
                            size: 20,
                          ),
                          onPressed: () {
                            ref.read(themeProvider.notifier).state =
                                themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
                          },
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.glassBg,
                            side: BorderSide(color: AppColors.glassBorder),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(LucideIcons.refreshCw, size: 20),
                          onPressed: () {
                            statsNotifier.refresh();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Stats updated!"),
                                duration: Duration(seconds: 1),
                              ),
                            );
                          },
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.glassBg,
                            side: BorderSide(color: AppColors.glassBorder),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                
                const SizedBox(height: 32),
                
                // Ring Visualization
                Center(
                  child: ComparisonRing(
                    walkMeters: today.walkMeters,
                    scrollMeters: today.scrollMeters,
                    size: 210,
                  ),
                ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),
                
                const SizedBox(height: 32),
                
                // Double Stats Row
                Row(
                  children: [
                    Expanded(
                      child: StatsCard(
                        title: "WALKED",
                        primaryValue: formatDistance(today.walkMeters),
                        secondaryValue: "${today.steps} Steps",
                        icon: LucideIcons.footprints,
                        accentColor: AppColors.walkingAccent,
                        progressGradient: AppColors.walkGradient,
                        progressPercent: today.walkMeters / 1000.0, // Progress relative to 1km goal
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: StatsCard(
                        title: "SCROLLED",
                        primaryValue: formatDistance(today.scrollMeters),
                        secondaryValue: "Digital distance",
                        icon: LucideIcons.scroll,
                        accentColor: AppColors.scrollAccent,
                        progressGradient: AppColors.scrollGradient,
                        progressPercent: today.scrollMeters / 1000.0, // Progress relative to 1km
                      ),
                    ),
                  ],
                ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),
                
                const SizedBox(height: 20),
                
                // Accessibility Service Toggle Alert
                 if (!statsState.isAccessibilityActive)
                  GlassContainer(
                    borderColor: AppColors.scrollAccent.withValues(alpha: 0.3),
                    backgroundColor: AppColors.scrollAccent.withValues(alpha: 0.04),
                    padding: const EdgeInsets.all(16),
                    margin: const EdgeInsets.only(bottom: 20),
                    child: Row(
                      children: [
                        Icon(LucideIcons.alertTriangle, color: AppColors.scrollAccent, size: 24),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "System Tracker is Off",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                "Enable the Accessibility Service to track scrolling in other apps.",
                                style: TextStyle(
                                  color: AppColors.textSecondary.withValues(alpha: 0.9),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: () {
                            ref.read(statsProvider.notifier).mockAddScroll(0.0); // Triggers permission refresh in service
                            // Open settings
                            importNativeSettings();
                          },
                          style: TextButton.styleFrom(
                            backgroundColor: AppColors.scrollAccent.withValues(alpha: 0.12),
                            foregroundColor: AppColors.scrollAccent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text("Setup", style: TextStyle(fontWeight: FontWeight.bold)),
                        )
                      ],
                    ),
                  ).animate().fadeIn(delay: 300.ms),
                
                // Balance Insights Card
                GlassContainer(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          today.walkMeters >= today.scrollMeters
                              ? LucideIcons.smile
                              : LucideIcons.compass,
                          color: AppColors.primary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Mindful Balance",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              today.comparisonInsight,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),
                
                const SizedBox(height: 16),
                
                // Equivalency Card
                GlassContainer(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.goldAccent.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          LucideIcons.trophy,
                          color: AppColors.goldAccent,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Scroll Landmark",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              today.scrollEquivalency,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.1),
                
                const SizedBox(height: 32),
                
                // Developer Playroom / Mock Tools
                Text(
                  "DEVELOPER PLAYROOM",
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppColors.textMuted,
                    letterSpacing: 2.0,
                  ),
                ).animate().fadeIn(delay: 600.ms),
                
                const SizedBox(height: 12),
                
                GlassContainer(
                  backgroundColor: AppColors.primary.withValues(alpha: 0.03),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        "Simulate movement & scrolling to test charts, historical graphs, and ratios instantly.",
                        style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                statsNotifier.mockAddScroll(100.0);
                              },
                              icon: const Icon(LucideIcons.plus, size: 14),
                              label: const Text("+100m Scroll"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.scrollAccent.withValues(alpha: 0.15),
                                foregroundColor: AppColors.scrollAccent,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                statsNotifier.mockAddSteps(500);
                              },
                              icon: const Icon(LucideIcons.plus, size: 14),
                              label: const Text("+500 Steps"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.walkingAccent.withValues(alpha: 0.15),
                                foregroundColor: AppColors.walkingAccent,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: () {
                          statsNotifier.resetToday();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Stats reset successfully!")),
                          );
                        },
                        icon: const Icon(LucideIcons.trash2, size: 14),
                        label: const Text("Reset Daily Metrics"),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textMuted,
                          side: BorderSide(color: AppColors.glassBorder),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 700.ms),
                
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void importNativeSettings() async {
    // Dynamically launch Accessibility settings
    try {
      final bridge = await importBridge();
      await bridge.openAccessibilitySettings();
    } catch (_) {}
  }
}

// Lazy load class to avoid cyclic dependencies
dynamic importBridge() async {
  return await Future.value(
    // Local class representation
    _BridgeProxy()
  );
}

class _BridgeProxy {
  Future<void> openAccessibilitySettings() async {
    final nativeChannel = const WidgetNotifier()._openChannel();
    await nativeChannel.invokeMethod('openAccessibilitySettings');
  }
}

class WidgetNotifier {
  const WidgetNotifier();
  dynamic _openChannel() {
    return const MethodChannel('com.example.habitmiles/stats');
  }
}
