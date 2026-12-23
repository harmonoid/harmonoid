import 'dart:io';

import 'package:adaptive_layouts/adaptive_layouts.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_displaymode/flutter_displaymode.dart';
import 'package:material_ui/material_ui.dart' hide Intent;
import 'package:flutter/services.dart';
import 'package:identity/identity.dart';
import 'package:media_kit/media_kit.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:harmonoid/core/configuration/configuration.dart';
import 'package:harmonoid/core/configuration/database/constants.dart';
import 'package:harmonoid/core/filesystem_media_library.dart';
import 'package:harmonoid/core/intent.dart';
import 'package:harmonoid/core/media_player/media_player.dart';
import 'package:harmonoid/extensions/string.dart';
import 'package:harmonoid/localization/localization.dart';
import 'package:harmonoid/state/in_app_review_notifier.dart';
import 'package:harmonoid/state/lyrics/lyrics_notifier.dart';
import 'package:harmonoid/state/splash_config_notifier.dart';
import 'package:harmonoid/features/now_playing/state/now_playing_color_palette_notifier.dart';
import 'package:harmonoid/features/now_playing/state/now_playing_visuals_notifier.dart';
import 'package:harmonoid/state/theme/theme_notifier.dart';
import 'package:harmonoid/features/app/exception.dart';
import 'package:harmonoid/features/app/harmonoid.dart';
import 'package:harmonoid/features/app/splash.dart';
import 'package:harmonoid/utils/android_storage_controller.dart';
import 'package:harmonoid/utils/constants.dart';
import 'package:harmonoid/utils/darwin_storage_controller.dart';
import 'package:harmonoid/utils/platform_utils.dart';
import 'package:harmonoid/utils/window_lifecycle.dart';

Future<void> main(List<String> args) async {
  final processStartTime = DateTime.now();

  debugPrint = debugPrintSynchronously;

  WidgetsFlutterBinding.ensureInitialized();
  PaintingBinding.instance.imageCache.maximumSize = 1000;
  PaintingBinding.instance.imageCache.maximumSizeBytes = 128 * 1024 * 1024;

  try {
    if (Platform.isAndroid) {
      try {
        await FlutterDisplayMode.setHighRefreshRate();
      } catch (exception, stacktrace) {
        debugPrint(exception.toString());
        debugPrint(stacktrace.toString());
      }

      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge, overlays: SystemUiOverlay.values);
      await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
      await AndroidStorageController.ensureInitialized();
      if (AndroidStorageController.instance.version >= 33) {
        if (await Permission.audio.isDenied || await Permission.audio.isPermanentlyDenied) {
          final state = await Permission.audio.request();
          if (!state.isGranted) {
            await SystemNavigator.pop();
            return;
          }
        }
      } else {
        if (await Permission.storage.isDenied || await Permission.storage.isPermanentlyDenied) {
          final state = await Permission.storage.request();
          if (!state.isGranted) {
            await SystemNavigator.pop();
            return;
          }
        }
      }
    }
    if (Platform.isIOS) {
      await SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.edgeToEdge,
        overlays: SystemUiOverlay.values,
      );
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    }
    if (Platform.isMacOS) {
      try {
        await FilePicker.skipEntitlementsChecks();
      } catch (exception, stacktrace) {
        debugPrint(exception.toString());
        debugPrint(stacktrace.toString());
      }
    }
    if (Platform.isLinux || Platform.isMacOS || Platform.isWindows) {
      await WindowPlus.ensureInitialized(
        application: kApplication,
        enableEventStreams: false,
      );
      await WindowPlus.instance.setMinimumSize(const Size(1024.0, 600.0));
      WindowLifecycle.ensureInitialized();
      runApp(const SplashApp());
    }
    await PlatformUtils.ensureInitialized();
    await Configuration.ensureInitialized();
    await IdentityNotifier.ensureInitialized(
      getItem: (key) => Configuration.instance.db.getString(key),
      setItem: (key, value) => Configuration.instance.db.setValue(key, kTypeString, stringValue: value),
      removeItem: (key) => Configuration.instance.db.remove(key),
      identifier: Configuration.instance.identifier,
      version: PlatformUtils.instance.version,
    );
    await SubscriptionNotifier.ensureInitialized();
    await TrialNotifier.ensureInitialized();

    if (Platform.isMacOS || Platform.isIOS) {
      await DarwinStorageController.ensureInitialized(directories: Configuration.instance.mediaLibraryDirectories);
    }

    MediaKit.ensureInitialized(libmpv: Configuration.instance.mpvPath.nullIfBlank());
    await Localization.ensureInitialized(localization: Configuration.instance.localization);
    await FileSystemMediaLibrary.ensureInitialized(
      cache: Configuration.instance.directory,
      directories: Configuration.instance.mediaLibraryDirectories,
      albumSortType: Configuration.instance.mediaLibraryAlbumSortType,
      artistSortType: Configuration.instance.mediaLibraryArtistSortType,
      genreSortType: Configuration.instance.mediaLibraryGenreSortType,
      trackSortType: Configuration.instance.mediaLibraryTrackSortType,
      albumSortAscending: Configuration.instance.mediaLibraryAlbumSortAscending,
      artistSortAscending: Configuration.instance.mediaLibraryArtistSortAscending,
      genreSortAscending: Configuration.instance.mediaLibraryGenreSortAscending,
      trackSortAscending: Configuration.instance.mediaLibraryTrackSortAscending,
      minimumFileSize: Configuration.instance.mediaLibraryMinimumFileSize,
      albumGroupingParameters: Configuration.instance.mediaLibraryAlbumGroupingParameters,
      hideSecondaryArtists: Configuration.instance.mediaLibraryHideSecondaryArtists,
    );
    await MediaPlayer.ensureInitialized();
    await Intent.ensureInitialized(args: args);
    await ThemeNotifier.ensureInitialized(
      themeMode: Configuration.instance.themeMode,
      accentColor: Configuration.instance.themeAccentColor,
      materialStandard: Configuration.instance.themeMaterialStandard,
      systemColorScheme: Configuration.instance.themeSystemColorScheme,
      animationDuration: Configuration.instance.themeAnimationDuration,
    );
    await LyricsNotifier.ensureInitialized();
    await InAppReviewNotifier.ensureInitialized();
    await NowPlayingVisualsNotifier.ensureInitialized();
    await NowPlayingColorPaletteNotifier.ensureInitialized();
    if ((Platform.isLinux || Platform.isMacOS || Platform.isWindows) && SplashConfigNotifier.instance.hasImage) {
      final delay = Duration(milliseconds: SplashConfigNotifier.instance.config?.delay ?? 0);
      final elapsed = DateTime.now().difference(processStartTime);
      if (elapsed < delay) await Future.delayed(delay - elapsed);
    }
    runApp(const HarmonoidApp());
  } catch (exception, stacktrace) {
    debugPrint(exception.toString());
    debugPrint(stacktrace.toString());
    runApp(ExceptionApp(exception: exception, stacktrace: stacktrace));
  }
}
