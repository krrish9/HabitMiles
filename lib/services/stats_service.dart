import 'native_bridge.dart';

class DailyStats {
  final DateTime date;
  final double scrollMeters;
  final int steps;

  DailyStats({
    required this.date,
    required this.scrollMeters,
    required this.steps,
  });

  double get walkMeters => steps * 0.762; // 0.762 meters per step average

  double get walkToScrollRatio {
    if (scrollMeters == 0) return walkMeters > 0 ? 10.0 : 0.0;
    return walkMeters / scrollMeters;
  }

  double get scrollToWalkRatio {
    if (walkMeters == 0) return scrollMeters > 0 ? 10.0 : 0.0;
    return scrollMeters / walkMeters;
  }
  
  String get comparisonInsight {
    final double scroll = scrollMeters;
    final double walk = walkMeters;
    
    if (scroll == 0 && walk == 0) {
      return "Start moving and scrolling to see insights!";
    }
    
    if (scroll > walk) {
      final ratio = scrollToWalkRatio;
      if (ratio > 5) {
        return "Warning: You've scrolled over 5x more than you walked today. Time for a screen break!";
      } else if (ratio > 2) {
        return "You're scrolling significantly more than you walk. Try matching your scroll with some steps!";
      } else {
        return "You're scrolling slightly more than you walk. A quick 10-minute walk will balance it out.";
      }
    } else {
      final ratio = walkToScrollRatio;
      if (ratio > 3) {
        return "Excellent! You're walking way more than you scroll. You're a true mindful walker today!";
      } else {
        return "Great balance! Your walking movement is keeping pace with your digital scrolling.";
      }
    }
  }

  // Fun equivalencies
  String get scrollEquivalency {
    if (scrollMeters < 1) return "A tiny crawl.";
    if (scrollMeters < 50) return "Equivalent to scrolling the length of an Olympic swimming pool (50m).";
    if (scrollMeters < 150) return "Equivalent to scrolling the height of the Statue of Liberty (93m).";
    if (scrollMeters < 330) return "Equivalent to scrolling the height of the Eiffel Tower (330m).";
    if (scrollMeters < 828) return "Equivalent to scrolling the height of the Burj Khalifa (828m).";
    return "Equivalent to scrolling the height of ${((scrollMeters / 828) * 10).round() / 10} Burj Khalifas!";
  }
}

class StatsService {
  static String formatDate(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  static Future<DailyStats> getTodayStats() async {
    final todayStr = formatDate(DateTime.now());
    final stats = await NativeBridge.getStats(date: todayStr);
    
    return DailyStats(
      date: DateTime.now(),
      scrollMeters: stats['scrollMeters'] ?? 0.0,
      steps: stats['steps'] ?? 0,
    );
  }

  static Future<List<DailyStats>> getWeeklyHistory() async {
    List<DailyStats> history = [];
    final now = DateTime.now();
    
    for (int i = 6; i >= 0; i--) {
      final targetDate = now.subtract(Duration(days: i));
      final dateStr = formatDate(targetDate);
      final stats = await NativeBridge.getStats(date: dateStr);
      
      history.add(DailyStats(
        date: targetDate,
        scrollMeters: stats['scrollMeters'] ?? 0.0,
        steps: stats['steps'] ?? 0,
      ));
    }
    
    return history;
  }
}
