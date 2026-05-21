import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../providers/stats_provider.dart';

import '../theme/app_colors.dart';
import '../widgets/glass_container.dart';

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsState = ref.watch(statsProvider);
    final history = statsState.weeklyHistory;

    // Calculations for summaries
    double totalWalkMeters = 0;
    double totalScrollMeters = 0;
    double maxMetersValue = 500; // minimum scale ceiling

    for (var day in history) {
      totalScrollMeters += day.scrollMeters;
      totalWalkMeters += day.walkMeters;
      if (day.scrollMeters > maxMetersValue) maxMetersValue = day.scrollMeters;
      if (day.walkMeters > maxMetersValue) maxMetersValue = day.walkMeters;
    }

    final double weeklyRatio = totalScrollMeters == 0
        ? (totalWalkMeters > 0 ? 10.0 : 1.0)
        : totalWalkMeters / totalScrollMeters;

    // Helper to format weekday names
    String getWeekdayName(DateTime date) {
      final now = DateTime.now();
      if (date.year == now.year && date.month == now.month && date.day == now.day) {
        return "Today";
      }
      final yesterday = now.subtract(const Duration(days: 1));
      if (date.year == yesterday.year && date.month == yesterday.month && date.day == yesterday.day) {
        return "Yest.";
      }
      
      switch (date.weekday) {
        case DateTime.monday: return "Mon";
        case DateTime.tuesday: return "Tue";
        case DateTime.wednesday: return "Wed";
        case DateTime.thursday: return "Thu";
        case DateTime.friday: return "Fri";
        case DateTime.saturday: return "Sat";
        case DateTime.sunday: return "Sun";
        default: return "";
      }
    }

    String formatDistance(double meters) {
      if (meters >= 1000) {
        return "${(meters / 1000).toStringAsFixed(1)}km";
      }
      return "${meters.toStringAsFixed(0)}m";
    }

    // Build Bar Chart Data
    List<BarChartGroupData> buildBarGroups() {
      List<BarChartGroupData> groups = [];
      for (int i = 0; i < history.length; i++) {
        final day = history[i];
        groups.add(
          BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: day.walkMeters,
                color: AppColors.walkingAccent,
                width: 7,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(4),
                ),
              ),
              BarChartRodData(
                toY: day.scrollMeters,
                color: AppColors.scrollAccent,
                width: 7,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(4),
                ),
              ),
            ],
            barsSpace: 4,
          ),
        );
      }
      return groups;
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Weekly Insights",
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    "Digital scrolling vs real world steps",
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 24),

              // Chart Container
              GlassContainer(
                height: 240,
                padding: const EdgeInsets.only(top: 24, bottom: 12, left: 16, right: 16),
                child: history.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: maxMetersValue * 1.15,
                          barTouchData: BarTouchData(
                            enabled: true,
                            touchTooltipData: BarTouchTooltipData(
                              getTooltipColor: (_) => AppColors.backgroundCard.withValues(alpha: 0.95),
                              tooltipBorder: BorderSide(color: AppColors.glassBorder),
                              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                                final isWalk = rodIndex == 0;
                                final label = isWalk ? "Walked" : "Scrolled";
                                final color = isWalk ? AppColors.walkingAccent : AppColors.scrollAccent;
                                return BarTooltipItem(
                                  "$label\n${formatDistance(rod.toY)}",
                                  TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12),
                                );
                              },
                            ),
                          ),
                          titlesData: FlTitlesData(
                            show: true,
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  final index = value.toInt();
                                  if (index >= 0 && index < history.length) {
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: Text(
                                        getWeekdayName(history[index].date),
                                        style: TextStyle(
                                          color: AppColors.textMuted,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    );
                                  }
                                  return const Text('');
                                },
                              ),
                            ),
                            leftTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                          ),
                          gridData: const FlGridData(show: false),
                          borderData: FlBorderData(show: false),
                          barGroups: buildBarGroups(),
                        ),
                      ),
              ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05),

              const SizedBox(height: 12),
              
              // Legend
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(color: AppColors.walkingAccent, borderRadius: BorderRadius.circular(2)),
                  ),
                  const SizedBox(width: 6),
                  Text("Walking", style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  const SizedBox(width: 24),
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(color: AppColors.scrollAccent, borderRadius: BorderRadius.circular(2)),
                  ),
                  const SizedBox(width: 6),
                  Text("Scrolling", style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),

              const SizedBox(height: 24),

              // Weekly Summary Cards
              Row(
                children: [
                  Expanded(
                    child: GlassContainer(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("7-DAY WALK", style: TextStyle(fontSize: 10, color: AppColors.textMuted, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          Text(formatDistance(totalWalkMeters), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.walkingAccent)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: GlassContainer(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("7-DAY SCROLL", style: TextStyle(fontSize: 10, color: AppColors.textMuted, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          Text(formatDistance(totalScrollMeters), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.scrollAccent)),
                        ],
                      ),
                    ),
                  ),
                ],
              ).animate().fadeIn(delay: 200.ms),

              const SizedBox(height: 16),

              // Overall Status Insight
              GlassContainer(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: (totalWalkMeters >= totalScrollMeters ? AppColors.walkingAccent : AppColors.scrollAccent).withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        totalWalkMeters >= totalScrollMeters ? LucideIcons.thumbsUp : LucideIcons.footprints,
                        color: totalWalkMeters >= totalScrollMeters ? AppColors.walkingAccent : AppColors.scrollAccent,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Weekly Balance Rating",
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textPrimary),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            totalWalkMeters >= totalScrollMeters
                                ? "Mindful Balance! You walked ${(weeklyRatio).toStringAsFixed(1)}x more than you scrolled this week."
                                : "Scroll Overdrive! You scrolled ${(totalScrollMeters / (totalWalkMeters > 0 ? totalWalkMeters : 1)).toStringAsFixed(1)}x more than you walked.",
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 300.ms),

              const SizedBox(height: 24),

              // History list title
              Text(
                "DAILY LOGS",
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppColors.textMuted,
                  letterSpacing: 2.0,
                ),
              ).animate().fadeIn(delay: 400.ms),

              const SizedBox(height: 12),

              // List of Daily Logs
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: history.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  // Show in reverse order (newest first)
                  final day = history[history.length - 1 - index];
                  final ratio = day.walkMeters >= day.scrollMeters ? day.walkToScrollRatio : day.scrollToWalkRatio;
                  final isWalkHeavy = day.walkMeters >= day.scrollMeters;
                  
                  return GlassContainer(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${day.date.day}/${day.date.month} - ${getWeekdayName(day.date)}",
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textPrimary),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(LucideIcons.footprints, size: 12, color: AppColors.walkingAccent),
                                const SizedBox(width: 4),
                                Text(formatDistance(day.walkMeters), style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                                const SizedBox(width: 12),
                                Icon(LucideIcons.scroll, size: 12, color: AppColors.scrollAccent),
                                const SizedBox(width: 4),
                                Text(formatDistance(day.scrollMeters), style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                              ],
                            )
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: (isWalkHeavy ? AppColors.walkingAccent : AppColors.scrollAccent).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            day.scrollMeters == 0 && day.walkMeters == 0
                                ? "Balanced"
                                : "${ratio.toStringAsFixed(1)}x ${isWalkHeavy ? 'Walk' : 'Scroll'}",
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isWalkHeavy ? AppColors.walkingAccent : AppColors.scrollAccent,
                            ),
                          ),
                        )
                      ],
                    ),
                  );
                },
              ).animate().fadeIn(delay: 500.ms),
              
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
