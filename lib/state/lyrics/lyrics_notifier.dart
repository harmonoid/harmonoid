// ignore_for_file: unnecessary_null_comparison

import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:collection/collection.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:identity/identity.dart';
import 'package:lrc/lrc.dart';
import 'package:media_library/media_library.dart' hide FileSystemMediaLibrary;
import 'package:path/path.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:safe_local_storage/safe_local_storage.dart';
import 'package:synchronized/synchronized.dart';

import 'package:harmonoid/core/configuration/configuration.dart';
import 'package:harmonoid/core/filesystem_media_library.dart';
import 'package:harmonoid/core/media_player/media_player.dart';
import 'package:harmonoid/core/media_player/models/playable.dart';
import 'package:harmonoid/localization/localization.dart';
import 'package:harmonoid/localization/models/language.dart';
import 'package:harmonoid/mappers/lyrics_key.dart';
import 'package:harmonoid/mappers/playable.dart';
import 'package:harmonoid/mappers/track.dart';
import 'package:harmonoid/routing/router.dart';
import 'package:harmonoid/state/lyrics/api/lyrics_get.dart';
import 'package:harmonoid/state/lyrics/api/lyrics_translation_get.dart';
import 'package:harmonoid/state/lyrics/database/database.dart';
import 'package:harmonoid/state/lyrics/models/lyric.dart';
import 'package:harmonoid/state/lyrics/models/lyrics.dart';
import 'package:harmonoid/state/remote_config/models/remote_config_key.dart';
import 'package:harmonoid/state/remote_config/models/remote_config_value.dart';
import 'package:harmonoid/state/remote_config/remote_config_provider.dart';
import 'package:harmonoid/utils/android_storage_controller.dart';

/// {@template lyrics_notifier}
///
/// LyricsNotifier
/// --------------
/// Implementation to retrieve & display lyrics for currently playing [Playable].
///
/// {@endtemplate}
class LyricsNotifier extends ChangeNotifier {
  static const _kNotificationId = 0;
  static const _kNotificationChannelName = 'Lyrics';
  static const _kNotificationChannelId = 'com.alexmercerind.harmonoid.lyrics';
  static const _kNotificationCategoryId = 'com.alexmercerind.harmonoid.lyrics.category';
  static const _kNotificationHideActionId = 'com.alexmercerind.harmonoid.lyrics.hide';
  static const _kDesktopGateDismissCountToCache = 2;

  /// Singleton instance.
  static final LyricsNotifier instance = LyricsNotifier._();

  /// Whether the [LyricsNotifier] is initialized.
  static bool initialized = false;

  /// {@macro lyrics_notifier}
  LyricsNotifier._() : _mediaPlayer = MediaPlayer.instance, db = LyricsDatabase(Configuration.instance.directory) {
    Listenable.merge([_mediaPlayer, _mediaPlayer.position]).addListener(
      () => _lock.synchronized(() async {
        if (_mediaPlayer.state.playables.isEmpty) return;

        final state = _mediaPlayer.state;
        final current = _mediaPlayer.current;
        final currentDuration = state.duration;
        final currentPosition = _mediaPlayer.position.value;

        if (current != _current && currentDuration != _currentDuration && currentDuration > Duration.zero && currentPosition > Duration.zero) {
          index = 0;
          _timestampsAndIndexes.clear();
          notifyListeners();

          // --------------------------------------------------
          await _cancelNotification();
          await Configuration.instance.set(mobileNotificationLyricsHidden: false);
          // --------------------------------------------------

          _current = current;
          _currentDuration = currentDuration;

          // Refresh trial token if needed.
          await trialNotifier?.refreshTrialTokenIfNeeded();

          await _fetchTrackSettings();
          await _fetchLyrics();
          await _fetchLyricsTranslation();

          _buildTimestampsAndIndexes();
        }

        int? currentTime = _timestampsAndIndexes.lastKeyBefore(_mediaPlayer.position.value.inMilliseconds + 1);
        int? currentIndex = _timestampsAndIndexes[currentTime];

        if (currentIndex != null) {
          // --------------------------------------------------
          if ((currentIndex - index).abs() > 1 || state.completed) {
            await _cancelNotification();
          }
          // --------------------------------------------------

          if (currentIndex != index) {
            index = currentIndex;
            notifyListeners();
            // --------------------------------------------------
            final hasLyricsAccess = hasValidSubscriptionOrTrial(
              subscriptionNotifier?.state ?? const SubscriptionNone(),
              trialNotifier?.trialTokenValid ?? false,
            );
            if (hasLyricsAccess) {
              await _displayNotification(index);
            } else {
              await _cancelNotification();
            }
            // --------------------------------------------------
          }
        }
      }),
    );
    unawaited(_fetchTranslationLanguages());
    unawaited(_fetchDesktopLyricsGateVersion());
  }

