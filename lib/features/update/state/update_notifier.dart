import 'dart:async';
import 'dart:ffi';
import 'dart:io';

import 'package:desktop_app_updater/desktop_app_updater.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as path;
import 'package:url_launcher/url_launcher_string.dart';

import 'package:harmonoid/core/configuration/configuration.dart';
import 'package:harmonoid/features/update/api/release_get.dart';
import 'package:harmonoid/features/update/mappers/abi.dart';
import 'package:harmonoid/features/update/models/github_release.dart';
import 'package:harmonoid/features/update/update.dart';
import 'package:harmonoid/features/update/welcome.dart';
import 'package:harmonoid/utils/platform_utils.dart';

/// {@template update_notifier}
///
/// UpdateNotifier
/// --------------
/// Implementation to handle in-app updates.
///
/// {@endtemplate}
class UpdateNotifier extends ChangeNotifier {
  static const String kSkipInAppUpdateDialog = 'SKIP_IN_APP_UPDATE_DIALOG';
  static const String kDownloadUrl = 'https://harmonoid.com/downloads';
  static const String kAndroidDownloadUrl = 'https://play.google.com/store/apps/details?id=com.alexmercerind.harmonoid';
  static const String kIOSDownloadUrl = 'https://apps.apple.com/us/app/harmonoid/id6787241125';
  static const String kDesktopAutoUpdaterAppcastUrl = 'https://github.com/alexmercerind2/harmonoid-updates/blob/main';
  static const String kDesktopAutoUpdaterPublicKey = 'MqSzzm7lUyti6vcR4gp8UXOXH7bfM3DEA3VKzW3uRt0=';
  static const String kDesktopAutoUpdaterDirectoryName = 'Updates';
  static const int kDesktopAutoUpdaterMaxAttemptCount = 5;

  static final UpdateNotifier instance = UpdateNotifier._();

  /// {@macro update_notifier}
  UpdateNotifier._() {
    _desktopAutoUpdaterInitialize();
  }

  AppUpdater? desktopAutoUpdater;

  GithubRelease? manualUpdateRelease;

  Future<void> check({BuildContext? context}) async {
    final buildNumber = PlatformUtils.instance.buildNumber;
    final desktopAutoUpdateEnabled = Configuration.instance.desktopAutoUpdate;
    // Until the user installs a newer build by hand
    final desktopAutoUpdateAttemptsFailed =
        buildNumber == null ||
        (Configuration.instance.desktopAutoUpdateAttemptCount > kDesktopAutoUpdaterMaxAttemptCount && Configuration.instance.desktopAutoUpdateAttemptBuildNumber > buildNumber);
    if (desktopAutoUpdater != null && desktopAutoUpdateEnabled && !desktopAutoUpdateAttemptsFailed) {
      unawaited(_desktopAutoUpdateCheck());
    } else {
      await _manualUpdateCheck(context: context);
    }
  }

  Future<void> showWelcomeIfRequired(BuildContext context) async {
    try {
      // Welcome displayed previously
      if (Configuration.instance.updateWelcomedVersion == PlatformUtils.instance.version) return;

      // Fresh install
      if (Configuration.instance.metaLaunchCount == 1) {
        await Configuration.instance.set(updateWelcomedVersion: PlatformUtils.instance.version);
        return;
      }

      final releaseGet = ReleaseGet();
      final release = await releaseGet(tagName: PlatformUtils.instance.version);

      // Network/API error
      if (release == null) return;
      // Dialog disabled by the update
      if (release.body.contains(kSkipInAppUpdateDialog)) {
        await Configuration.instance.set(updateWelcomedVersion: PlatformUtils.instance.version);
        return;
      }
      // BuildContext not mounted
      if (!context.mounted) return;

      final result = await showWelcome(context, release);

      if (!result) return;

      // Ack'd by the user
      await Configuration.instance.set(updateWelcomedVersion: PlatformUtils.instance.version);
    } on ReleaseGetNotFoundException {
      // No release for this version
      await Configuration.instance.set(updateWelcomedVersion: PlatformUtils.instance.version);
    } catch (exception, stacktrace) {
      debugPrint(exception.toString());
      debugPrint(stacktrace.toString());
    }
  }

