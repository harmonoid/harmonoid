import 'dart:io';
import 'package:adaptive_layouts/adaptive_layouts.dart';
import 'package:collection/collection.dart';
import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:connections/connections.dart';
import 'package:discord_social_sdk/discord_social_sdk.dart';
import 'package:media_library/media_library.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart' as path;
import 'package:safe_local_storage/safe_local_storage.dart';
import 'package:uuid/uuid.dart';
import 'package:win32/win32.dart';

import 'package:harmonoid/core/configuration/database/constants.dart';
import 'package:harmonoid/core/configuration/database/database.dart';
import 'package:harmonoid/localization/localization_data.dart';
import 'package:harmonoid/localization/localization.dart';
import 'package:harmonoid/mappers/media_player_state.dart';
import 'package:harmonoid/localization/models/language.dart';
import 'package:harmonoid/features/media_library/models/media_library_tab.dart';
import 'package:harmonoid/features/media_library/tracks/models/track_view_type.dart';
import 'package:harmonoid/core/media_player/models/media_player_state.dart';
import 'package:harmonoid/core/media_player/models/playback_state.dart';
import 'package:harmonoid/routing/utils/constants.dart';
import 'package:harmonoid/state/theme/models/theme_accent_color.dart';
import 'package:harmonoid/state/theme/theme_notifier.dart';
import 'package:harmonoid/utils/android_storage_controller.dart';
import 'package:harmonoid/utils/darwin_storage_controller.dart';
import 'package:harmonoid/utils/platform_utils.dart';

part 'configuration.g.dart';

/// {@template configuration}
///
/// Configuration
/// -------------
/// Implementation to retrieve & save persistent configuration & settings.
///
/// {@endtemplate}
class Configuration extends ConfigurationBase {
  /// Name of the cache directory created inside [getDefaultDirectory], [getLegacyDefaultDirectory] or `HARMONOID_CACHE_DIRECTORY`.
  static const kCacheDirectoryName = '.Harmonoid';

  /// Singleton instance.
  static late final Configuration instance;

  /// Whether the [instance] is initialized.
  static bool initialized = false;

  /// {@macro configuration}
  Configuration._(Directory directory) : super(directory: directory, db: Database(directory));

  /// Initializes the [instance].
  static Future<void> ensureInitialized() async {
    if (initialized) return;
    initialized = true;

    final directory = await getCacheDirectory();
    if (!await directory.exists_()) {
      await directory.create_();
    }
    instance = Configuration._(directory);
    await instance.refresh();
  }

  static Future<Directory> getCacheDirectory() async {
    if (Platform.environment['HARMONOID_CACHE_DIRECTORY'] == null) {
      // Default directory.
      final defaultDirectory = Directory(path.join(await getDefaultDirectory(), Configuration.kCacheDirectoryName));
      final legacyDefaultDirectory = Directory(path.join(await getLegacyDefaultDirectory(), Configuration.kCacheDirectoryName));
      return await legacyDefaultDirectory.exists_() ? legacyDefaultDirectory : defaultDirectory;
    } else {
      // HARMONOID_CACHE_DIRECTORY
      return Directory(Platform.environment['HARMONOID_CACHE_DIRECTORY']!);
    }
  }

