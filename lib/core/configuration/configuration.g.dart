// AUTO GENERATED FILE, DO NOT EDIT.

part of 'configuration.dart';

class ConfigurationBase {

  final Directory directory;
  final Database db;

  static bool get isMobile => Platform.isAndroid || Platform.isIOS;
  static bool get isDesktop => Platform.isLinux || Platform.isMacOS || Platform.isWindows;

  ConfigurationBase({required this.directory, required this.db});

  bool get desktopAutoUpdate => _desktopAutoUpdate!;
  int get desktopAutoUpdateAttemptBuildNumber => _desktopAutoUpdateAttemptBuildNumber!;
  int get desktopAutoUpdateAttemptCount => _desktopAutoUpdateAttemptCount!;
  List<double> get desktopMediaLibraryFoldersScreenColumnWidths => _desktopMediaLibraryFoldersScreenColumnWidths!;
  List<double> get desktopMediaLibraryTracksScreenColumnWidths => _desktopMediaLibraryTracksScreenColumnWidths!;
  bool get desktopNowPlayingBarColorPalette => _desktopNowPlayingBarColorPalette!;
  int get desktopNowPlayingCarousel => _desktopNowPlayingCarousel!;
  bool get desktopNowPlayingLyrics => _desktopNowPlayingLyrics!;
  int get desktopNowPlayingLyricsGateDismissCount => _desktopNowPlayingLyricsGateDismissCount!;
  DiscordTokens get discordTokens => _discordTokens!;
  String get discordUsername => _discordUsername!;
  String get identifier => _identifier!;
  Session get lastfmSession => _lastfmSession!;
  ListenBrainzSession get listenbrainzSession => _listenbrainzSession!;
  LocalizationData get localization => _localization!;
  bool get lrcFromDirectory => _lrcFromDirectory!;
  Language get lyricsTranslationLanguage => _lyricsTranslationLanguage!;
  Color get lyricsViewBorderColor => _lyricsViewBorderColor!;
  Color get lyricsViewColor => _lyricsViewColor!;
  double get lyricsViewFocusedFontSize => _lyricsViewFocusedFontSize!;
  double get lyricsViewFocusedLineHeight => _lyricsViewFocusedLineHeight!;
  String get lyricsViewFontFamily => _lyricsViewFontFamily!;
  TextAlign get lyricsViewTextAlign => _lyricsViewTextAlign!;
  double get lyricsViewUnfocusedFontSize => _lyricsViewUnfocusedFontSize!;
  double get lyricsViewUnfocusedLineHeight => _lyricsViewUnfocusedLineHeight!;
  bool get mediaLibraryAddPlaylistToNowPlaying => _mediaLibraryAddPlaylistToNowPlaying!;
  Set<AlbumGroupingParameter> get mediaLibraryAlbumGroupingParameters => _mediaLibraryAlbumGroupingParameters!;
  bool get mediaLibraryAlbumSortAscending => _mediaLibraryAlbumSortAscending!;
  AlbumSortType get mediaLibraryAlbumSortType => _mediaLibraryAlbumSortType!;
  bool get mediaLibraryArtistImages => _mediaLibraryArtistImages!;
  bool get mediaLibraryArtistSortAscending => _mediaLibraryArtistSortAscending!;
  ArtistSortType get mediaLibraryArtistSortType => _mediaLibraryArtistSortType!;
  bool get mediaLibraryCoverFallback => _mediaLibraryCoverFallback!;
  Set<Directory> get mediaLibraryDirectories => _mediaLibraryDirectories!;
  bool get mediaLibraryFolderFileExplorerShowHiddenFiles => _mediaLibraryFolderFileExplorerShowHiddenFiles!;
  bool get mediaLibraryFolderFileExplorerSortAscending => _mediaLibraryFolderFileExplorerSortAscending!;
  FileExplorerSortType get mediaLibraryFolderFileExplorerSortType => _mediaLibraryFolderFileExplorerSortType!;
  FileExplorerViewType get mediaLibraryFolderFileExplorerViewType => _mediaLibraryFolderFileExplorerViewType!;
  bool get mediaLibraryGenreSortAscending => _mediaLibraryGenreSortAscending!;
  GenreSortType get mediaLibraryGenreSortType => _mediaLibraryGenreSortType!;
  bool get mediaLibraryHideSecondaryArtists => _mediaLibraryHideSecondaryArtists!;
  int get mediaLibraryMinimumFileSize => _mediaLibraryMinimumFileSize!;
  String get mediaLibraryPath => _mediaLibraryPath!;
  bool get mediaLibraryRefreshUponStart => _mediaLibraryRefreshUponStart!;
  bool get mediaLibraryTrackSortAscending => _mediaLibraryTrackSortAscending!;
  TrackSortType get mediaLibraryTrackSortType => _mediaLibraryTrackSortType!;
  TrackViewType get mediaLibraryTrackViewType => _mediaLibraryTrackViewType!;
  Set<MediaLibraryTab> get mediaLibraryVisibleTabs => _mediaLibraryVisibleTabs!;
  PlaybackState get mediaPlayerPlaybackState => _mediaPlayerPlaybackState!;
  String get metaInstallDate => _metaInstallDate!;
  bool get metaInAppReviewSubmitted => _metaInAppReviewSubmitted!;
  int get metaLaunchCount => _metaLaunchCount!;
  int get mobileMediaLibraryAlbumScrollViewBuilderSpan => _mobileMediaLibraryAlbumScrollViewBuilderSpan!;
  int get mobileMediaLibraryArtistScrollViewBuilderSpan => _mobileMediaLibraryArtistScrollViewBuilderSpan!;
  int get mobileMediaLibraryGenreScrollViewBuilderSpan => _mobileMediaLibraryGenreScrollViewBuilderSpan!;
  bool get mobileNotificationLyricsHidden => _mobileNotificationLyricsHidden!;
  int get mobileNowPlayingLyricsFtux => _mobileNowPlayingLyricsFtux!;
  bool get mobileNowPlayingRipple => _mobileNowPlayingRipple!;
  bool get mobileNowPlayingVolumeSlider => _mobileNowPlayingVolumeSlider!;
  Map<String, String> get mpvOptions => _mpvOptions!;
  String get mpvPath => _mpvPath!;
  bool get notificationLyrics => _notificationLyrics!;
  bool get nowPlayingAudioFormat => _nowPlayingAudioFormat!;
  bool get nowPlayingDisplayUponPlay => _nowPlayingDisplayUponPlay!;
  bool get nowPlayingStartMixAfterEnding => _nowPlayingStartMixAfterEnding!;
  ThemeAccentColor get themeAccentColor => _themeAccentColor!;
  AnimationDuration get themeAnimationDuration => _themeAnimationDuration!;
  int get themeMaterialStandard => _themeMaterialStandard!;
  ThemeMode get themeMode => _themeMode!;
  bool get themeSystemColorScheme => _themeSystemColorScheme!;
  String get updateSkippedVersion => _updateSkippedVersion!;
  String get updateWelcomedVersion => _updateWelcomedVersion!;
  bool get windowsTaskbarProgress => _windowsTaskbarProgress!;