  /// Initializes the [instance].
  static Future<void> ensureInitialized() async {
    if (initialized) return;
    initialized = true;
    await instance.initializeNotification();
  }

  /// Index.
  int index = 0;

  /// Whether the lyrics are loading.
  bool lyricsLoading = false;

  /// Lyrics.
  Lyrics lyrics = <Lyric>[];

  /// Whether the translations are loading.
  bool translationLoading = false;

  /// Translation.
  Lyrics translation = <Lyric>[];

  /// Translation languages.
  List<Language> translationLanguages = <Language>[];

  /// Translation language (global).
  Language translationLanguageGlobal = Configuration.instance.lyricsTranslationLanguage;

  /// Translation language (track-specific).
  Language? translationLanguageTrack;

  /// Translation language.
  Language get translationLanguage => translationLanguageTrack ?? translationLanguageGlobal;

  /// Whether lyrics are shown on the desktop now playing screen (global).
  bool desktopNowPlayingLyricsGlobal = Configuration.instance.desktopNowPlayingLyrics;

  /// Whether lyrics are shown on the desktop now playing screen (track-specific);
  bool? desktopNowPlayingLyricsTrack;

  /// Whether lyrics are shown on the desktop now playing screen.
  bool get desktopNowPlayingLyrics => desktopNowPlayingLyricsTrack ?? desktopNowPlayingLyricsGlobal;

  /// Number of times the desktop lyrics gate has been dismissed in distinct launches.
  int desktopNowPlayingLyricsGateDismissCount = Configuration.instance.desktopNowPlayingLyricsGateDismissCount;

  /// Offset.
  Duration? offset;

  /// Database used to cache lyrics and lyrics translations.
  final LyricsDatabase db;

  /// HACK: Make LyricsNotifier DI friendly.
  /// Subscription notifier.
  SubscriptionNotifier? get subscriptionNotifier {
    final context = rootNavigatorKey.currentContext;
    if (context == null || !context.mounted) return null;
    return context.read();
  }

  /// HACK: Make LyricsNotifier DI friendly.
  /// Trial notifier.
  TrialNotifier? get trialNotifier {
    final context = rootNavigatorKey.currentContext;
    if (context == null || !context.mounted) return null;
    return context.read();
  }

  /// Sets the global translation language.
  Future<void> setTranslationLanguageGlobal(Language value) async {
    if (translationLanguageGlobal == value) return;
    translationLanguageGlobal = value;
    await _fetchLyricsTranslation();
    await Configuration.instance.set(lyricsTranslationLanguage: value);
  }

  /// Sets the track-specific translation language.
  Future<void> setTranslationLanguageTrack(Language? value) async {
    translationLanguageTrack = value;
    notifyListeners();
    await _fetchLyricsTranslation();
    await _saveTrackSettings();
  }

  /// Sets the global lyrics visibility for the desktop now playing screen.
  Future<void> setDesktopNowPlayingLyricsGlobal(bool value) async {
    if (desktopNowPlayingLyricsGlobal == value) return;
    desktopNowPlayingLyricsGlobal = value;
    notifyListeners();
    await Configuration.instance.set(desktopNowPlayingLyrics: value);
  }