  /// Refreshes the loaded values.
  Future<void> refresh() async {
    // Insert default values if any key is absent.
    final defaults = await getDefaults();
    for (final entry in defaults.entries) {
      final key = entry.key;
      final value = entry.value;
      if (value is bool) {
        await db.setValueIfAbsent(key, kTypeBoolean, booleanValue: value);
      } else if (value is int) {
        await db.setValueIfAbsent(key, kTypeInteger, integerValue: value);
      } else if (value is double) {
        await db.setValueIfAbsent(key, kTypeDouble, doubleValue: value);
      } else if (value is String) {
        await db.setValueIfAbsent(key, kTypeString, stringValue: value);
      } else {
        await db.setValueIfAbsent(key, kTypeJson, jsonValue: value);
      }
    }

    _desktopAutoUpdate = await read<bool, bool>(kKeyDesktopAutoUpdate, defaults);
    _desktopAutoUpdateAttemptBuildNumber = await read<int, int>(kKeyDesktopAutoUpdateAttemptBuildNumber, defaults);
    _desktopAutoUpdateAttemptCount = await read<int, int>(kKeyDesktopAutoUpdateAttemptCount, defaults);
    _desktopMediaLibraryFoldersScreenColumnWidths = await read<dynamic, List<double>>(kKeyDesktopMediaLibraryFoldersScreenColumnWidths, defaults, (value) => List<double>.from(value));
    _desktopMediaLibraryTracksScreenColumnWidths = await read<dynamic, List<double>>(kKeyDesktopMediaLibraryTracksScreenColumnWidths, defaults, (value) => List<double>.from(value));
    _desktopNowPlayingBarColorPalette = await read<bool, bool>(kKeyDesktopNowPlayingBarColorPalette, defaults);
    _desktopNowPlayingCarousel = await read<int, int>(kKeyDesktopNowPlayingCarousel, defaults);
    _desktopNowPlayingLyrics = await read<bool, bool>(kKeyDesktopNowPlayingLyrics, defaults);
    _desktopNowPlayingLyricsGateDismissCount = await read<int, int>(kKeyDesktopNowPlayingLyricsGateDismissCount, defaults);
    _discordTokens = await read<dynamic, DiscordTokens>(kKeyDiscordTokens, defaults, (value) => DiscordTokens.fromJson(value));
    _discordUsername = await read<String, String>(kKeyDiscordUsername, defaults);
    _identifier = await read<String, String>(kKeyIdentifier, defaults);
    _lastfmSession = await read<dynamic, Session>(kKeyLastfmSession, defaults, (value) => Session.fromJson(value));
    _listenbrainzSession = await read<dynamic, ListenBrainzSession>(kKeyListenbrainzSession, defaults, (value) => ListenBrainzSession.fromJson(value));
    _localization = await read<dynamic, LocalizationData>(kKeyLocalization, defaults, (value) => LocalizationData.fromJson(value));
    _lrcFromDirectory = await read<bool, bool>(kKeyLrcFromDirectory, defaults);
    _lyricsTranslationLanguage = await read<dynamic, Language>(kKeyLyricsTranslationLanguage, defaults, (value) => Language.fromJson(value));
    _lyricsViewBorderColor = await read<int, Color>(kKeyLyricsViewBorderColor, defaults, (value) => Color(value));
    _lyricsViewColor = await read<int, Color>(kKeyLyricsViewColor, defaults, (value) => Color(value));
    _lyricsViewFocusedFontSize = await read<double, double>(kKeyLyricsViewFocusedFontSize, defaults);
    _lyricsViewFocusedLineHeight = await read<double, double>(kKeyLyricsViewFocusedLineHeight, defaults);
    _lyricsViewFontFamily = await read<String, String>(kKeyLyricsViewFontFamily, defaults);
    _lyricsViewTextAlign = await read<int, TextAlign>(kKeyLyricsViewTextAlign, defaults, (value) => TextAlign.values[value]);
    _lyricsViewUnfocusedFontSize = await read<double, double>(kKeyLyricsViewUnfocusedFontSize, defaults);
    _lyricsViewUnfocusedLineHeight = await read<double, double>(kKeyLyricsViewUnfocusedLineHeight, defaults);
    _mediaLibraryAddPlaylistToNowPlaying = await read<bool, bool>(kKeyMediaLibraryAddPlaylistToNowPlaying, defaults);
    _mediaLibraryAlbumGroupingParameters = await read<dynamic, Set<AlbumGroupingParameter>>(kKeyMediaLibraryAlbumGroupingParameters, defaults, (value) => value.map<AlbumGroupingParameter>((e) => AlbumGroupingParameter.values[e]).toSet());
    _mediaLibraryAlbumSortAscending = await read<bool, bool>(kKeyMediaLibraryAlbumSortAscending, defaults);
    _mediaLibraryAlbumSortType = await read<int, AlbumSortType>(kKeyMediaLibraryAlbumSortType, defaults, (value) => AlbumSortType.values[value]);
    _mediaLibraryArtistImages = await read<bool, bool>(kKeyMediaLibraryArtistImages, defaults);
    _mediaLibraryArtistSortAscending = await read<bool, bool>(kKeyMediaLibraryArtistSortAscending, defaults);
    _mediaLibraryArtistSortType = await read<int, ArtistSortType>(kKeyMediaLibraryArtistSortType, defaults, (value) => ArtistSortType.values[value]);
    _mediaLibraryCoverFallback = await read<bool, bool>(kKeyMediaLibraryCoverFallback, defaults);
    _mediaLibraryDirectories = await read<dynamic, Set<Directory>>(kKeyMediaLibraryDirectories, defaults, (value) => value.map<Directory>((e) => Directory(e)).toSet());
    _mediaLibraryFolderFileExplorerShowHiddenFiles = await read<bool, bool>(kKeyMediaLibraryFolderFileExplorerShowHiddenFiles, defaults);
    _mediaLibraryFolderFileExplorerSortAscending = await read<bool, bool>(kKeyMediaLibraryFolderFileExplorerSortAscending, defaults);
    _mediaLibraryFolderFileExplorerSortType = await read<int, FileExplorerSortType>(kKeyMediaLibraryFolderFileExplorerSortType, defaults, (value) => FileExplorerSortType.values[value]);
    _mediaLibraryFolderFileExplorerViewType = await read<int, FileExplorerViewType>(kKeyMediaLibraryFolderFileExplorerViewType, defaults, (value) => FileExplorerViewType.values[value]);
    _mediaLibraryGenreSortAscending = await read<bool, bool>(kKeyMediaLibraryGenreSortAscending, defaults);
    _mediaLibraryGenreSortType = await read<int, GenreSortType>(kKeyMediaLibraryGenreSortType, defaults, (value) => GenreSortType.values[value]);
    _mediaLibraryHideSecondaryArtists = await read<bool, bool>(kKeyMediaLibraryHideSecondaryArtists, defaults);
    _mediaLibraryMinimumFileSize = await read<int, int>(kKeyMediaLibraryMinimumFileSize, defaults);
    _mediaLibraryPath = await read<String, String>(kKeyMediaLibraryPath, defaults);
    _mediaLibraryRefreshUponStart = await read<bool, bool>(kKeyMediaLibraryRefreshUponStart, defaults);
    _mediaLibraryTrackSortAscending = await read<bool, bool>(kKeyMediaLibraryTrackSortAscending, defaults);
    _mediaLibraryTrackSortType = await read<int, TrackSortType>(kKeyMediaLibraryTrackSortType, defaults, (value) => TrackSortType.values[value]);
    _mediaLibraryTrackViewType = await read<int, TrackViewType>(kKeyMediaLibraryTrackViewType, defaults, (value) => TrackViewType.values[value]);
    _mediaLibraryVisibleTabs = await read<dynamic, Set<MediaLibraryTab>>(kKeyMediaLibraryVisibleTabs, defaults, (value) => value.map<MediaLibraryTab>((e) => MediaLibraryTab.values[e]).toSet());
    _mediaPlayerPlaybackState = await read<dynamic, PlaybackState>(kKeyMediaPlayerPlaybackState, defaults, (value) => PlaybackState.fromJson(value));
    _metaInstallDate = await read<String, String>(kKeyMetaInstallDate, defaults);
    _metaInAppReviewSubmitted = await read<bool, bool>(kKeyMetaInAppReviewSubmitted, defaults);
    _metaLaunchCount = await read<int, int>(kKeyMetaLaunchCount, defaults);
    _mobileMediaLibraryAlbumScrollViewBuilderSpan = await read<int, int>(kKeyMobileMediaLibraryAlbumScrollViewBuilderSpan, defaults);
    _mobileMediaLibraryArtistScrollViewBuilderSpan = await read<int, int>(kKeyMobileMediaLibraryArtistScrollViewBuilderSpan, defaults);
    _mobileMediaLibraryGenreScrollViewBuilderSpan = await read<int, int>(kKeyMobileMediaLibraryGenreScrollViewBuilderSpan, defaults);
    _mobileNotificationLyricsHidden = await read<bool, bool>(kKeyMobileNotificationLyricsHidden, defaults);
    _mobileNowPlayingLyricsFtux = await read<int, int>(kKeyMobileNowPlayingLyricsFtux, defaults);
    _mobileNowPlayingRipple = await read<bool, bool>(kKeyMobileNowPlayingRipple, defaults);
    _mobileNowPlayingVolumeSlider = await read<bool, bool>(kKeyMobileNowPlayingVolumeSlider, defaults);
    _mpvOptions = await read<dynamic, Map<String, String>>(kKeyMpvOptions, defaults, (value) => Map<String, String>.from(value));
    _mpvPath = await read<String, String>(kKeyMpvPath, defaults);
    _notificationLyrics = await read<bool, bool>(kKeyNotificationLyrics, defaults);
    _nowPlayingAudioFormat = await read<bool, bool>(kKeyNowPlayingAudioFormat, defaults);
    _nowPlayingDisplayUponPlay = await read<bool, bool>(kKeyNowPlayingDisplayUponPlay, defaults);
    _nowPlayingStartMixAfterEnding = await read<bool, bool>(kKeyNowPlayingStartMixAfterEnding, defaults);
    _themeAccentColor = await read<dynamic, ThemeAccentColor>(kKeyThemeAccentColor, defaults, (value) => ThemeAccentColor.fromJson(value));
    _themeAnimationDuration = await read<dynamic, AnimationDuration>(kKeyThemeAnimationDuration, defaults, (value) => AnimationDuration.fromJson(value));
    _themeMaterialStandard = await read<int, int>(kKeyThemeMaterialStandard, defaults);
    _themeMode = await read<int, ThemeMode>(kKeyThemeMode, defaults, (value) => ThemeMode.values[value]);
    _themeSystemColorScheme = await read<bool, bool>(kKeyThemeSystemColorScheme, defaults);
    _updateSkippedVersion = await read<String, String>(kKeyUpdateSkippedVersion, defaults);
    _updateWelcomedVersion = await read<String, String>(kKeyUpdateWelcomedVersion, defaults);
    _windowsTaskbarProgress = await read<bool, bool>(kKeyWindowsTaskbarProgress, defaults);
  }