  Future<void> set({
    bool? desktopAutoUpdate,
    int? desktopAutoUpdateAttemptBuildNumber,
    int? desktopAutoUpdateAttemptCount,
    List<double>? desktopMediaLibraryFoldersScreenColumnWidths,
    List<double>? desktopMediaLibraryTracksScreenColumnWidths,
    bool? desktopNowPlayingBarColorPalette,
    int? desktopNowPlayingCarousel,
    bool? desktopNowPlayingLyrics,
    int? desktopNowPlayingLyricsGateDismissCount,
    DiscordTokens? discordTokens,
    String? discordUsername,
    String? identifier,
    Session? lastfmSession,
    ListenBrainzSession? listenbrainzSession,
    LocalizationData? localization,
    bool? lrcFromDirectory,
    Language? lyricsTranslationLanguage,
    Color? lyricsViewBorderColor,
    Color? lyricsViewColor,
    double? lyricsViewFocusedFontSize,
    double? lyricsViewFocusedLineHeight,
    String? lyricsViewFontFamily,
    TextAlign? lyricsViewTextAlign,
    double? lyricsViewUnfocusedFontSize,
    double? lyricsViewUnfocusedLineHeight,
    bool? mediaLibraryAddPlaylistToNowPlaying,
    Set<AlbumGroupingParameter>? mediaLibraryAlbumGroupingParameters,
    bool? mediaLibraryAlbumSortAscending,
    AlbumSortType? mediaLibraryAlbumSortType,
    bool? mediaLibraryArtistImages,
    bool? mediaLibraryArtistSortAscending,
    ArtistSortType? mediaLibraryArtistSortType,
    bool? mediaLibraryCoverFallback,
    Set<Directory>? mediaLibraryDirectories,
    bool? mediaLibraryFolderFileExplorerShowHiddenFiles,
    bool? mediaLibraryFolderFileExplorerSortAscending,
    FileExplorerSortType? mediaLibraryFolderFileExplorerSortType,
    FileExplorerViewType? mediaLibraryFolderFileExplorerViewType,
    bool? mediaLibraryGenreSortAscending,
    GenreSortType? mediaLibraryGenreSortType,
    bool? mediaLibraryHideSecondaryArtists,
    int? mediaLibraryMinimumFileSize,
    String? mediaLibraryPath,
    bool? mediaLibraryRefreshUponStart,
    bool? mediaLibraryTrackSortAscending,
    TrackSortType? mediaLibraryTrackSortType,
    TrackViewType? mediaLibraryTrackViewType,
    Set<MediaLibraryTab>? mediaLibraryVisibleTabs,
    PlaybackState? mediaPlayerPlaybackState,
    String? metaInstallDate,
    bool? metaInAppReviewSubmitted,
    int? metaLaunchCount,
    int? mobileMediaLibraryAlbumScrollViewBuilderSpan,
    int? mobileMediaLibraryArtistScrollViewBuilderSpan,
    int? mobileMediaLibraryGenreScrollViewBuilderSpan,
    bool? mobileNotificationLyricsHidden,
    int? mobileNowPlayingLyricsFtux,
    bool? mobileNowPlayingRipple,
    bool? mobileNowPlayingVolumeSlider,
    Map<String, String>? mpvOptions,
    String? mpvPath,
    bool? notificationLyrics,
    bool? nowPlayingAudioFormat,
    bool? nowPlayingDisplayUponPlay,
    bool? nowPlayingStartMixAfterEnding,
    ThemeAccentColor? themeAccentColor,
    AnimationDuration? themeAnimationDuration,
    int? themeMaterialStandard,
    ThemeMode? themeMode,
    bool? themeSystemColorScheme,
    String? updateSkippedVersion,
    String? updateWelcomedVersion,
    bool? windowsTaskbarProgress,
  }) async {
    if (desktopAutoUpdate != null) {
      _desktopAutoUpdate = desktopAutoUpdate;
      await db.setValue(kKeyDesktopAutoUpdate, kTypeBoolean, booleanValue: desktopAutoUpdate);
    }
    if (desktopAutoUpdateAttemptBuildNumber != null) {
      _desktopAutoUpdateAttemptBuildNumber = desktopAutoUpdateAttemptBuildNumber;
      await db.setValue(kKeyDesktopAutoUpdateAttemptBuildNumber, kTypeInteger, integerValue: desktopAutoUpdateAttemptBuildNumber);
    }
    if (desktopAutoUpdateAttemptCount != null) {
      _desktopAutoUpdateAttemptCount = desktopAutoUpdateAttemptCount;
      await db.setValue(kKeyDesktopAutoUpdateAttemptCount, kTypeInteger, integerValue: desktopAutoUpdateAttemptCount);
    }
    if (desktopMediaLibraryFoldersScreenColumnWidths != null) {
      _desktopMediaLibraryFoldersScreenColumnWidths = desktopMediaLibraryFoldersScreenColumnWidths;
      await db.setValue(kKeyDesktopMediaLibraryFoldersScreenColumnWidths, kTypeJson, jsonValue: desktopMediaLibraryFoldersScreenColumnWidths);
    }
    if (desktopMediaLibraryTracksScreenColumnWidths != null) {
      _desktopMediaLibraryTracksScreenColumnWidths = desktopMediaLibraryTracksScreenColumnWidths;
      await db.setValue(kKeyDesktopMediaLibraryTracksScreenColumnWidths, kTypeJson, jsonValue: desktopMediaLibraryTracksScreenColumnWidths);
    }
    if (desktopNowPlayingBarColorPalette != null) {
      _desktopNowPlayingBarColorPalette = desktopNowPlayingBarColorPalette;
      await db.setValue(kKeyDesktopNowPlayingBarColorPalette, kTypeBoolean, booleanValue: desktopNowPlayingBarColorPalette);
    }
    if (desktopNowPlayingCarousel != null) {
      _desktopNowPlayingCarousel = desktopNowPlayingCarousel;
      await db.setValue(kKeyDesktopNowPlayingCarousel, kTypeInteger, integerValue: desktopNowPlayingCarousel);
    }
    if (desktopNowPlayingLyrics != null) {
      _desktopNowPlayingLyrics = desktopNowPlayingLyrics;
      await db.setValue(kKeyDesktopNowPlayingLyrics, kTypeBoolean, booleanValue: desktopNowPlayingLyrics);
    }
    if (desktopNowPlayingLyricsGateDismissCount != null) {
      _desktopNowPlayingLyricsGateDismissCount = desktopNowPlayingLyricsGateDismissCount;
      await db.setValue(kKeyDesktopNowPlayingLyricsGateDismissCount, kTypeInteger, integerValue: desktopNowPlayingLyricsGateDismissCount);
    }
    if (discordTokens != null) {
      _discordTokens = discordTokens;
      await db.setValue(kKeyDiscordTokens, kTypeJson, jsonValue: discordTokens.toJson());
    }
    if (discordUsername != null) {
      _discordUsername = discordUsername;
      await db.setValue(kKeyDiscordUsername, kTypeString, stringValue: discordUsername);
    }
    if (identifier != null) {
      _identifier = identifier;
      await db.setValue(kKeyIdentifier, kTypeString, stringValue: identifier);
    }
    if (lastfmSession != null) {
      _lastfmSession = lastfmSession;
      await db.setValue(kKeyLastfmSession, kTypeJson, jsonValue: lastfmSession.toJson());
    }
    if (listenbrainzSession != null) {
      _listenbrainzSession = listenbrainzSession;
      await db.setValue(kKeyListenbrainzSession, kTypeJson, jsonValue: listenbrainzSession.toJson());
    }
    if (localization != null) {
      _localization = localization;
      await db.setValue(kKeyLocalization, kTypeJson, jsonValue: localization.toJson());
    }
    if (lrcFromDirectory != null) {
      _lrcFromDirectory = lrcFromDirectory;
      await db.setValue(kKeyLrcFromDirectory, kTypeBoolean, booleanValue: lrcFromDirectory);
    }
    if (lyricsTranslationLanguage != null) {
      _lyricsTranslationLanguage = lyricsTranslationLanguage;
      await db.setValue(kKeyLyricsTranslationLanguage, kTypeJson, jsonValue: lyricsTranslationLanguage.toJson());
    }
    if (lyricsViewBorderColor != null) {
      _lyricsViewBorderColor = lyricsViewBorderColor;
      await db.setValue(kKeyLyricsViewBorderColor, kTypeInteger, integerValue: lyricsViewBorderColor.toARGB32());
    }
    if (lyricsViewColor != null) {
      _lyricsViewColor = lyricsViewColor;
      await db.setValue(kKeyLyricsViewColor, kTypeInteger, integerValue: lyricsViewColor.toARGB32());
    }
    if (lyricsViewFocusedFontSize != null) {
      _lyricsViewFocusedFontSize = lyricsViewFocusedFontSize;
      await db.setValue(kKeyLyricsViewFocusedFontSize, kTypeDouble, doubleValue: lyricsViewFocusedFontSize);
    }
    if (lyricsViewFocusedLineHeight != null) {
      _lyricsViewFocusedLineHeight = lyricsViewFocusedLineHeight;
      await db.setValue(kKeyLyricsViewFocusedLineHeight, kTypeDouble, doubleValue: lyricsViewFocusedLineHeight);
    }
    if (lyricsViewFontFamily != null) {
      _lyricsViewFontFamily = lyricsViewFontFamily;
      await db.setValue(kKeyLyricsViewFontFamily, kTypeString, stringValue: lyricsViewFontFamily);
    }
    if (lyricsViewTextAlign != null) {
      _lyricsViewTextAlign = lyricsViewTextAlign;
      await db.setValue(kKeyLyricsViewTextAlign, kTypeInteger, integerValue: lyricsViewTextAlign.index);
    }
    if (lyricsViewUnfocusedFontSize != null) {
      _lyricsViewUnfocusedFontSize = lyricsViewUnfocusedFontSize;
      await db.setValue(kKeyLyricsViewUnfocusedFontSize, kTypeDouble, doubleValue: lyricsViewUnfocusedFontSize);
    }
    if (lyricsViewUnfocusedLineHeight != null) {
      _lyricsViewUnfocusedLineHeight = lyricsViewUnfocusedLineHeight;
      await db.setValue(kKeyLyricsViewUnfocusedLineHeight, kTypeDouble, doubleValue: lyricsViewUnfocusedLineHeight);
    }
    if (mediaLibraryAddPlaylistToNowPlaying != null) {
      _mediaLibraryAddPlaylistToNowPlaying = mediaLibraryAddPlaylistToNowPlaying;
      await db.setValue(kKeyMediaLibraryAddPlaylistToNowPlaying, kTypeBoolean, booleanValue: mediaLibraryAddPlaylistToNowPlaying);
    }
    if (mediaLibraryAlbumGroupingParameters != null) {
      _mediaLibraryAlbumGroupingParameters = mediaLibraryAlbumGroupingParameters;
      await db.setValue(kKeyMediaLibraryAlbumGroupingParameters, kTypeJson, jsonValue: mediaLibraryAlbumGroupingParameters.toJson());
    }
    if (mediaLibraryAlbumSortAscending != null) {
      _mediaLibraryAlbumSortAscending = mediaLibraryAlbumSortAscending;
      await db.setValue(kKeyMediaLibraryAlbumSortAscending, kTypeBoolean, booleanValue: mediaLibraryAlbumSortAscending);
    }
    if (mediaLibraryAlbumSortType != null) {
      _mediaLibraryAlbumSortType = mediaLibraryAlbumSortType;
      await db.setValue(kKeyMediaLibraryAlbumSortType, kTypeInteger, integerValue: mediaLibraryAlbumSortType.index);
    }
    if (mediaLibraryArtistImages != null) {
      _mediaLibraryArtistImages = mediaLibraryArtistImages;
      await db.setValue(kKeyMediaLibraryArtistImages, kTypeBoolean, booleanValue: mediaLibraryArtistImages);
    }
    if (mediaLibraryArtistSortAscending != null) {
      _mediaLibraryArtistSortAscending = mediaLibraryArtistSortAscending;
      await db.setValue(kKeyMediaLibraryArtistSortAscending, kTypeBoolean, booleanValue: mediaLibraryArtistSortAscending);
    }
    if (mediaLibraryArtistSortType != null) {
      _mediaLibraryArtistSortType = mediaLibraryArtistSortType;
      await db.setValue(kKeyMediaLibraryArtistSortType, kTypeInteger, integerValue: mediaLibraryArtistSortType.index);
    }
    if (mediaLibraryCoverFallback != null) {
      _mediaLibraryCoverFallback = mediaLibraryCoverFallback;
      await db.setValue(kKeyMediaLibraryCoverFallback, kTypeBoolean, booleanValue: mediaLibraryCoverFallback);
    }
    if (mediaLibraryDirectories != null) {
      _mediaLibraryDirectories = mediaLibraryDirectories;
      await db.setValue(kKeyMediaLibraryDirectories, kTypeJson, jsonValue: mediaLibraryDirectories.toJson());
    }
    if (mediaLibraryFolderFileExplorerShowHiddenFiles != null) {
      _mediaLibraryFolderFileExplorerShowHiddenFiles = mediaLibraryFolderFileExplorerShowHiddenFiles;
      await db.setValue(kKeyMediaLibraryFolderFileExplorerShowHiddenFiles, kTypeBoolean, booleanValue: mediaLibraryFolderFileExplorerShowHiddenFiles);
    }
    if (mediaLibraryFolderFileExplorerSortAscending != null) {
      _mediaLibraryFolderFileExplorerSortAscending = mediaLibraryFolderFileExplorerSortAscending;
      await db.setValue(kKeyMediaLibraryFolderFileExplorerSortAscending, kTypeBoolean, booleanValue: mediaLibraryFolderFileExplorerSortAscending);
    }
    if (mediaLibraryFolderFileExplorerSortType != null) {
      _mediaLibraryFolderFileExplorerSortType = mediaLibraryFolderFileExplorerSortType;
      await db.setValue(kKeyMediaLibraryFolderFileExplorerSortType, kTypeInteger, integerValue: mediaLibraryFolderFileExplorerSortType.index);
    }
    if (mediaLibraryFolderFileExplorerViewType != null) {
      _mediaLibraryFolderFileExplorerViewType = mediaLibraryFolderFileExplorerViewType;
      await db.setValue(kKeyMediaLibraryFolderFileExplorerViewType, kTypeInteger, integerValue: mediaLibraryFolderFileExplorerViewType.index);
    }
    if (mediaLibraryGenreSortAscending != null) {
      _mediaLibraryGenreSortAscending = mediaLibraryGenreSortAscending;
      await db.setValue(kKeyMediaLibraryGenreSortAscending, kTypeBoolean, booleanValue: mediaLibraryGenreSortAscending);
    }
    if (mediaLibraryGenreSortType != null) {
      _mediaLibraryGenreSortType = mediaLibraryGenreSortType;
      await db.setValue(kKeyMediaLibraryGenreSortType, kTypeInteger, integerValue: mediaLibraryGenreSortType.index);
    }
    if (mediaLibraryHideSecondaryArtists != null) {
      _mediaLibraryHideSecondaryArtists = mediaLibraryHideSecondaryArtists;
      await db.setValue(kKeyMediaLibraryHideSecondaryArtists, kTypeBoolean, booleanValue: mediaLibraryHideSecondaryArtists);
    }
    if (mediaLibraryMinimumFileSize != null) {
      _mediaLibraryMinimumFileSize = mediaLibraryMinimumFileSize;
      await db.setValue(kKeyMediaLibraryMinimumFileSize, kTypeInteger, integerValue: mediaLibraryMinimumFileSize);
    }
    if (mediaLibraryPath != null) {
      _mediaLibraryPath = mediaLibraryPath;
      await db.setValue(kKeyMediaLibraryPath, kTypeString, stringValue: mediaLibraryPath);
    }
    if (mediaLibraryRefreshUponStart != null) {
      _mediaLibraryRefreshUponStart = mediaLibraryRefreshUponStart;
      await db.setValue(kKeyMediaLibraryRefreshUponStart, kTypeBoolean, booleanValue: mediaLibraryRefreshUponStart);
    }
    if (mediaLibraryTrackSortAscending != null) {
      _mediaLibraryTrackSortAscending = mediaLibraryTrackSortAscending;
      await db.setValue(kKeyMediaLibraryTrackSortAscending, kTypeBoolean, booleanValue: mediaLibraryTrackSortAscending);
    }
    if (mediaLibraryTrackSortType != null) {
      _mediaLibraryTrackSortType = mediaLibraryTrackSortType;
      await db.setValue(kKeyMediaLibraryTrackSortType, kTypeInteger, integerValue: mediaLibraryTrackSortType.index);
    }
    if (mediaLibraryTrackViewType != null) {
      _mediaLibraryTrackViewType = mediaLibraryTrackViewType;
      await db.setValue(kKeyMediaLibraryTrackViewType, kTypeInteger, integerValue: mediaLibraryTrackViewType.index);
    }
    if (mediaLibraryVisibleTabs != null) {
      _mediaLibraryVisibleTabs = mediaLibraryVisibleTabs;
      await db.setValue(kKeyMediaLibraryVisibleTabs, kTypeJson, jsonValue: mediaLibraryVisibleTabs.toJson());
    }
    if (mediaPlayerPlaybackState != null) {
      _mediaPlayerPlaybackState = mediaPlayerPlaybackState;
      await db.setValue(kKeyMediaPlayerPlaybackState, kTypeJson, jsonValue: mediaPlayerPlaybackState.toJson());
    }
    if (metaInstallDate != null) {
      _metaInstallDate = metaInstallDate;
      await db.setValue(kKeyMetaInstallDate, kTypeString, stringValue: metaInstallDate);
    }
    if (metaInAppReviewSubmitted != null) {
      _metaInAppReviewSubmitted = metaInAppReviewSubmitted;
      await db.setValue(kKeyMetaInAppReviewSubmitted, kTypeBoolean, booleanValue: metaInAppReviewSubmitted);
    }
    if (metaLaunchCount != null) {
      _metaLaunchCount = metaLaunchCount;
      await db.setValue(kKeyMetaLaunchCount, kTypeInteger, integerValue: metaLaunchCount);
    }
    if (mobileMediaLibraryAlbumScrollViewBuilderSpan != null) {
      _mobileMediaLibraryAlbumScrollViewBuilderSpan = mobileMediaLibraryAlbumScrollViewBuilderSpan;
      await db.setValue(kKeyMobileMediaLibraryAlbumScrollViewBuilderSpan, kTypeInteger, integerValue: mobileMediaLibraryAlbumScrollViewBuilderSpan);
    }
    if (mobileMediaLibraryArtistScrollViewBuilderSpan != null) {
      _mobileMediaLibraryArtistScrollViewBuilderSpan = mobileMediaLibraryArtistScrollViewBuilderSpan;
      await db.setValue(kKeyMobileMediaLibraryArtistScrollViewBuilderSpan, kTypeInteger, integerValue: mobileMediaLibraryArtistScrollViewBuilderSpan);
    }
    if (mobileMediaLibraryGenreScrollViewBuilderSpan != null) {
      _mobileMediaLibraryGenreScrollViewBuilderSpan = mobileMediaLibraryGenreScrollViewBuilderSpan;
      await db.setValue(kKeyMobileMediaLibraryGenreScrollViewBuilderSpan, kTypeInteger, integerValue: mobileMediaLibraryGenreScrollViewBuilderSpan);
    }
    if (mobileNotificationLyricsHidden != null) {
      _mobileNotificationLyricsHidden = mobileNotificationLyricsHidden;
      await db.setValue(kKeyMobileNotificationLyricsHidden, kTypeBoolean, booleanValue: mobileNotificationLyricsHidden);
    }
    if (mobileNowPlayingLyricsFtux != null) {
      _mobileNowPlayingLyricsFtux = mobileNowPlayingLyricsFtux;
      await db.setValue(kKeyMobileNowPlayingLyricsFtux, kTypeInteger, integerValue: mobileNowPlayingLyricsFtux);
    }
    if (mobileNowPlayingRipple != null) {
      _mobileNowPlayingRipple = mobileNowPlayingRipple;
      await db.setValue(kKeyMobileNowPlayingRipple, kTypeBoolean, booleanValue: mobileNowPlayingRipple);
    }
    if (mobileNowPlayingVolumeSlider != null) {
      _mobileNowPlayingVolumeSlider = mobileNowPlayingVolumeSlider;
      await db.setValue(kKeyMobileNowPlayingVolumeSlider, kTypeBoolean, booleanValue: mobileNowPlayingVolumeSlider);
    }
    if (mpvOptions != null) {
      _mpvOptions = mpvOptions;
      await db.setValue(kKeyMpvOptions, kTypeJson, jsonValue: mpvOptions);
    }
    if (mpvPath != null) {
      _mpvPath = mpvPath;
      await db.setValue(kKeyMpvPath, kTypeString, stringValue: mpvPath);
    }
    if (notificationLyrics != null) {
      _notificationLyrics = notificationLyrics;
      await db.setValue(kKeyNotificationLyrics, kTypeBoolean, booleanValue: notificationLyrics);
    }
    if (nowPlayingAudioFormat != null) {
      _nowPlayingAudioFormat = nowPlayingAudioFormat;
      await db.setValue(kKeyNowPlayingAudioFormat, kTypeBoolean, booleanValue: nowPlayingAudioFormat);
    }
    if (nowPlayingDisplayUponPlay != null) {
      _nowPlayingDisplayUponPlay = nowPlayingDisplayUponPlay;
      await db.setValue(kKeyNowPlayingDisplayUponPlay, kTypeBoolean, booleanValue: nowPlayingDisplayUponPlay);
    }
    if (nowPlayingStartMixAfterEnding != null) {
      _nowPlayingStartMixAfterEnding = nowPlayingStartMixAfterEnding;
      await db.setValue(kKeyNowPlayingStartMixAfterEnding, kTypeBoolean, booleanValue: nowPlayingStartMixAfterEnding);
    }
    if (themeAccentColor != null) {
      _themeAccentColor = themeAccentColor;
      await db.setValue(kKeyThemeAccentColor, kTypeJson, jsonValue: themeAccentColor.toJson());
    }
    if (themeAnimationDuration != null) {
      _themeAnimationDuration = themeAnimationDuration;
      await db.setValue(kKeyThemeAnimationDuration, kTypeJson, jsonValue: themeAnimationDuration.toJson());
    }
    if (themeMaterialStandard != null) {
      _themeMaterialStandard = themeMaterialStandard;
      await db.setValue(kKeyThemeMaterialStandard, kTypeInteger, integerValue: themeMaterialStandard);
    }
    if (themeMode != null) {
      _themeMode = themeMode;
      await db.setValue(kKeyThemeMode, kTypeInteger, integerValue: themeMode.index);
    }
    if (themeSystemColorScheme != null) {
      _themeSystemColorScheme = themeSystemColorScheme;
      await db.setValue(kKeyThemeSystemColorScheme, kTypeBoolean, booleanValue: themeSystemColorScheme);
    }
    if (updateSkippedVersion != null) {
      _updateSkippedVersion = updateSkippedVersion;
      await db.setValue(kKeyUpdateSkippedVersion, kTypeString, stringValue: updateSkippedVersion);
    }
    if (updateWelcomedVersion != null) {
      _updateWelcomedVersion = updateWelcomedVersion;
      await db.setValue(kKeyUpdateWelcomedVersion, kTypeString, stringValue: updateWelcomedVersion);
    }
    if (windowsTaskbarProgress != null) {
      _windowsTaskbarProgress = windowsTaskbarProgress;
      await db.setValue(kKeyWindowsTaskbarProgress, kTypeBoolean, booleanValue: windowsTaskbarProgress);
    }
  }