  /// Sets the track-specific lyrics visibility for the desktop now playing screen.
  Future<void> setDesktopNowPlayingLyricsTrack(bool? value) async {
    desktopNowPlayingLyricsTrack = value;
    notifyListeners();
    await _saveTrackSettings();
  }

  /// Dismisses the desktop lyrics gate.
  Future<void> dismissDesktopLyricsGate() async {
    desktopNowPlayingLyricsTrack = null;
    notifyListeners();
    // Count only once per app open.
    if (!_desktopNowPlayingLyricsGateDismissCounted) {
      _desktopNowPlayingLyricsGateDismissCounted = true;
      desktopNowPlayingLyricsGateDismissCount++;
      await Configuration.instance.set(desktopNowPlayingLyricsGateDismissCount: desktopNowPlayingLyricsGateDismissCount);
    }
    if (desktopNowPlayingLyricsGateDismissCount >= _kDesktopGateDismissCountToCache) {
      // Closed 2 or more times, hide for good.
      await setDesktopNowPlayingLyricsGlobal(false);
    } else {
      // Closed 1 or fewer times, hide only for now.
      desktopNowPlayingLyricsGlobal = false;
      notifyListeners();
    }
  }

  /// Sets the track-specific offset.
  Future<void> setOffset(Duration value) async {
    offset = value == Duration.zero ? null : value;
    _buildTimestampsAndIndexes();
    notifyListeners();
    await _saveTrackSettings();
  }

  /// Whether cached lyrics are present for the specified [track].
  Future<bool> contains(Track track) async {
    return await db.containsLyrics(track.toLyricsKey()) || await _legacyLrcCacheFileForUri(track.uri).exists_();
  }

  /// Adds .LRC contents to the SQLite lyrics cache for the specified [track].
  Future<bool> add(Track track, File file) async {
    try {
      final contents = await file.readAsString_();
      if (contents == null) return false;

      final lyrics = _parseLrc(contents);
      if (lyrics == null) return false;

      await db.setLyrics(track.toLyricsKey(), lyrics);
      return true;
    } catch (exception, stacktrace) {
      debugPrint(exception.toString());
      debugPrint(stacktrace.toString());
    }
    return false;
  }

  /// Removes cached lyrics for the specified [track].
  Future<void> remove(Track track) async {
    try {
      await db.removeLyrics(track.toLyricsKey());
    } catch (exception, stacktrace) {
      debugPrint(exception.toString());
      debugPrint(stacktrace.toString());
    }
    try {
      await _legacyLrcCacheFileForUri(track.uri).delete();
    } catch (exception, stacktrace) {
      debugPrint(exception.toString());
      debugPrint(stacktrace.toString());
    }
  }

  /// Sets the index.
  void setIndex(int index) {
    this.index = index;
    notifyListeners();
  }

  /// Refreshes lyrics for currently playing [Playable].
  Future<void> refresh() async {
    await _fetchLyrics(refresh: true);
    await _fetchLyricsTranslation();
    _buildTimestampsAndIndexes();
  }

  /// Fetches the track-specific lyrics settings.
  Future<void> _fetchTrackSettings() async {
    final localCurrent = _current;
    final localCurrentDuration = _currentDuration;
    if (localCurrent == null || localCurrentDuration == null) return;

    LyricsTrackSettingsEntity? result;

    try {
      final key = localCurrent.toLyricsKey();
      result = await db.getLyricsTrackSettings(key);
    } catch (exception, stacktrace) {
      debugPrint(exception.toString());
      debugPrint(stacktrace.toString());
    }

    if (!_isCurrentGuard(localCurrent, localCurrentDuration)) return;

    final subscription = subscriptionNotifier;
    final trial = trialNotifier;
    final shouldIgnoreTrackVisibility = subscription != null && trial != null && !hasValidSubscriptionOrTrial(subscription.state, trial.trialTokenValid);
    // Ignore per-track visibility, if no lyrics access.
    desktopNowPlayingLyricsTrack = shouldIgnoreTrackVisibility ? null : result?.lyricsVisibility;

    translationLanguageTrack = switch (result?.translationLanguage) {
      null => null,
      '' => Language(code: '', name: Localization.instance.OFF),
      final code => translationLanguages.firstWhereOrNull((language) => language.code == code),
    };

    offset = switch (result?.offset) {
      null => null,
      final milliseconds => Duration(milliseconds: milliseconds),
    };

    notifyListeners();
  }