  /// Disposes the [instance]. Releases allocated resources back to the system.
  Future<void> dispose() async {
    await db.close();
  }

  Future<O> read<I, O>(String key, Map<String, dynamic> defaults, [O Function(I)? map]) async {
    if (I == O) {
      map ??= (value) => value as O;
    } else if (map == null) {
      throw ArgumentError();
    }
    try {
      final I i = await switch (I) {
        const (bool) => db.getBoolean(key),
        const (int) => db.getInteger(key),
        const (double) => await db.getDouble(key),
        const (String) => await db.getString(key),
        _ => await db.getJson(key),
      };
      return map(i);
    } catch (exception, stacktrace) {
      debugPrint(exception.toString());
      debugPrint(stacktrace.toString());
      return defaults[key];
    }
  }
}

/// Returns the default localization.
Future<LocalizationData> getDefaultLocalization() async {
  try {
    final values = await Localization.instance.values;

    final locale = PlatformDispatcher.instance.locale;
    final languageCode = locale.languageCode.toLowerCase();
    final countryCode = locale.countryCode?.toUpperCase();

    LocalizationData? match;

    match ??= values.firstWhereOrNull((e) => e.code == '${languageCode}_$countryCode');
    match ??= values.firstWhereOrNull((e) => e.code.split('_').first == languageCode);

    return match!;
  } catch (exception, stacktrace) {
    debugPrint(exception.toString());
    debugPrint(stacktrace.toString());
    return const LocalizationData(code: 'en_US', name: 'English', country: 'United States');
  }
}