  Future<Map<String, dynamic>> getDefaults() async {
    return {
      /* Boolean */ kKeyDesktopAutoUpdate: true,
      /* Integer */ kKeyDesktopAutoUpdateAttemptBuildNumber: 0,
      /* Integer */ kKeyDesktopAutoUpdateAttemptCount: 0,
      /* Json    */ kKeyDesktopMediaLibraryFoldersScreenColumnWidths: <double>[],
      /* Json    */ kKeyDesktopMediaLibraryTracksScreenColumnWidths: <double>[],
      /* Boolean */ kKeyDesktopNowPlayingBarColorPalette: true,
      /* Integer */ kKeyDesktopNowPlayingCarousel: 2,
      /* Boolean */ kKeyDesktopNowPlayingLyrics: true,
      /* Integer */ kKeyDesktopNowPlayingLyricsGateDismissCount: 0,
      /* Json    */ kKeyDiscordTokens: const DiscordTokens(accessToken: '', refreshToken: '', tokenType: DiscordTokenType.bearer, expiresIn: Duration.zero, scopes: []),
      /* String  */ kKeyDiscordUsername: '',
      /* String  */ kKeyIdentifier: const Uuid().v4(),
      /* Json    */ kKeyLastfmSession: const Session(name: '', key: ''),
      /* Json    */ kKeyListenbrainzSession: const ListenBrainzSession(name: '', token: ''),
      /* Json    */ kKeyLocalization: await getDefaultLocalization(),
      /* Boolean */ kKeyLrcFromDirectory: false,
      /* Json    */ kKeyLyricsTranslationLanguage: await getDefaultLyricsTranslationLanguage(),
      /* Integer */ kKeyLyricsViewBorderColor: 0xFFFFFFFF,
      /* Integer */ kKeyLyricsViewColor: 0xFFFFFFFF,
      /* Double  */ kKeyLyricsViewFocusedFontSize: isDesktop ? 64.0: 48.0,
      /* Double  */ kKeyLyricsViewFocusedLineHeight: 1.2,
      /* String  */ kKeyLyricsViewFontFamily: '',
      /* Integer */ kKeyLyricsViewTextAlign: TextAlign.start.index,
      /* Double  */ kKeyLyricsViewUnfocusedFontSize: isDesktop ? 28.0: 24.0,
      /* Double  */ kKeyLyricsViewUnfocusedLineHeight: 1.2,
      /* Boolean */ kKeyMediaLibraryAddPlaylistToNowPlaying: true,
      /* Json    */ kKeyMediaLibraryAlbumGroupingParameters: [AlbumGroupingParameter.album.index],
      /* Boolean */ kKeyMediaLibraryAlbumSortAscending: true,
      /* Integer */ kKeyMediaLibraryAlbumSortType: AlbumSortType.album.index,
      /* Boolean */ kKeyMediaLibraryArtistImages: false,
      /* Boolean */ kKeyMediaLibraryArtistSortAscending: true,
      /* Integer */ kKeyMediaLibraryArtistSortType: ArtistSortType.artist.index,
      /* Boolean */ kKeyMediaLibraryCoverFallback: false,
      /* Json    */ kKeyMediaLibraryDirectories: await getDefaultMediaLibraryDirectories(),
      /* Boolean */ kKeyMediaLibraryFolderFileExplorerShowHiddenFiles: false,
      /* Boolean */ kKeyMediaLibraryFolderFileExplorerSortAscending: true,
      /* Integer */ kKeyMediaLibraryFolderFileExplorerSortType: FileExplorerSortType.name.index,
      /* Integer */ kKeyMediaLibraryFolderFileExplorerViewType: FileExplorerViewType.grid.index,
      /* Boolean */ kKeyMediaLibraryGenreSortAscending: true,
      /* Integer */ kKeyMediaLibraryGenreSortType: GenreSortType.genre.index,
      /* Boolean */ kKeyMediaLibraryHideSecondaryArtists: false,
      /* Integer */ kKeyMediaLibraryMinimumFileSize: 0,
      /* String  */ kKeyMediaLibraryPath: kAlbumsPath,
      /* Boolean */ kKeyMediaLibraryRefreshUponStart: false,
      /* Boolean */ kKeyMediaLibraryTrackSortAscending: true,
      /* Integer */ kKeyMediaLibraryTrackSortType: TrackSortType.title.index,
      /* Integer */ kKeyMediaLibraryTrackViewType: TrackViewType.list.index,
      /* Json    */ kKeyMediaLibraryVisibleTabs: [MediaLibraryTab.albums.index, MediaLibraryTab.tracks.index, MediaLibraryTab.artists.index, MediaLibraryTab.folders.index, MediaLibraryTab.playlists.index],
      /* Json    */ kKeyMediaPlayerPlaybackState: MediaPlayerState.defaults().toPlaybackState(),
      /* String  */ kKeyMetaInstallDate: DateTime.now().toIso8601String(),
      /* Boolean */ kKeyMetaInAppReviewSubmitted: false,
      /* Integer */ kKeyMetaLaunchCount: 0,
      /* Integer */ kKeyMobileMediaLibraryAlbumScrollViewBuilderSpan: 0,
      /* Integer */ kKeyMobileMediaLibraryArtistScrollViewBuilderSpan: 0,
      /* Integer */ kKeyMobileMediaLibraryGenreScrollViewBuilderSpan: 0,
      /* Boolean */ kKeyMobileNotificationLyricsHidden: false,
      /* Integer */ kKeyMobileNowPlayingLyricsFtux: 0,
      /* Boolean */ kKeyMobileNowPlayingRipple: true,
      /* Boolean */ kKeyMobileNowPlayingVolumeSlider: true,
      /* Json    */ kKeyMpvOptions: <String, String>{},
      /* String  */ kKeyMpvPath: '',
      /* Boolean */ kKeyNotificationLyrics: true,
      /* Boolean */ kKeyNowPlayingAudioFormat: true,
      /* Boolean */ kKeyNowPlayingDisplayUponPlay: isDesktop,
      /* Boolean */ kKeyNowPlayingStartMixAfterEnding: true,
      /* Json    */ kKeyThemeAccentColor: (isDesktop ? ThemeNotifier.kDefaultAccentColorM2 : ThemeNotifier.kDefaultAccentColorM3),
      /* Json    */ kKeyThemeAnimationDuration: const AnimationDuration(),
      /* Integer */ kKeyThemeMaterialStandard: isDesktop ? 2 : 3,
      /* Integer */ kKeyThemeMode: isDesktop ? ThemeMode.light.index: ThemeMode.system.index,
      /* Boolean */ kKeyThemeSystemColorScheme: isMobile,
      /* String  */ kKeyUpdateSkippedVersion: PlatformUtils.instance.version,
      /* String  */ kKeyUpdateWelcomedVersion: '',
      /* Boolean */ kKeyWindowsTaskbarProgress: false,
    };
  }