  /// Saves the track-specific lyrics settings.
  Future<void> _saveTrackSettings() async {
    final localCurrent = _current;
    if (localCurrent == null) return;

    final hasTrackSettings = desktopNowPlayingLyricsTrack != null || translationLanguageTrack != null || offset != null;

    try {
      final key = localCurrent.toLyricsKey();
      if (hasTrackSettings) {
        await db.setLyricsTrackSettings(
          key,
          lyricsVisibility: desktopNowPlayingLyricsTrack,
          translationLanguage: translationLanguageTrack?.code,
          offset: offset?.inMilliseconds,
        );
      } else {
        await db.removeLyricsTrackSettings(key);
      }
    } catch (exception, stacktrace) {
      debugPrint(exception.toString());
      debugPrint(stacktrace.toString());
    }
  }

  /// Fetches lyrics for currently playing [Playable].
  Future<void> _fetchLyrics({bool refresh = false}) async {
    final localCurrent = _current;
    final localCurrentDuration = _currentDuration;
    if (localCurrent == null || localCurrentDuration == null) return;

    if (_isCurrentGuard(localCurrent, localCurrentDuration)) {
      lyricsLoading = true;
      lyrics = [];
      notifyListeners();
    }

    Lyrics? result;

    final key = localCurrent.toLyricsKey();

    // Discard the local cache so the lookup runs fresh.
    if (refresh) {
      try {
        await db.removeLyrics(key);
      } catch (exception, stacktrace) {
        debugPrint(exception.toString());
        debugPrint(stacktrace.toString());
      }
      try {
        await _legacyLrcCacheFileForUri(localCurrent.uri).delete();
      } catch (exception, stacktrace) {
        debugPrint(exception.toString());
        debugPrint(stacktrace.toString());
      }
    }

    // 1. Drift cache.

    if (result == null) {
      debugPrint('LyricsNotifier: _fetchLyrics: Drift: ${localCurrent.uri}');
      try {
        result = await db.getLyrics(key);
      } catch (exception, stacktrace) {
        debugPrint(exception.toString());
        debugPrint(stacktrace.toString());
      }
    }

    // 2. Legacy LRC cache.

    if (result == null) {
      debugPrint('LyricsNotifier: _fetchLyrics: Legacy LRC: ${localCurrent.uri}');
      result = await _legacyReadLrcCache(localCurrent);
    }

    // 3. Tags.

    if (result == null) {
      debugPrint('LyricsNotifier: _fetchLyrics: Tags: ${localCurrent.uri}');
      try {
        final track = FileSystemMediaLibrary.instance.lookupTrack(TrackLookupKey(uri: localCurrent.uri));
        if (track != null && LrcParser.isValid(track.lyrics)) {
          result = _parseLrc(track.lyrics);
        }
      } catch (exception, stacktrace) {
        debugPrint(exception.toString());
        debugPrint(stacktrace.toString());
      }
    }

    // 4. Directory.

    if (result == null) {
      debugPrint('LyricsNotifier: _fetchLyrics: Directory: ${localCurrent.uri}');
      try {
        if (Configuration.instance.lrcFromDirectory) {
          final dir = dirname(localCurrent.uri);
          final name = basenameWithoutExtension(localCurrent.uri);
          final files = [
            File(join(dir, '$name.lrc')),
            File(join(dir, '$name.LRC')),
          ];
          for (final file in files) {
            final contents = await file.readAsString_();
            if (contents != null) result = _parseLrc(contents);
            if (result != null) break;
          }
        }
      } catch (exception, stacktrace) {
        debugPrint(exception.toString());
        debugPrint(stacktrace.toString());
      }
    }

    // 5. API.

    if (result == null) {
      debugPrint('LyricsNotifier: _fetchLyrics: API: ${localCurrent.uri}');
      try {
        final lyricsGet = LyricsGet();
        final response = await lyricsGet.call(
          localCurrent.title,
          localCurrent.subtitle.firstOrNull ?? '',
          localCurrentDuration.inMilliseconds,
        );
        if (response != null) {
          result = response;
          await db.setLyrics(key, response);
        }
      } on LyricsGetAccessException {
        await trialNotifier?.clearTrialToken();
        notifyListeners();
      } catch (exception, stacktrace) {
        debugPrint(exception.toString());
        debugPrint(stacktrace.toString());
      }
    }

    if (_isCurrentGuard(localCurrent, localCurrentDuration)) {
      lyricsLoading = false;
      lyrics = _cleanLyrics(result ?? []);
      notifyListeners();
    }
  }

