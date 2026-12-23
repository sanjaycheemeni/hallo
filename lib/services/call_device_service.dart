import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

abstract final class CallDeviceService {
  static Timer? _ring;

  static void init() {
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'hallo_call',
        channelName: 'Hallo calls',
        channelDescription: 'Shown while you are in a call.',
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.nothing(),
        allowWakeLock: true,
        allowWifiLock: true,
      ),
    );
  }

  static void startRinging() {
    stopRinging();
    _buzz();
    _ring = Timer.periodic(const Duration(seconds: 2), (_) => _buzz());
  }

  static void _buzz() {
    HapticFeedback.vibrate();
    SystemSound.play(SystemSoundType.alert);
  }

  static void stopRinging() {
    _ring?.cancel();
    _ring = null;
  }

  /// Keeps the screen on and the call alive when the app is in the background.
  /// Keeps the screen on and the call alive when the app is in the background.
  static Future<void> startSession(
    String peerName, {
    required bool video,
  }) async {
    try {
      await WakelockPlus.enable();
    } catch (_) {}
    try {
      if (await FlutterForegroundTask.isRunningService) return;
      await FlutterForegroundTask.startService(
        serviceId: 4201,
        serviceTypes: [
          if (video) ForegroundServiceTypes.camera,
          ForegroundServiceTypes.microphone,
        ],
        notificationTitle: 'Hallo call',
        notificationText: 'In a call with $peerName',
      );
    } catch (_) {}
  }

  static Future<void> stopSession() async {
    try {
      await WakelockPlus.disable();
    } catch (_) {}
    try {
      if (await FlutterForegroundTask.isRunningService) {
        await FlutterForegroundTask.stopService();
      }
    } catch (_) {}
  }
}
