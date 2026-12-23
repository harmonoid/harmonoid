import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'package:harmonoid/extensions/string.dart';
import 'package:harmonoid/utils/window_lifecycle.dart';

/// {@template platform_utils}
///
/// PlatformUtils
/// ------------
/// Implementation to invoke platform specific utility methods.
///
/// {@endtemplate}
class PlatformUtils {
  static const String kDefaultVersion = '0.0.1';

  static const String kMethodChannelName = 'com.alexmercerind.harmonoid/utils';

  static const String kMoveTaskToBackMethodName = 'moveTaskToBack';
  static const String kShowToastMethodName = 'showToast';
  static const String kShowToastArgText = 'text';
  static const String kGetSystemAccentColorMethodName = 'getSystemAccentColor';
  static const String kNotifySceneDidDisconnectMethodName = 'notifySceneDidDisconnect';
  static const String kNotifyActivityDestroyedMethodName = 'notifyActivityDestroyed';

  /// Singleton instance.
  static final PlatformUtils instance = PlatformUtils._();

  /// Whether the [instance] is initialized.
  static bool initialized = false;

  /// {@macro platform_utils}
  PlatformUtils._();

  /// Initializes the [instance].
  static Future<void> ensureInitialized() async {
    if (initialized) return;
    initialized = true;
    await instance._fetchPackageInfo();
    if (Platform.isAndroid || Platform.isIOS) {
      instance._channel.setMethodCallHandler((call) async {
        switch (call.method) {
          case kNotifySceneDidDisconnectMethodName:
          case kNotifyActivityDestroyedMethodName:
            return WindowLifecycle.windowCloseHandler(force: true);
          default:
            throw MissingPluginException();
        }
      });
    }
  }

  /// Version of the application.
  String version = 'v$kDefaultVersion';

  /// Build number of the application.
  int? buildNumber;

  Future<void> moveTaskToBack() async {
    if (!Platform.isAndroid) return;

    return _channel.invokeMethod(kMoveTaskToBackMethodName);
  }

  Future<void> showToast(String text) async {
    if (!Platform.isAndroid) return;

    return _channel.invokeMethod(kShowToastMethodName, {kShowToastArgText: text});
  }

  Future<Color?> getSystemAccentColor() async {
    if (!Platform.isIOS) return null;

    final value = await _channel.invokeMethod<int>(kGetSystemAccentColorMethodName);
    if (value == null) return null;
    return Color(value);
  }

  Future<void> _fetchPackageInfo() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      if (!packageInfo.version.isBlank) version = 'v${packageInfo.version}';
      if (!packageInfo.buildNumber.isBlank) buildNumber = int.tryParse(packageInfo.buildNumber);
    } catch (exception, stacktrace) {
      debugPrint(exception.toString());
      debugPrint(stacktrace.toString());
    }
  }

  final MethodChannel _channel = const MethodChannel(kMethodChannelName);
}