  /// Fetches lyrics for currently playing [Playable].
  Future<void> _fetchLyricsTranslation() async {
    final localTranslationLanguage = translationLanguage;
    final localCurrent = _current;
    final localCurrentDuration = _currentDuration;

    if (localCurrent == null || localCurrentDuration == null) return;

    if ((lyrics.isEmpty || localTranslationLanguage.code.isEmpty || !(subscriptionNotifier?.state.hasFeature(SubscriptionFeature.lyricsTranslation) ?? false)) && _isCurrentGuard(localCurrent, localCurrentDuration)) {
      translationLoading = false;
      translation = [];
      notifyListeners();
      return;
    }

    if (_isCurrentGuard(localCurrent, localCurrentDuration)) {
      translationLoading = true;
      translation = [];
      notifyListeners();
    }

    Lyrics? result;

    final key = localCurrent.toLyricsKey().toLyricsTranslationKey(localTranslationLanguage.code);

    // 1. Drift cache.

    debugPrint('LyricsNotifier: _fetchLyricsTranslation: Drift: ${localCurrent.uri}');
    try {
      final response = await db.getLyricsTranslation(key);
      result = response?.lyrics;
    } catch (exception, stacktrace) {
      debugPrint(exception.toString());
      debugPrint(stacktrace.toString());
    }

    // 2. API.

    // NOTE: We want to hit the API even if cache already had it (to refresh).

    debugPrint('LyricsNotifier: _fetchLyricsTranslation: API: ${localCurrent.uri}');
    try {
      final lyricsTranslationGet = LyricsTranslationGet();
      final response = await lyricsTranslationGet.call(
        lyrics,
        '${localTranslationLanguage.name} (${localTranslationLanguage.code})',
        localCurrent.title,
        localCurrent.subtitle.firstOrNull ?? '',
        localCurrentDuration.inMilliseconds,
      );
      if (response != null) {
        if (response.same) {
          result = [];
          await db.setLyricsTranslation(key, response);
        } else if (response.lyrics != null && response.lyrics?.length == lyrics.length) {
          result = response.lyrics;
          await db.setLyricsTranslation(key, response);
        }
      }
    } catch (exception, stacktrace) {
      debugPrint(exception.toString());
      debugPrint(stacktrace.toString());
    }

    if (_isCurrentGuard(localCurrent, localCurrentDuration)) {
      translationLoading = false;
      translation = _cleanLyrics(result ?? []);
      notifyListeners();
    }
  }

  /// Fetches the translation languages.
  Future<void> _fetchTranslationLanguages() async {
    final response = await RemoteConfigProvider().get(RemoteConfigKey.lyricsTranslationLanguages);
    if (response is! LyricsTranslationLanguages) return;
    translationLanguages = response.value;
    notifyListeners();
  }