/// Returns the default lyrics translation language.
Future<Language> getDefaultLyricsTranslationLanguage() {
  return getDefaultLocalization().then((value) => Language(code: value.code.split('_').first, name: value.name));
}

/// Returns the default directory to save the application data.
Future<String> getDefaultDirectory() async {
  if (Platform.isAndroid) {
    final result = await AndroidStorageController.instance.getCacheDirectory();
    return path.normalize(result.path);
  } else if (Platform.isIOS) {
    final result = await path.getApplicationSupportDirectory();
    return path.normalize(result.path);
  } else if (Platform.isLinux) {
    String? value;

    try {
      final result = Platform.environment['XDG_CONFIG_HOME'];
      if (result != null) {
        value ??= path.normalize(result);
      }
    } catch (exception, stacktrace) {
      debugPrint(exception.toString());
      debugPrint(stacktrace.toString());
    }

    try {
      final result = Platform.environment['HOME'];
      if (result != null) {
        value ??= path.normalize(result);
      }
    } catch (exception, stacktrace) {
      debugPrint(exception.toString());
      debugPrint(stacktrace.toString());
    }

    return value!;
  } else if (Platform.isMacOS) {
    final result = await path.getApplicationSupportDirectory();
    return path.normalize(result.path);
  } else if (Platform.isWindows) {
    String? value;

    try {
      value ??= _win32GetKnownFolderPath(FOLDERID_LocalAppData);
    } catch (exception, stacktrace) {
      debugPrint(exception.toString());
      debugPrint(stacktrace.toString());
    }

    try {
      final result = Platform.environment['USERPROFILE'];
      if (result != null) {
        value ??= path.normalize(result);
      }
    } catch (exception, stacktrace) {
      debugPrint(exception.toString());
      debugPrint(stacktrace.toString());
    }

    return value!;
  }
  throw UnsupportedError('Unsupported platform: ${Platform.operatingSystem}');
}

