import 'package:adaptive_layouts/adaptive_layouts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:identity/identity.dart';
import 'package:provider/provider.dart';
import 'package:system_fonts/system_fonts.dart';

import 'package:harmonoid/core/configuration/configuration.dart';
import 'package:harmonoid/core/media_player/media_player.dart';
import 'package:harmonoid/extensions/string.dart';
import 'package:harmonoid/state/lyrics/lyrics_notifier.dart';
import 'package:harmonoid/utils/rendering.dart';

class NowPlayingLyrics extends StatefulWidget {
  final ValueNotifier<bool>? selectionModeNotifier;
  const NowPlayingLyrics({super.key, this.selectionModeNotifier});

  @override
  State<NowPlayingLyrics> createState() => _NowPlayingLyricsState();
}

class _NowPlayingLyricsState extends State<NowPlayingLyrics> {
  String? _fontFamily;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final fontFamily = Configuration.instance.lyricsViewFontFamily;
        if (SystemFonts().getFontList().contains(fontFamily)) {
          _fontFamily = await SystemFonts().loadFont(fontFamily);
        }
      } catch (exception, stacktrace) {
        debugPrint(exception.toString());
        debugPrint(stacktrace.toString());
      }
      _fontFamily ??= '';
      setState(() {});
    });
  }

  void Function(int)? _onLyricTap(LyricsNotifier lyricsNotifier) {
    if (lyricsNotifier.lyrics.isEmpty) return null;
    return (i) {
      if (i >= 0 && i < lyricsNotifier.lyrics.length) {
        lyricsNotifier.setIndex(i);
        MediaPlayer.instance.seek(Duration(milliseconds: lyricsNotifier.lyrics[i].timestamp - (lyricsNotifier.offset?.inMilliseconds ?? 0)) + const Duration(milliseconds: 100));
      }
    };
  }

  Widget _buildDesktopLayout(BuildContext context, bool access) {
    return AnimatedOpacity(
      curve: Curves.easeInOut,
      opacity: _fontFamily == null ? 0.0 : 1.0,
      duration: Theme.of(context).extension<AnimationDuration>()?.fast ?? Duration.zero,
      child: Consumer<LyricsNotifier>(
        builder: (context, lyricsNotifier, _) {
          final lyricsList = lyricsNotifier.lyrics.map((e) => e.text).toList();
          final subscriptsList = lyricsNotifier.translation.map((e) => e.text).toList();
          return LyricsView(
            selectionModeNotifier: widget.selectionModeNotifier,
            index: lyricsNotifier.index,
            lyrics: lyricsList,
            subscripts: subscriptsList,
            onLyricTap: _onLyricTap(lyricsNotifier),
            padding: const EdgeInsets.only(left: 32.0, right: 32.0),
            focusedTextStyle: Theme.of(context).textTheme.displayLarge?.copyWith(
              color: Configuration.instance.lyricsViewColor,
              fontSize: Configuration.instance.lyricsViewFocusedFontSize,
              height: Configuration.instance.lyricsViewFocusedLineHeight,
              fontFamily: _fontFamily?.nullIfBlank(),
            ),
            unfocusedTextStyle: Theme.of(context).textTheme.displayLarge?.copyWith(
              color: Configuration.instance.lyricsViewColor,
              fontSize: Configuration.instance.lyricsViewUnfocusedFontSize,
              height: Configuration.instance.lyricsViewUnfocusedLineHeight,
              fontFamily: _fontFamily?.nullIfBlank(),
            ),
            focusedBorderColor: Configuration.instance.lyricsViewBorderColor,
            unfocusedBorderColor: Configuration.instance.lyricsViewBorderColor,
            textAlign: Configuration.instance.lyricsViewTextAlign,
            alignment: Alignment.center,
            viewportWidth: 1920.0 * 1.0,
            viewportHeight: 1080.0 * 0.6,
            lyricsAccess: access,
            onLyricsAccessRequested: () => SubscriptionDialog.show(context),
            onLyricsAccessDismissed: () => lyricsNotifier.dismissDesktopLyricsGate(),
          );
        },
      ),
    );
  }

  Widget _buildTabletLayout(BuildContext context, bool access) {
    throw UnimplementedError();
  }

  Widget _buildMobileLayout(BuildContext context, bool access) {
    return AnimatedOpacity(
      curve: Curves.easeInOut,
      opacity: _fontFamily == null ? 0.0 : 1.0,
      duration: Theme.of(context).extension<AnimationDuration>()?.fast ?? Duration.zero,
      child: Consumer<LyricsNotifier>(
        builder: (context, lyricsNotifier, _) {
          final lyricsList = lyricsNotifier.lyrics.map((e) => e.text).toList();
          final subscriptsList = lyricsNotifier.translation.map((e) => e.text).toList();
          return LyricsView(
            selectionModeNotifier: widget.selectionModeNotifier,
            index: lyricsNotifier.index,
            lyrics: lyricsList,
            subscripts: subscriptsList,
            onLyricTap: _onLyricTap(lyricsNotifier),
            padding: EdgeInsets.only(
              left: 16.0,
              right: 16.0,
              top: MediaQuery.sizeOf(context).height * -0.1,
            ),
            focusedTextStyle: Theme.of(context).textTheme.displayLarge?.copyWith(
              color: Configuration.instance.lyricsViewColor,
              fontSize: Configuration.instance.lyricsViewFocusedFontSize,
              height: Configuration.instance.lyricsViewFocusedLineHeight,
              fontFamily: _fontFamily?.nullIfBlank(),
            ),
            unfocusedTextStyle: Theme.of(context).textTheme.displayLarge?.copyWith(
              color: Configuration.instance.lyricsViewColor,
              fontSize: Configuration.instance.lyricsViewUnfocusedFontSize,
              height: Configuration.instance.lyricsViewUnfocusedLineHeight,
              fontFamily: _fontFamily?.nullIfBlank(),
            ),
            focusedBorderColor: Configuration.instance.lyricsViewBorderColor,
            unfocusedBorderColor: Configuration.instance.lyricsViewBorderColor,
            textAlign: access ? Configuration.instance.lyricsViewTextAlign : TextAlign.center,
            alignment: Alignment.center,
            viewportWidth: MediaQuery.sizeOf(context).width,
            viewportHeight: MediaQuery.sizeOf(context).height,
            lyricsAccess: access,
            onLyricsAccessRequested: () => SubscriptionDialog.show(context),
            onLyricsAccessDismissed: () => Navigator.of(context).pop(),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<SubscriptionNotifier, TrialNotifier>(
      builder: (context, subscriptionNotifier, trialNotifier, _) {
        final access = hasValidSubscriptionOrTrial(subscriptionNotifier.state, trialNotifier.trialTokenValid);
        if (isDesktop) {
          return _buildDesktopLayout(context, access);
        }
        if (isTablet) {
          return _buildTabletLayout(context, access);
        }
        if (isMobile) {
          return _buildMobileLayout(context, access);
        }
        throw UnimplementedError();
      },
    );
  }
}