  /// Re-shows the paywall when the stable remote version advances.
  Future<void> _fetchDesktopLyricsGateVersion() async {
    try {
      final cached = await RemoteConfigProvider().getCached(RemoteConfigKey.desktopLyricsGateVersion);
      final response = await RemoteConfigProvider().get(RemoteConfigKey.desktopLyricsGateVersion);
      if (cached is! DesktopLyricsGateVersion || response is! DesktopLyricsGateVersion || response.value <= cached.value) return;
      // Use _kDesktopGateDismissCountToCache - 1 (instead of 0) as desktopNowPlayingLyricsGateDismissCount. So that the user has to only dismiss once.
      desktopNowPlayingLyricsGateDismissCount = _kDesktopGateDismissCountToCache - 1;
      await Configuration.instance.set(desktopNowPlayingLyricsGateDismissCount: desktopNowPlayingLyricsGateDismissCount);
      await setDesktopNowPlayingLyricsGlobal(true);
    } catch (exception, stacktrace) {
      debugPrint(exception.toString());
      debugPrint(stacktrace.toString());
    }
  }

  bool _isCurrentGuard(Playable? playable, Duration? duration, [Language? language]) {
    try {
      return playable == _mediaPlayer.current && duration == _mediaPlayer.state.duration && (language == null ? true : language == translationLanguage);
    } catch (_) {
      return false;
    }
  }

  /// Builds the timestamps & indexes from the [lyrics], applying [offset].
  void _buildTimestampsAndIndexes() {
    _timestampsAndIndexes.clear();
    for (int i = 0; i < lyrics.length; i++) {
      _timestampsAndIndexes[lyrics[i].timestamp - (offset?.inMilliseconds ?? 0)] = i;
    }
  }

  Lyrics? _parseLrc(String contents) {
    if (!LrcParser.isValid(contents)) return null;
    final lrc = LrcParser.parse(contents);
    return lrc.lyrics.map((e) => Lyric(timestamp: (lrc.offset ?? 0) + e.timestamp.inMilliseconds, text: e.lyrics.trim())).toList();
  }

  Future<Lyrics?> _legacyReadLrcCache(Playable playable) async {
    try {
      final file = _legacyLrcCacheFileForUri(playable.uri);
      final contents = await file.readAsString_();
      if (contents == null) return null;

      return _parseLrc(contents);
    } catch (exception, stacktrace) {
      debugPrint(exception.toString());
      debugPrint(stacktrace.toString());
    }
    return null;
  }

  File _legacyLrcCacheFileForUri(String uri) => File(join(Configuration.instance.directory.path, 'Lyrics', '${sha256.convert(utf8.encode(uri)).toString()}.LRC'));

  // Removes `<...>` segments holding numbers & special characters only (e.g. enhanced-LRC word timestamps like `<01:29.749>`).
  Lyrics _cleanLyrics(Lyrics lyrics) {
    final bracketed = RegExp(r'<[^<>]*>');
    final letter = RegExp(r'\p{L}', unicode: true);
    final whitespace = RegExp(r'[ \t]{2,}');
    return lyrics
        .map(
          (lyric) => lyric.copyWith(
            text: lyric.text
                .replaceAllMapped(
                  bracketed,
                  (match) {
                    final tag = match.group(0)!;
                    if (tag.length <= 2 || letter.hasMatch(tag)) return tag;
                    return '';
                  },
                )
                .replaceAll(whitespace, ' ')
                .trim(),
          ),
        )
        .toList();
  }

  // --------------------------------------------------

