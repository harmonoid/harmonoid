import 'package:adaptive_layouts/adaptive_layouts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_library/media_library.dart';
import 'package:provider/provider.dart';

import 'package:harmonoid/core/media_player/media_player.dart';
import 'package:harmonoid/extensions/shape_border.dart';
import 'package:harmonoid/localization/localization.dart';
import 'package:harmonoid/mappers/track.dart';
import 'package:harmonoid/features/media_library/utils/rendering.dart';
import 'package:harmonoid/features/media_library/media_library_menus.dart';
import 'package:harmonoid/features/media_library/utils/constants.dart';
import 'package:harmonoid/utils/constants.dart';
import 'package:harmonoid/utils/dimensions.dart';
import 'package:harmonoid/utils/rendering.dart';

class AlbumScreen extends StatefulWidget {
  final Album album;
  final List<Track> tracks;
  final List<Color>? palette;

  const AlbumScreen({super.key, required this.album, required this.tracks, this.palette});

  @override
  State<AlbumScreen> createState() => _AlbumScreenState();
}

class _AlbumScreenState extends State<AlbumScreen> {
  late final _tracks = widget.tracks;

  TracksMenuProvider get _tracksMenuProvider => TracksMenuProvider(context, _tracks);
  String get _title => widget.album.album.isEmpty ? kDefaultAlbum : widget.album.album;
  String get _subtitle => isDesktop
      ? [
          widget.album.albumArtist.isEmpty ? kDefaultArtist : widget.album.albumArtist,
          '${widget.album.year == 0 ? kDefaultYear : widget.album.year}',
          _tracks.length == 1 ? Localization.instance.ONE_TRACK : Localization.instance.N_TRACKS.replaceAll('"N"', _tracks.length.toString()),
        ].join('\n')
      : [
          if (widget.album.albumArtist.isNotEmpty) widget.album.albumArtist,
          if (widget.album.year != 0) widget.album.year,
        ].join('\n');

  @override
  Widget build(BuildContext context) {
    return HeroContentScreen(
      mergeHeroAndContent: true,
      palette: widget.palette,
      heroBuilder: (context) {
        if (isDesktop) {
          return Stack(
            alignment: Alignment.center,
            children: [
              Hero(
                tag: widget.album,
                child: Card(
                  margin: EdgeInsets.zero,
                  color: Colors.white,
                  elevation: Theme.of(context).cardTheme.elevation ?? kDefaultCardElevation,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: ClipRRect(
                      clipBehavior: Clip.antiAlias,
                      borderRadius: Theme.of(context).cardTheme.shape?.subtractBorderRadius(BorderRadius.circular(8.0)) ?? BorderRadius.zero,
                      child: Image(
                        image: cover(item: widget.album, cacheWidth: kCoverCacheWidth),
                        fit: BoxFit.cover,
                        gaplessPlayback: true,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        }
        if (isMobile) {
          return Image(
            image: cover(item: widget.album, cacheWidth: kCoverCacheWidth),
            fit: BoxFit.cover,
            gaplessPlayback: true,
          );
        }
        throw UnimplementedError();
      },
      caption: kCaption,
      title: _title,
      subtitle: _subtitle,
      actions: {
        Icons.play_arrow: (_, _) => _tracksMenuProvider.play(_tracks),
        Icons.shuffle: (_, _) => _tracksMenuProvider.shuffle(_tracks),
        Icons.playlist_play: (_, _) => _tracksMenuProvider.playNext(_tracks),
        Icons.playlist_add_check: (_, _) => _tracksMenuProvider.addToNowPlaying(_tracks),
        Icons.delete: (_, _) => _tracksMenuProvider.delete(_tracks),
      },
      labels: {
        Icons.play_arrow: Localization.instance.PLAY_NOW,
        Icons.shuffle: Localization.instance.SHUFFLE,
        Icons.playlist_play: Localization.instance.PLAY_NEXT,
        Icons.playlist_add_check: Localization.instance.ADD_TO_NOW_PLAYING,
        Icons.delete: Localization.instance.DELETE,
      },
      tabs: [''],
      content: [
        ListItemTable(
          columns: [Localization.instance.TRACK, Localization.instance.ARTISTS],
          itemCount: _tracks.length,
          itemBuilder: (context, i) => ListItemData(
            key: ValueKey(i.toString()),
            children: [
              _tracks[i].toTitleTappableText(),
              _tracks[i].toArtistsTappableText(context),
            ],
          ),
          leadingBuilder: (context, i) => _tracks[i].trackNumber == 0 ? kDefaultTrackNumber : _tracks[i].trackNumber,
          popupMenuBuilder: (context, i) => TrackMenuProvider(context, _tracks[i]).getPopupMenuItems(),
          onItemPressed: (context, i) => MediaPlayer.instance.open(_tracks.map((e) => e.toPlayable()), index: i),
          onPopupMenuItemSelected: (context, i, result) async {
            await TrackMenuProvider(context, _tracks[i]).handlePopupMenuAction(
              result,
              recursivelyPopNavigatorOnDeleteIf: () => context.read<MediaLibrary>().tracksFromAlbum(widget.album).then((value) => value.isEmpty),
            );
            // NOTE: The track could've been deleted, so we need to check & update the list.
            final tracks = await context.read<MediaLibrary>().tracksFromAlbum(widget.album);
            setState(() {
              _tracks
                ..clear()
                ..addAll(tracks);
            });
          },
          showItemSelection: isDesktop || mediaLibrarySelectedTracks.value.isNotEmpty,
          isItemSelected: (i) => mediaLibrarySelectedTracks.value.contains(_tracks[i]),
          onItemSelected: (context, i, value) {
            if (value) {
              mediaLibrarySelectedTracks.value = {...mediaLibrarySelectedTracks.value, _tracks[i]};
            } else {
              mediaLibrarySelectedTracks.value = mediaLibrarySelectedTracks.value.difference({_tracks[i]});
            }
          },
          itemSelectionChangeNotifier: mediaLibrarySelectedTracks,
        ),
      ],
    );
  }
}
