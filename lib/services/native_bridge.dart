import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NativeBridge {
  static const MethodChannel _channel = MethodChannel('com.example.habitmiles/stats');

  static Future<bool> isAccessibilityServiceEnabled() async {
    if (kIsWeb) return true;
    try {
      final bool enabled = await _channel.invokeMethod('isAccessibilityServiceEnabled');
      return enabled;
    } on PlatformException catch (_) {
      return false;
    }
  }

  static Future<bool> openAccessibilitySettings() async {
    if (kIsWeb) return true;
    try {
      final bool opened = await _channel.invokeMethod('openAccessibilitySettings');
      return opened;
    } on PlatformException catch (_) {
      return false;
    }
  }

  static Future<Map<String, dynamic>> getStats({String? date}) async {
    final targetDate = date ?? _todayKey();
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final scroll = prefs.getDouble('web_scroll_$targetDate') ?? 0.0;
      final steps = prefs.getInt('web_steps_$targetDate') ?? 0;
      return {
        'scrollMeters': scroll,
        'steps': steps,
        'accessibilityEnabled': true,
      };
    }
    try {
      final Map<dynamic, dynamic>? stats = await _channel.invokeMethod(
        'getStats',
        {'date': targetDate},
      );
      if (stats != null) {
        return Map<String, dynamic>.from(stats);
      }
    } on PlatformException catch (_) {
      // Return empty default stats on non-Android platform or errors
    }
    return {
      'scrollMeters': 0.0,
      'steps': 0,
      'accessibilityEnabled': false,
    };
  }

  static Future<bool> mockScrollAndSteps({
    required double scrollMeters,
    required int steps,
    String? date,
  }) async {
    final targetDate = date ?? _todayKey();
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('web_scroll_$targetDate', scrollMeters);
      await prefs.setInt('web_steps_$targetDate', steps);
      return true;
    }
    try {
      final bool success = await _channel.invokeMethod('mockScrollAndSteps', {
        'scrollMeters': scrollMeters,
        'steps': steps,
        'date': targetDate,
      });
      return success;
    } on PlatformException catch (_) {
      return false;
    }
  }

  static Future<bool> resetStats({String? date}) async {
    final targetDate = date ?? _todayKey();
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('web_scroll_$targetDate');
      await prefs.remove('web_steps_$targetDate');
      return true;
    }
    try {
      final bool success = await _channel.invokeMethod('resetStats', {'date': targetDate});
      return success;
    } on PlatformException catch (_) {
      return false;
    }
  }

  static String _todayKey() {
    final now = DateTime.now();
    return "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
  }
}
