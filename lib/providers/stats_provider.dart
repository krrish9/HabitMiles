import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/stats_service.dart';
import '../services/native_bridge.dart';

class StatsState {
  final DailyStats todayStats;
  final List<DailyStats> weeklyHistory;
  final bool isAccessibilityActive;
  final bool isLoading;

  StatsState({
    required this.todayStats,
    required this.weeklyHistory,
    required this.isAccessibilityActive,
    this.isLoading = false,
  });

  StatsState copyWith({
    DailyStats? todayStats,
    List<DailyStats>? weeklyHistory,
    bool? isAccessibilityActive,
    bool? isLoading,
  }) {
    return StatsState(
      todayStats: todayStats ?? this.todayStats,
      weeklyHistory: weeklyHistory ?? this.weeklyHistory,
      isAccessibilityActive: isAccessibilityActive ?? this.isAccessibilityActive,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class StatsNotifier extends StateNotifier<StatsState> {
  Timer? _refreshTimer;

  StatsNotifier() : super(StatsState(
    todayStats: DailyStats(date: DateTime.now(), scrollMeters: 0.0, steps: 0),
    weeklyHistory: [],
    isAccessibilityActive: false,
    isLoading: true,
  )) {
    refresh();
    // Check for stats updates every 3 seconds to keep UI reactive in foreground
    _refreshTimer = Timer.periodic(const Duration(seconds: 3), (_) => refresh(silent: true));
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> refresh({bool silent = false}) async {
    if (!silent) {
      state = state.copyWith(isLoading: true);
    }
    
    try {
      final today = await StatsService.getTodayStats();
      final history = await StatsService.getWeeklyHistory();
      final active = await NativeBridge.isAccessibilityServiceEnabled();
      
      state = StatsState(
        todayStats: today,
        weeklyHistory: history,
        isAccessibilityActive: active,
        isLoading: false,
      );
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> mockAddScroll(double meters) async {
    await NativeBridge.mockScrollAndSteps(scrollMeters: meters, steps: 0);
    await refresh(silent: true);
  }

  Future<void> mockAddSteps(int steps) async {
    await NativeBridge.mockScrollAndSteps(scrollMeters: 0, steps: steps);
    await refresh(silent: true);
  }

  Future<void> resetToday() async {
    await NativeBridge.resetStats();
    await refresh();
  }
}

final statsProvider = StateNotifierProvider<StatsNotifier, StatsState>((ref) {
  return StatsNotifier();
});