/// Returns the legacy default directory to save the application data.
Future<String> getLegacyDefaultDirectory() async {
  if (Platform.isAndroid) {
    final result = await AndroidStorageController.instance.getCacheDirectory();
    return path.normalize(result.path);
  } else if (Platform.isIOS) {
    final result = await path.getApplicationSupportDirectory();
    return path.normalize(result.path);
  } else if (Platform.isLinux) {
    final result = Platform.environment['HOME'];
    return path.normalize(result!);
  } else if (Platform.isMacOS) {
    final result = await path.getApplicationSupportDirectory();
    return path.normalize(result.path);
  } else if (Platform.isWindows) {
    String? value;

    try {
      value ??= _win32GetKnownFolderPath(FOLDERID_Profile);
    } catch (exception, stacktrace) {
      debugPrint(exception.toString());
      debugPrint(stacktrace.toString());
    }

    try {
      final result = Platform.environment['USERPROFILE'];
      if (result != null) {
        value ??= path.normalize(result);
      }
    } catch (exception, stacktrace) {
      debugPrint(exception.toString());
      debugPrint(stacktrace.toString());
    }

    return value!;
  }
  throw UnsupportedError('Unsupported platform: ${Platform.operatingSystem}');
}

/// Returns the default directories to scan the media files.
Future<List<String>> getDefaultMediaLibraryDirectories() async {
  if (Platform.isAndroid) {
    final result = await AndroidStorageController.instance.getDefaultMediaLibraryDirectory();
    return [path.normalize(result.path)];
  } else if (Platform.isIOS) {
    // I just don't want to deal with this bullshit right now. iOS doesn't have a default music directory anyway.
    // https://stackoverflow.com/a/47864262
    return [];
  } else if (Platform.isLinux) {
    String? value;

    try {
      final result = await Process.run('xdg-user-dir', ['MUSIC']);
      if (result.exitCode == 0) {
        value ??= path.normalize(result.stdout.toString().trim());
      }
    } catch (exception, stacktrace) {
      debugPrint(exception.toString());
      debugPrint(stacktrace.toString());
    }

    try {
      final result = Platform.environment['XDG_MUSIC_DIR'];
      if (result != null) {
        value ??= path.normalize(result);
      }
    } catch (exception, stacktrace) {
      debugPrint(exception.toString());
      debugPrint(stacktrace.toString());
    }

    try {
      final result = Platform.environment['HOME'];
      if (result != null) {
        value ??= path.join(path.normalize(result), 'Music');
      }
    } catch (exception, stacktrace) {
      debugPrint(exception.toString());
      debugPrint(stacktrace.toString());
    }
    return [value!];
  } else if (Platform.isMacOS) {
    final result = await DarwinStorageController.instance.getDefaultMediaLibraryDirectory();
    return [if (result != null) result.path];
  } else if (Platform.isWindows) {
    String? value;

    try {
      value ??= _win32GetKnownFolderPath(FOLDERID_Music);
    } catch (exception, stacktrace) {
      debugPrint(exception.toString());
      debugPrint(stacktrace.toString());
    }

    try {
      final result = Platform.environment['USERPROFILE'];
      if (result != null) {
        value ??= path.join(path.normalize(result), 'Music');
      }
    } catch (exception, stacktrace) {
      debugPrint(exception.toString());
      debugPrint(stacktrace.toString());
    }

    return [value!];
  }
  throw UnsupportedError('Unsupported platform: ${Platform.operatingSystem}');
}

String _win32GetKnownFolderPath(GUID folderID) {
  return using((arena) {
    final result = SHGetKnownFolderPath(
      folderID.toNative(allocator: arena),
      KF_FLAG_DEFAULT,
      null,
    );
    try {
      return path.normalize(result.toDartString());
    } finally {
      CoTaskMemFree(result);
    }
  });
}

extension on Set<AlbumGroupingParameter> {
  List<int> toJson() => map((e) => e.index).toList();
}

extension on Set<Directory> {
  List<String> toJson() => map((e) => e.path).toList();
}

extension on Set<MediaLibraryTab> {
  List<int> toJson() => map((e) => e.index).toList();
}