  bool? _desktopAutoUpdate;
  int? _desktopAutoUpdateAttemptBuildNumber;
  int? _desktopAutoUpdateAttemptCount;
  List<double>? _desktopMediaLibraryFoldersScreenColumnWidths;
  List<double>? _desktopMediaLibraryTracksScreenColumnWidths;
  bool? _desktopNowPlayingBarColorPalette;
  int? _desktopNowPlayingCarousel;
  bool? _desktopNowPlayingLyrics;
  int? _desktopNowPlayingLyricsGateDismissCount;
  DiscordTokens? _discordTokens;
  String? _discordUsername;
  String? _identifier;
  Session? _lastfmSession;
  ListenBrainzSession? _listenbrainzSession;
  LocalizationData? _localization;
  bool? _lrcFromDirectory;
  Language? _lyricsTranslationLanguage;
  Color? _lyricsViewBorderColor;
  Color? _lyricsViewColor;
  double? _lyricsViewFocusedFontSize;
  double? _lyricsViewFocusedLineHeight;
  String? _lyricsViewFontFamily;
  TextAlign? _lyricsViewTextAlign;
  double? _lyricsViewUnfocusedFontSize;
  double? _lyricsViewUnfocusedLineHeight;
  bool? _mediaLibraryAddPlaylistToNowPlaying;
  Set<AlbumGroupingParameter>? _mediaLibraryAlbumGroupingParameters;
  bool? _mediaLibraryAlbumSortAscending;
  AlbumSortType? _mediaLibraryAlbumSortType;
  bool? _mediaLibraryArtistImages;
  bool? _mediaLibraryArtistSortAscending;
  ArtistSortType? _mediaLibraryArtistSortType;
  bool? _mediaLibraryCoverFallback;
  Set<Directory>? _mediaLibraryDirectories;
  bool? _mediaLibraryFolderFileExplorerShowHiddenFiles;
  bool? _mediaLibraryFolderFileExplorerSortAscending;
  FileExplorerSortType? _mediaLibraryFolderFileExplorerSortType;
  FileExplorerViewType? _mediaLibraryFolderFileExplorerViewType;
  bool? _mediaLibraryGenreSortAscending;
  GenreSortType? _mediaLibraryGenreSortType;
  bool? _mediaLibraryHideSecondaryArtists;
  int? _mediaLibraryMinimumFileSize;
  String? _mediaLibraryPath;
  bool? _mediaLibraryRefreshUponStart;
  bool? _mediaLibraryTrackSortAscending;
  TrackSortType? _mediaLibraryTrackSortType;
  TrackViewType? _mediaLibraryTrackViewType;
  Set<MediaLibraryTab>? _mediaLibraryVisibleTabs;
  PlaybackState? _mediaPlayerPlaybackState;
  String? _metaInstallDate;
  bool? _metaInAppReviewSubmitted;
  int? _metaLaunchCount;
  int? _mobileMediaLibraryAlbumScrollViewBuilderSpan;
  int? _mobileMediaLibraryArtistScrollViewBuilderSpan;
  int? _mobileMediaLibraryGenreScrollViewBuilderSpan;
  bool? _mobileNotificationLyricsHidden;
  int? _mobileNowPlayingLyricsFtux;
  bool? _mobileNowPlayingRipple;
  bool? _mobileNowPlayingVolumeSlider;
  Map<String, String>? _mpvOptions;
  String? _mpvPath;
  bool? _notificationLyrics;
  bool? _nowPlayingAudioFormat;
  bool? _nowPlayingDisplayUponPlay;
  bool? _nowPlayingStartMixAfterEnding;
  ThemeAccentColor? _themeAccentColor;
  AnimationDuration? _themeAnimationDuration;
  int? _themeMaterialStandard;
  ThemeMode? _themeMode;
  bool? _themeSystemColorScheme;
  String? _updateSkippedVersion;
  String? _updateWelcomedVersion;
  bool? _windowsTaskbarProgress;
}

