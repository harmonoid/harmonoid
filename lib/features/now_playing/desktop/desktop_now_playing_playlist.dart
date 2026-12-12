import 'package:adaptive_layouts/adaptive_layouts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:harmonoid/core/media_player/media_player.dart';
import 'package:harmonoid/localization/localization.dart';
import 'package:harmonoid/features/now_playing/now_playing_playlist_item.dart';
import 'package:harmonoid/utils/dimensions.dart';
import 'package:harmonoid/utils/widgets.dart';

class DesktopNowPlayingPlaylist extends StatefulWidget {
  const DesktopNowPlayingPlaylist({super.key});

  static Future<void> show(BuildContext context) async {
    await showDialog(
      context: context,
      useRootNavigator: true,
      builder: (ctx) => const SlideOnEnter(
        child: Center(
          child: DesktopNowPlayingPlaylist(),
        ),
      ),
    );
  }

  @override
  State<DesktopNowPlayingPlaylist> createState() => _DesktopNowPlayingPlaylistState();
}

class _DesktopNowPlayingPlaylistState extends State<DesktopNowPlayingPlaylist> with ScrollControllerMixin {
  late final ScrollController _scrollController = getScrollController(
    'desktop-now-playing-playlist',
    initialScrollOffset: () {
      final index = MediaPlayer.instance.state.index;
      final mixOffset = MediaPlayer.instance.state.mixOffset;
      // If current track is after mix, add 1 to account for mix header in the list
      final adjustedIndex = mixOffset != null && index >= mixOffset ? index + 1 : index;
      return adjustedIndex * kDesktopLinearTileHeight;
    }(),
  );

  @override
  Widget build(BuildContext context) {
    return Consumer<MediaPlayer>(
      builder: (context, mediaPlayer, _) {
        return Container(
          width: kDesktopCenteredLayoutWidth,
          height: kDesktopCenteredLayoutWidth * 3.0 / 4.0,
          margin: const EdgeInsets.all(32.0),
          child: Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        Localization.instance.NOW_PLAYING,
                        style: Theme.of(context).dialogTheme.titleTextStyle,
                      ),
                      const SizedBox(height: 4.0),
                      Text(
                        mediaPlayer.state.playables.length == 1 ? Localization.instance.ONE_TRACK : Localization.instance.N_TRACKS.replaceAll('"N"', mediaPlayer.state.playables.length.toString()),
                        style: Theme.of(context).dialogTheme.contentTextStyle,
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1.0),
                Expanded(
                  child: Material(
                    color: Colors.transparent,
                    child: ReorderableListView.builder(
                      buildDefaultDragHandles: false,
                      onReorderItem: (from, to) {
                        // Undo the framework correction: media_kit move takes the raw index.
                        if (from <= to) to++;
                        if (from != to) {
                          if (mediaPlayer.state.mixOffset != null) {
                            final mixOffset = mediaPlayer.state.mixOffset!;
                            if (from == mixOffset) return;
                            if (from > mixOffset) from--;
                            if (to > mixOffset) to--;
                          }
                          mediaPlayer.move(from, to);
                        }
                      },
                      scrollController: _scrollController,
                      itemCount: mediaPlayer.state.playables.length + 1,
                      itemExtent: kDesktopLinearTileHeight,
                      itemBuilder: (context, listIndex) {
                        if ((mediaPlayer.state.mixOffset == null && listIndex == mediaPlayer.state.playables.length) ||
                            (mediaPlayer.state.mixOffset != null && listIndex == mediaPlayer.state.mixOffset!)) {
                          return Column(
                            key: const ValueKey('Mix'),
                            children: [
                              SubHeader(
                                Localization.instance.MIX,
                                height: kDesktopLinearTileHeight - 1.0,
                                leading: const Icon(Icons.shuffle),
                                trailing: Expanded(
                                  child: Align(
                                    alignment: Alignment.centerRight,
                                    child: Switch(
                                      value: mediaPlayer.state.mixOffset != null,
                                      onChanged: (value) => mediaPlayer.mixOrUnmix(),
                                    ),
                                  ),
                                ),
                              ),
                              const Divider(height: 1.0, thickness: 1.0),
                            ],
                          );
                        }
                        if (mediaPlayer.state.mixOffset != null) {
                          if (listIndex > mediaPlayer.state.mixOffset!) {
                            final playableIndex = listIndex - 1;
                            return NowPlayingPlaylistItem(
                              key: ValueKey((playableIndex, mediaPlayer.state.playables[playableIndex])),
                              listIndex: listIndex,
                              playableIndex: playableIndex,
                              width: double.infinity,
                              height: kDesktopLinearTileHeight,
                            );
                          }
                        }

                        return NowPlayingPlaylistItem(
                          key: ValueKey((listIndex, mediaPlayer.state.playables[listIndex])),
                          listIndex: listIndex,
                          playableIndex: listIndex,
                          width: double.infinity,
                          height: kDesktopLinearTileHeight,
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
