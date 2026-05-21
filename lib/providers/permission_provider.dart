import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/native_bridge.dart';

class PermissionState {
  final PermissionStatus activityPermission;
  final bool isAccessibilityGranted;
  final bool isInitialized;

  PermissionState({
    required this.activityPermission,
    required this.isAccessibilityGranted,
    this.isInitialized = false,
  });

  bool get isAllGranted =>
      activityPermission.isGranted && isAccessibilityGranted;

  PermissionState copyWith({
    PermissionStatus? activityPermission,
    bool? isAccessibilityGranted,
    bool? isInitialized,
  }) {
    return PermissionState(
      activityPermission: activityPermission ?? this.activityPermission,
      isAccessibilityGranted: isAccessibilityGranted ?? this.isAccessibilityGranted,
      isInitialized: isInitialized ?? this.isInitialized,
    );
  }
}

class PermissionNotifier extends StateNotifier<PermissionState> {
  PermissionNotifier() : super(PermissionState(
    activityPermission: PermissionStatus.denied,
    isAccessibilityGranted: false,
  )) {
    checkPermissions();
  }

  Future<void> checkPermissions() async {
    if (kIsWeb) {
      state = PermissionState(
        activityPermission: PermissionStatus.granted,
        isAccessibilityGranted: true,
        isInitialized: true,
      );
      return;
    }
    
    final activity = await Permission.activityRecognition.status;
    final accessibility = await NativeBridge.isAccessibilityServiceEnabled();
    
    state = PermissionState(
      activityPermission: activity,
      isAccessibilityGranted: accessibility,
      isInitialized: true,
    );
  }

  Future<void> requestActivityPermission() async {
    final status = await Permission.activityRecognition.request();
    state = state.copyWith(activityPermission: status);
  }

  Future<void> requestAccessibilityPermission() async {
    await NativeBridge.openAccessibilitySettings();
    await checkPermissions();
  }
}

final permissionProvider = StateNotifierProvider<PermissionNotifier, PermissionState>((ref) {
  return PermissionNotifier();
});