  /// Initializes the notification.
  Future<void> initializeNotification() async {
    if (!(Platform.isAndroid || Platform.isIOS)) return;
    if (_initializeNotificationInvoked) return;
    _initializeNotificationInvoked = true;
    final initializationSettings = InitializationSettings(
      android: const AndroidInitializationSettings('ic_stat_format_color_text'),
      iOS: DarwinInitializationSettings(
        requestCriticalPermission: false,
        requestProvisionalPermission: false,
        requestAlertPermission: false,
        requestSoundPermission: false,
        requestBadgePermission: false,
        defaultPresentSound: false,
        defaultPresentBadge: false,
        notificationCategories: [
          DarwinNotificationCategory(
            _kNotificationCategoryId,
            actions: [
              DarwinNotificationAction.plain(
                _kNotificationHideActionId,
                Localization.instance.HIDE,
              ),
            ],
          ),
        ],
      ),
    );
    await FlutterLocalNotificationsPlugin().initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: _onDidReceiveNotificationResponse,
      onDidReceiveBackgroundNotificationResponse: _onDidReceiveNotificationResponse,
    );
  }

  /// Displays the notification.
  Future<void> _displayNotification(int index) async {
    const diff = 2;
    final from = max(0, index - diff);
    final to = min(lyrics.length - 1, index + diff);
    return _ensureNotification(() {
      FlutterLocalNotificationsPlugin().show(
        id: _kNotificationId,
        title: _current?.title,
        body: lyrics[index].text,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _kNotificationChannelId,
            _kNotificationChannelName,
            silent: true,
            showWhen: false,
            playSound: false,
            enableLights: false,
            priority: Priority.high,
            importance: Importance.max,
            visibility: NotificationVisibility.public,
            category: AndroidNotificationCategory.message,
            styleInformation: BigTextStyleInformation(
              [
                for (int i = from; i <= to; i++)
                  if (i == index) '<br><b>${lyrics[i].text}</b><br>' else lyrics[i].text,
              ].join('<br>'),
              contentTitle: '<h1>${_current?.title}</h1>',
              htmlFormatTitle: true,
              htmlFormatContent: true,
              htmlFormatBigText: true,
              htmlFormatSummaryText: true,
              htmlFormatContentTitle: true,
            ),
            actions: [
              AndroidNotificationAction(
                _kNotificationHideActionId,
                Localization.instance.HIDE,
                cancelNotification: true,
              ),
            ],
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: false,
            presentBanner: false,
            presentList: true,
            presentSound: false,
            presentBadge: false,
            threadIdentifier: _kNotificationChannelId,
            categoryIdentifier: _kNotificationCategoryId,
            interruptionLevel: InterruptionLevel.passive,
          ),
        ),
      );
    });
  }

  /// Cancels the notification.
  Future<void> _cancelNotification() async {
    return _ensureNotification(() {
      FlutterLocalNotificationsPlugin().cancel(id: _kNotificationId);
    });
  }

  /// Invokes the [callback] if the notification can be handled.
  Future<void> _ensureNotification(void Function() callback) async {
    if (!(Platform.isAndroid || Platform.isIOS)) return;
    if (Platform.isAndroid && !(AndroidStorageController.instance.version < 33 || await Permission.notification.isGranted)) return;
    if (Platform.isIOS && !(await Permission.notification.isGranted)) return;
    if (!_initializeNotificationInvoked) return;
    if (!Configuration.instance.notificationLyrics) return;
    if (await _isNotificationHidden()) return;
    callback.call();
  }

  Future<bool> _isNotificationHidden() {
    return Configuration.instance.read<bool, bool>(kKeyMobileNotificationLyricsHidden, {kKeyMobileNotificationLyricsHidden: false});
  }

  bool _initializeNotificationInvoked = false;

  // --------------------------------------------------

  final MediaPlayer _mediaPlayer;

  Playable? _current;
  Duration? _currentDuration;
  bool _desktopNowPlayingLyricsGateDismissCounted = false;
  final SplayTreeMap<int, int> _timestampsAndIndexes = SplayTreeMap<int, int>();
  final Lock _lock = Lock();
}

@pragma('vm:entry-point')
void _onDidReceiveNotificationResponse(NotificationResponse notificationResponse) async {
  if (notificationResponse.actionId == LyricsNotifier._kNotificationHideActionId) {
    if (Platform.isAndroid) await AndroidStorageController.ensureInitialized();
    await Configuration.ensureInitialized();
    await Configuration.instance.set(mobileNotificationLyricsHidden: true);
  }
}
