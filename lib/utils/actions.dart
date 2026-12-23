import 'package:adaptive_layouts/adaptive_layouts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:identity/identity.dart';
import 'package:provider/provider.dart';
import 'package:synchronized/synchronized.dart';

import 'package:harmonoid/core/configuration/configuration.dart';
import 'package:harmonoid/core/media_player/media_player.dart';
import 'package:harmonoid/extensions/go_router.dart';
import 'package:harmonoid/features/media_library/artists/state/artist_image_notifier.dart';
import 'package:harmonoid/localization/localization.dart';
import 'package:harmonoid/features/now_playing/state/now_playing_color_palette_notifier.dart';
import 'package:harmonoid/features/now_playing/state/now_playing_mobile_notifier.dart';
import 'package:harmonoid/routing/router.dart';
import 'package:harmonoid/routing/utils/constants.dart';
import 'package:harmonoid/utils/async_file_image.dart';
import 'package:harmonoid/utils/rendering.dart';

final Lock _lock = Lock();

void intentNotifyOnPlaybackStateRestore() async {
  debugPrint('actions.dart: intentNotifyOnPlaybackStateRestore');
  await Future.delayed(const Duration(seconds: 1));

  if (isDesktop) {
    // NO/OP
  }
  if (isMobile) {
    Future.delayed(
      MaterialRoute.kDefaultTransitionDuration,
      NowPlayingMobileNotifier.instance.showNowPlayingBar,
    );
  }
}

void intentPlayOnMediaPlayerOpen() async {
  debugPrint('actions.dart: intentPlayOnMediaPlayerOpen');
  await Future.delayed(const Duration(seconds: 1));

  if (isDesktop) {
    if (!router.location.startsWith('/$kNowPlayingPath')) {
      router.push('/$kNowPlayingPath');
    }
  }
  if (isMobile) {
    Future.delayed(
      MaterialRoute.kDefaultTransitionDuration,
      NowPlayingMobileNotifier.instance.showNowPlayingBar,
    );
  }
}

void mediaPlayerSetMixOnMix(bool mix) async {
  debugPrint('actions.dart: mediaPlayerSetMixOnMix: $mix');
  Configuration.instance.set(nowPlayingStartMixAfterEnding: mix);
}

void mediaPlayerOpenOnOpen() async {
  debugPrint('actions.dart: mediaPlayerOpenOnOpen');
  await Future.delayed(const Duration(seconds: 1));

  if (isDesktop) {
    if (Configuration.instance.nowPlayingDisplayUponPlay && !router.location.startsWith('/$kNowPlayingPath')) {
      router.push('/$kNowPlayingPath');
    }
  }
  if (isMobile) {
    NowPlayingMobileNotifier.instance.showNowPlayingBar();
    if (Configuration.instance.nowPlayingDisplayUponPlay) {
      Future.delayed(
        MaterialRoute.kDefaultTransitionDuration,
        NowPlayingMobileNotifier.instance.maximizeNowPlayingBar,
      );
    }
  }
}

void mediaPlayerOnError(String error) {
  debugPrint('actions.dart: mediaPlayerOnError: $error');
  showMessage(
    router.routerDelegate.navigatorKey.currentContext!,
    Localization.instance.ERROR,
    error,
  );
}

void mediaPlayerUpdateCurrentOnUpdateCurrent(String uri) {
  debugPrint('actions.dart: mediaPlayerUpdateCurrentOnUpdateCurrent: $uri');
  if (AsyncFileImage.isFallback(uri)) {
    AsyncFileImage.reset(uri);
    MediaPlayer.instance.resetFlags();
    NowPlayingColorPaletteNotifier.instance.resetCurrent();
  }
}

void mediaPlayerSetExclusiveAudioOnError() {
  debugPrint('actions.dart: mediaPlayerSetExclusiveAudioOnError');
  showMessage(
    router.routerDelegate.navigatorKey.currentContext!,
    Localization.instance.ERROR,
    Localization.instance.CROSSFADE_EXCLUSIVE_AUDIO_ERROR,
  );
}

void mediaPlayerSetCrossfadeDurationOnError() {
  debugPrint('actions.dart: mediaPlayerSetCrossfadeDurationOnError');
  showMessage(
    router.routerDelegate.navigatorKey.currentContext!,
    Localization.instance.ERROR,
    Localization.instance.CROSSFADE_EXCLUSIVE_AUDIO_ERROR,
  );
}

void mediaPlayerSetCrossfadeDurationPlayerReset() {
  debugPrint('actions.dart: mediaPlayerSetCrossfadeDurationPlayerReset');
  NowPlayingColorPaletteNotifier.instance.clear();
  if (isDesktop) {
    if (router.location.startsWith('/$kNowPlayingPath')) {
      router.go('/');
    }
  }
  if (isMobile) {
    // HACK:
    Future.delayed(
      const Duration(seconds: 1),
      () {
        NowPlayingMobileNotifier.instance.hideBottomNavigationBar();
        NowPlayingMobileNotifier.instance.showBottomNavigationBar();
      },
    );
  }
}

void subscriptionNotifierOnSubscriptionActivate(SubscriptionState state) async {
  debugPrint('actions.dart: subscriptionNotifierOnSubscriptionActivate: $state');
  _lock.synchronized(() async {
    if (!Configuration.instance.mediaLibraryArtistImages) {
      await Configuration.instance.set(mediaLibraryArtistImages: true);
      router.routerDelegate.navigatorKey.currentContext!.read<ArtistImageNotifier>().clear();
    }
  });
}

void subscriptionNotifierOnSubscriptionUpdate(SubscriptionState state) async {
  debugPrint('actions.dart: subscriptionNotifierOnSubscriptionUpdate: $state');
  await Future.delayed(const Duration(seconds: 5));
  _lock.synchronized(() async {
    if (state is SubscriptionValid) return;
    if (MediaPlayer.instance.state.crossfadeDuration != Duration.zero) {
      await MediaPlayer.instance.setExclusiveAudio(false);
      await MediaPlayer.instance.setCrossfadeDuration(Duration.zero);
    }
    if (Configuration.instance.mediaLibraryArtistImages) {
      await Configuration.instance.set(mediaLibraryArtistImages: false);
      router.routerDelegate.navigatorKey.currentContext!.read<ArtistImageNotifier>().clear();
    }
  });
}
