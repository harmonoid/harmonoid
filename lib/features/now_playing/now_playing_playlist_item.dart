import 'package:adaptive_layouts/adaptive_layouts.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_library/media_library.dart';
import 'package:provider/provider.dart';

import 'package:harmonoid/core/media_player/media_player.dart';
import 'package:harmonoid/extensions/list.dart';
import 'package:harmonoid/extensions/playable.dart';
import 'package:harmonoid/extensions/string.dart';
import 'package:harmonoid/features/media_library/utils/rendering.dart';
import 'package:harmonoid/features/media_library/utils/constants.dart';
import 'package:harmonoid/utils/rendering.dart';
import 'package:harmonoid/utils/widgets.dart';

class NowPlayingPlaylistItem extends StatelessWidget {
  final int listIndex;
  final int playableIndex;
  final double width;
  final double height;

  const NowPlayingPlaylistItem({
    super.key,
    required this.listIndex,
    required this.playableIndex,
    required this.width,
    required this.height,
  });

  Widget _buildDesktopLayout(BuildContext context) {
    return Consumer<MediaPlayer>(
      builder: (context, mediaPlayer, _) {
        final i = playableIndex - mediaPlayer.state.index;
        final playable = mediaPlayer.state.playables[playableIndex];
        return SizedBox(
          height: height,
          width: double.infinity,
          child: Stack(
            children: [
              Positioned.fill(
                child: InkWell(
                  onTap: () => mediaPlayer.jump(playableIndex),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Row(
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          alignment: Alignment.center,
                          width: height * 1.5,
                          child: playableIndex == mediaPlayer.state.index
                              ? MusicAnimation(
                                  width: height / 2.0,
                                  height: height / 2.0,
                                )
                              : AutoSizeText(
                                  '${i > 0 ? '+' : ''}$i',
                                  maxLines: 1,
                                  minFontSize: 1.0,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                        ),
                        const VerticalDivider(width: 1.0),
                        Expanded(
                          child: Container(
                            alignment: Alignment.centerLeft,
                            width: height,
                            padding: const EdgeInsets.symmetric(horizontal: 8.0),
                            child: IgnorePointer(
                              child: Text(
                                playable.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ),
                          ),
                        ),
                        const VerticalDivider(width: 1.0),
                        Expanded(
                          child: Container(
                            alignment: Alignment.centerLeft,
                            width: height,
                            padding: const EdgeInsets.symmetric(horizontal: 8.0),
                            child: TappableText(
                              text: playable.subtitle
                                  .ifEmpty([''])
                                  .map(
                                    (e) => TappableTextData(
                                      text: e.nullIfBlank() ?? kDefaultArtist,
                                      onTap: () => navigateToArtist(context, ArtistLookupKey(artist: e)),
                                    ),
                                  )
                                  .toList(),
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ),
                        ),
                        const VerticalDivider(width: 1.0),
                        ReorderableDragStartListener(
                          index: listIndex,
                          child: MouseRegion(
                            cursor: SystemMouseCursors.resizeUpDown,
                            child: Container(
                              width: height,
                              height: height,
                              color: Colors.transparent,
                              alignment: Alignment.center,
                              child: const Icon(Icons.drag_handle),
                            ),
                          ),
                        ),
                        const VerticalDivider(width: 1.0),
                        InkWell(
                          onTap: mediaPlayer.state.playables.length > 1
                              ? () {
                                  if (mediaPlayer.state.playables.length > 1) {
                                    mediaPlayer.remove(playableIndex);
                                  }
                                }
                              : null,
                          child: Container(
                            width: height,
                            height: height,
                            color: Colors.transparent,
                            alignment: Alignment.center,
                            child: const Icon(Icons.remove),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1.0),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTabletLayout(BuildContext context) {
    throw UnimplementedError();
  }

  Widget _buildMobileLayout(BuildContext context) {
    return Consumer<MediaPlayer>(
      builder: (context, mediaPlayer, _) {
        final i = playableIndex - mediaPlayer.state.index;
        final playable = mediaPlayer.state.playables[playableIndex];
        return Material(
          color: Colors.transparent,
          child: Column(
            children: [
              InkWell(
                onTap: () => mediaPlayer.jump(playableIndex),
                child: SizedBox(
                  height: height,
                  width: double.infinity,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(width: 8.0),
                      Container(
                        width: height - 16.0,
                        height: height,
                        alignment: Alignment.center,
                        child: playableIndex == mediaPlayer.state.index
                            ? const MusicAnimation(width: 20.0, height: 20.0)
                            : AutoSizeText(
                                '${i > 0 ? '+' : ''}$i',
                                maxLines: 1,
                                minFontSize: 1.0,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 18.0),
                              ),
                      ),
                      const SizedBox(width: 8.0),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              playable.displayTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            if (playable.displaySubtitle.isNotEmpty)
                              Text(
                                playable.displaySubtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16.0),
                      IconButton(
                        onPressed: mediaPlayer.state.playables.length > 1
                            ? () {
                                if (mediaPlayer.state.playables.length > 1) {
                                  mediaPlayer.remove(playableIndex);
                                }
                              }
                            : null,
                        icon: const Icon(Icons.remove),
                      ),
                      const SizedBox(width: 8.0),
                    ],
                  ),
                ),
              ),
              const Divider(height: 1.0),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isDesktop) {
      return _buildDesktopLayout(context);
    }
    if (isTablet) {
      return _buildTabletLayout(context);
    }
    if (isMobile) {
      return _buildMobileLayout(context);
    }
    throw UnimplementedError();
  }
}