  Future<void> manualDownload() async {
    String url = kDownloadUrl;
    if (Platform.isAndroid) {
      url = kAndroidDownloadUrl;
    }
    if (Platform.isIOS) {
      url = kIOSDownloadUrl;
    }
    try {
      await launchUrlString(url, mode: LaunchMode.externalApplication);
    } catch (exception, stacktrace) {
      debugPrint(exception.toString());
      debugPrint(stacktrace.toString());
    }
  }

  Future<void> _desktopAutoUpdateCheck() async {
    try {
      await desktopAutoUpdater?.check();
    } on UpdateAlreadyDownloadedException {
      // Waiting for restart()
    } on UpdateFailedException catch (exception) {
      // The launcher rolled this build back, exhaust all attempts to trigger manual update flow.
      await _desktopAutoUpdateSetAttempt(exception.buildNumber, kDesktopAutoUpdaterMaxAttemptCount + 1);
    } catch (exception, stacktrace) {
      debugPrint(exception.toString());
      debugPrint(stacktrace.toString());
    }
  }

  Future<void> _manualUpdateCheck({BuildContext? context}) async {
    try {
      final releaseGet = ReleaseGet();
      final release = await releaseGet();

      // Network/API error
      if (release == null) return;

      manualUpdateRelease = compareVersions(release.tagName, PlatformUtils.instance.version) ? release : null;
      notifyListeners();

      // Already on a newer version
      if (manualUpdateRelease == null) return;
      // Dialog disabled by the update
      if (release.body.contains(kSkipInAppUpdateDialog)) return;
      // Update skipped previously
      if (Configuration.instance.updateSkippedVersion == release.tagName) return;
      // BuildContext not passed/mounted
      if (context == null || !context.mounted) return;

      final result = await showUpdate(context, release);

      if (result) return;

      // Skipped by the user
      await Configuration.instance.set(updateSkippedVersion: release.tagName);
    } catch (exception, stacktrace) {
      debugPrint(exception.toString());
      debugPrint(stacktrace.toString());
    }
  }

  Future<void> _desktopAutoUpdateSetAttempt(int buildNumber, int count) async {
    try {
      await Configuration.instance.set(desktopAutoUpdateAttemptBuildNumber: buildNumber, desktopAutoUpdateAttemptCount: count);
      notifyListeners();
    } catch (exception, stacktrace) {
      debugPrint(exception.toString());
      debugPrint(stacktrace.toString());
    }
  }

  void _desktopAutoUpdateDownloadProgressListener() {
    final availableBuildNumber = desktopAutoUpdater?.availableBuildNumber.value;
    if (availableBuildNumber == null) return;

    final downloaded = (desktopAutoUpdater?.downloadProgress.value ?? 0.0) > 0.99;
    if (_desktopAutoUpdateDownloaded == downloaded) return;
    _desktopAutoUpdateDownloaded = downloaded;
    if (!downloaded) return;

    // A new build got downloaded, count it as an update attempt, so failures in extraction, validation & installation count too.
    final count = Configuration.instance.desktopAutoUpdateAttemptBuildNumber == availableBuildNumber ? (Configuration.instance.desktopAutoUpdateAttemptCount + 1) : 1;
    _desktopAutoUpdateSetAttempt(availableBuildNumber, count);
  }

  void _desktopAutoUpdaterInitialize() {
    // Development builds must not be replaced
    if (!kReleaseMode) return;
    if (!(Platform.isLinux || Platform.isMacOS || Platform.isWindows)) return;
    final buildNumber = PlatformUtils.instance.buildNumber;
    if (buildNumber == null) return;
    try {
      desktopAutoUpdater = AppUpdater(
        configuration: AppUpdaterConfiguration(
          appcastUrl: '$kDesktopAutoUpdaterAppcastUrl/${Abi.current().toAppcastFileName()}?raw=true',
          publicKey: kDesktopAutoUpdaterPublicKey,
          buildNumber: buildNumber,
          directory: path.join(Configuration.instance.directory.path, kDesktopAutoUpdaterDirectoryName),
        ),
      );
      desktopAutoUpdater?.downloadProgress.addListener(_desktopAutoUpdateDownloadProgressListener);
    } catch (exception, stacktrace) {
      debugPrint(exception.toString());
      debugPrint(stacktrace.toString());
    }
  }

  bool _desktopAutoUpdateDownloaded = false;
}