// ----- Keys -----

const kKeyDesktopAutoUpdate = 'DESKTOP_AUTO_UPDATE';
const kKeyDesktopAutoUpdateAttemptBuildNumber = 'DESKTOP_AUTO_UPDATE_ATTEMPT_BUILD_NUMBER';
const kKeyDesktopAutoUpdateAttemptCount = 'DESKTOP_AUTO_UPDATE_ATTEMPT_COUNT';
const kKeyDesktopMediaLibraryFoldersScreenColumnWidths = 'DESKTOP_MEDIA_LIBRARY_FOLDERS_SCREEN_COLUMN_WIDTHS';
const kKeyDesktopMediaLibraryTracksScreenColumnWidths = 'DESKTOP_MEDIA_LIBRARY_TRACKS_SCREEN_COLUMN_WIDTHS';
const kKeyDesktopNowPlayingBarColorPalette = 'DESKTOP_NOW_PLAYING_BAR_COLOR_PALETTE';
const kKeyDesktopNowPlayingCarousel = 'DESKTOP_NOW_PLAYING_CAROUSEL';
const kKeyDesktopNowPlayingLyrics = 'DESKTOP_NOW_PLAYING_LYRICS';
const kKeyDesktopNowPlayingLyricsGateDismissCount = 'DESKTOP_NOW_PLAYING_LYRICS_GATE_DISMISS_COUNT';
const kKeyDiscordTokens = 'DISCORD_TOKENS';
const kKeyDiscordUsername = 'DISCORD_USERNAME';
const kKeyIdentifier = 'IDENTIFIER';
const kKeyLastfmSession = 'LASTFM_SESSION';
const kKeyListenbrainzSession = 'LISTENBRAINZ_SESSION';
const kKeyLocalization = 'LOCALIZATION';
const kKeyLrcFromDirectory = 'LRC_FROM_DIRECTORY';
const kKeyLyricsTranslationLanguage = 'LYRICS_TRANSLATION_LANGUAGE';
const kKeyLyricsViewBorderColor = 'LYRICS_VIEW_BORDER_COLOR';
const kKeyLyricsViewColor = 'LYRICS_VIEW_COLOR';
const kKeyLyricsViewFocusedFontSize = 'LYRICS_VIEW_FOCUSED_FONT_SIZE';
const kKeyLyricsViewFocusedLineHeight = 'LYRICS_VIEW_FOCUSED_LINE_HEIGHT';
const kKeyLyricsViewFontFamily = 'LYRICS_VIEW_FONT_FAMILY';
const kKeyLyricsViewTextAlign = 'LYRICS_VIEW_TEXT_ALIGN';
const kKeyLyricsViewUnfocusedFontSize = 'LYRICS_VIEW_UNFOCUSED_FONT_SIZE';
const kKeyLyricsViewUnfocusedLineHeight = 'LYRICS_VIEW_UNFOCUSED_LINE_HEIGHT';
const kKeyMediaLibraryAddPlaylistToNowPlaying = 'MEDIA_LIBRARY_ADD_PLAYLIST_TO_NOW_PLAYING';
const kKeyMediaLibraryAlbumGroupingParameters = 'MEDIA_LIBRARY_ALBUM_GROUPING_PARAMETERS';
const kKeyMediaLibraryAlbumSortAscending = 'MEDIA_LIBRARY_ALBUM_SORT_ASCENDING';
const kKeyMediaLibraryAlbumSortType = 'MEDIA_LIBRARY_ALBUM_SORT_TYPE';
const kKeyMediaLibraryArtistImages = 'MEDIA_LIBRARY_ARTIST_IMAGES';
const kKeyMediaLibraryArtistSortAscending = 'MEDIA_LIBRARY_ARTIST_SORT_ASCENDING';
const kKeyMediaLibraryArtistSortType = 'MEDIA_LIBRARY_ARTIST_SORT_TYPE';
const kKeyMediaLibraryCoverFallback = 'MEDIA_LIBRARY_COVER_FALLBACK';
const kKeyMediaLibraryDirectories = 'MEDIA_LIBRARY_DIRECTORIES';
const kKeyMediaLibraryFolderFileExplorerShowHiddenFiles = 'MEDIA_LIBRARY_FOLDER_FILE_EXPLORER_SHOW_HIDDEN_FILES';
const kKeyMediaLibraryFolderFileExplorerSortAscending = 'MEDIA_LIBRARY_FOLDER_FILE_EXPLORER_SORT_ASCENDING';
const kKeyMediaLibraryFolderFileExplorerSortType = 'MEDIA_LIBRARY_FOLDER_FILE_EXPLORER_SORT_TYPE';
const kKeyMediaLibraryFolderFileExplorerViewType = 'MEDIA_LIBRARY_FOLDER_FILE_EXPLORER_VIEW_TYPE';
const kKeyMediaLibraryGenreSortAscending = 'MEDIA_LIBRARY_GENRE_SORT_ASCENDING';
const kKeyMediaLibraryGenreSortType = 'MEDIA_LIBRARY_GENRE_SORT_TYPE';
const kKeyMediaLibraryHideSecondaryArtists = 'MEDIA_LIBRARY_HIDE_SECONDARY_ARTISTS';
const kKeyMediaLibraryMinimumFileSize = 'MEDIA_LIBRARY_MINIMUM_FILE_SIZE';
const kKeyMediaLibraryPath = 'MEDIA_LIBRARY_PATH';
const kKeyMediaLibraryRefreshUponStart = 'MEDIA_LIBRARY_REFRESH_UPON_START';
const kKeyMediaLibraryTrackSortAscending = 'MEDIA_LIBRARY_TRACK_SORT_ASCENDING';
const kKeyMediaLibraryTrackSortType = 'MEDIA_LIBRARY_TRACK_SORT_TYPE';
const kKeyMediaLibraryTrackViewType = 'MEDIA_LIBRARY_TRACK_VIEW_TYPE';
const kKeyMediaLibraryVisibleTabs = 'MEDIA_LIBRARY_VISIBLE_TABS';
const kKeyMediaPlayerPlaybackState = 'MEDIA_PLAYER_PLAYBACK_STATE';
const kKeyMetaInstallDate = 'META_INSTALL_DATE';
const kKeyMetaInAppReviewSubmitted = 'META_IN_APP_REVIEW_SUBMITTED';
const kKeyMetaLaunchCount = 'META_LAUNCH_COUNT';
const kKeyMobileMediaLibraryAlbumScrollViewBuilderSpan = 'MOBILE_MEDIA_LIBRARY_ALBUM_SCROLL_VIEW_BUILDER_SPAN';
const kKeyMobileMediaLibraryArtistScrollViewBuilderSpan = 'MOBILE_MEDIA_LIBRARY_ARTIST_SCROLL_VIEW_BUILDER_SPAN';
const kKeyMobileMediaLibraryGenreScrollViewBuilderSpan = 'MOBILE_MEDIA_LIBRARY_GENRE_SCROLL_VIEW_BUILDER_SPAN';
const kKeyMobileNotificationLyricsHidden = 'MOBILE_NOTIFICATION_LYRICS_HIDDEN';
const kKeyMobileNowPlayingLyricsFtux = 'MOBILE_NOW_PLAYING_LYRICS_FTUX';
const kKeyMobileNowPlayingRipple = 'MOBILE_NOW_PLAYING_RIPPLE';
const kKeyMobileNowPlayingVolumeSlider = 'MOBILE_NOW_PLAYING_VOLUME_SLIDER';
const kKeyMpvOptions = 'MPV_OPTIONS';
const kKeyMpvPath = 'MPV_PATH';
const kKeyNotificationLyrics = 'NOTIFICATION_LYRICS';
const kKeyNowPlayingAudioFormat = 'NOW_PLAYING_AUDIO_FORMAT';
const kKeyNowPlayingDisplayUponPlay = 'NOW_PLAYING_DISPLAY_UPON_PLAY';
const kKeyNowPlayingStartMixAfterEnding = 'NOW_PLAYING_START_MIX_AFTER_ENDING';
const kKeyThemeAccentColor = 'THEME_ACCENT_COLOR';
const kKeyThemeAnimationDuration = 'THEME_ANIMATION_DURATION';
const kKeyThemeMaterialStandard = 'THEME_MATERIAL_STANDARD';
const kKeyThemeMode = 'THEME_MODE';
const kKeyThemeSystemColorScheme = 'THEME_SYSTEM_COLOR_SCHEME';
const kKeyUpdateSkippedVersion = 'UPDATE_SKIPPED_VERSION';
const kKeyUpdateWelcomedVersion = 'UPDATE_WELCOMED_VERSION';
const kKeyWindowsTaskbarProgress = 'WINDOWS_TASKBAR_PROGRESS';
