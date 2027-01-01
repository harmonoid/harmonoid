import 'package:adaptive_layouts/adaptive_layouts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_library/media_library.dart';
import 'package:provider/provider.dart';

import 'package:harmonoid/core/configuration/configuration.dart';
import 'package:harmonoid/core/media_player/media_player.dart';
import 'package:harmonoid/extensions/album.dart';
import 'package:harmonoid/localization/localization.dart';
import 'package:harmonoid/mappers/track.dart';
import 'package:harmonoid/features/media_library/albums/album_item.dart';
import 'package:harmonoid/features/media_library/artists/artist_image.dart';
import 'package:harmonoid/features/media_library/artists/state/artist_image_notifier.dart';
import 'package:harmonoid/features/media_library/utils/rendering.dart';
import 'package:harmonoid/features/media_library/media_library_menus.dart';
import 'package:harmonoid/features/media_library/utils/constants.dart';
import 'package:harmonoid/utils/constants.dart';
import 'package:harmonoid/utils/dimensions.dart';
import 'package:harmonoid/utils/rendering.dart';
import 'package:harmonoid/features/media_library/state/media_library_scroll_view_builder_data_provider.dart';

class ArtistScreen extends StatefulWidget {
  final Artist artist;
  final List<Track> tracks;
  final List<Track> featuredTracks;
  final List<Album> albums;
  final List<Color>? palette;
  const ArtistScreen({
    super.key,
    required this.artist,
    required this.tracks,
    required this.featuredTracks,
    required this.albums,
    this.palette,
  });

  @override
  State<ArtistScreen> createState() => _ArtistScreenState();
}

class _ArtistScreenState extends State<ArtistScreen> {
  static const Set<String> kSupportedImageFormats = {
    'JPG',
    'JPEG',
    'PNG',
    'WEBP',
    'GIF',
    'BMP',
    'TIF',
    'TIFF',
    'TGA',
  };

  late final _tracks = widget.tracks;
  late final _featuredTracks = widget.featuredTracks;
  late final _albums = widget.albums;
  TracksMenuProvider get _tracksMenuProvider => TracksMenuProvider(context, _tracks);
  String get _title => widget.artist.artist.isEmpty ? kDefaultArtist : widget.artist.artist;
  String get _subtitle => switch ((_tracks.length, _albums.length)) {
    (1, 1) => Localization.instance.ONE_ALBUM_ONE_TRACK,
    (_, 1) => Localization.instance.ONE_ALBUM_N_TRACKS.replaceAll('"N"', _tracks.length.toString()),
    (1, _) => Localization.instance.N_ALBUMS_ONE_TRACK.replaceAll('"N"', _albums.length.toString()),
    (_, _) => Localization.instance.M_ALBUMS_AND_N_TRACKS.replaceAll('"M"', _albums.length.toString()).replaceAll('"N"', _tracks.length.toString()),
  };

  Future<void> _editImage() async {
    final file = await pickFile(extensions: kSupportedImageFormats);
    if (file != null) {
      await context.read<ArtistImageNotifier>().setFile(widget.artist, file);
    }
  }

  Future<void> _removeImage() async {
    await context.read<ArtistImageNotifier>().removeFile(widget.artist);
  }

  Future<void> _refreshImage() async {
    await context.read<ArtistImageNotifier>().refreshFile(widget.artist);
  }

  @override
  Widget build(BuildContext context) {
    final tracks = [..._tracks, ..._featuredTracks];
    // Primary & featured tracks, each preceded by a null header row if featured tracks exist.
    final rows = [
      if (_featuredTracks.isNotEmpty) ...[
        null,
        ..._tracks,
        null,
        ..._featuredTracks,
      ] else
        ..._tracks,
    ];
    final featuredHeaderIndex = _tracks.length + 1;
    return HeroContentScreen(
      mergeHeroAndContent: false,
      palette: widget.palette,
      heroBuilder: (context) {
        if (isDesktop) {
          return Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Hero(
                  tag: widget.artist,
                  child: AspectRatio(
                    aspectRatio: 1.0,
                    child: Card(
                      margin: EdgeInsets.zero,
                      shape: const CircleBorder(),
                      elevation: Theme.of(context).cardTheme.elevation ?? kDefaultCardElevation,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: ClipOval(
                          child: ArtistImage(artist: widget.artist, cacheWidth: kCoverCacheWidth),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 0.0,
                  bottom: 0.0,
                  child: _buildActions(context),
                ),
              ],
            ),
          );
        }
        if (isMobile) {
          return Stack(
            children: [
              Positioned.fill(
                child: ArtistImage(artist: widget.artist, cacheWidth: kCoverCacheWidth),
              ),
              Positioned(
                left: 20.0,
                bottom: 20.0,
                child: _buildActions(context),
              ),
            ],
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
      },
      labels: {
        Icons.play_arrow: Localization.instance.PLAY_NOW,
        Icons.shuffle: Localization.instance.SHUFFLE,
        Icons.playlist_play: Localization.instance.PLAY_NEXT,
        Icons.playlist_add_check: Localization.instance.ADD_TO_NOW_PLAYING,
      },
      tabs: [Localization.instance.ALBUMS, Localization.instance.TRACKS],
      content: [
        ScrollViewBuilder(
          key: ValueKey(_albums.length),
          margin: margin,
          span: MediaLibraryScrollViewBuilderDataProvider(context).album.span,
          headerCount: 1,
          headerBuilder: (context, i, h) => const SizedBox.shrink(key: ValueKey('')),
          headerHeight: 0.0,
          itemCounts: [_albums.length],
          itemBuilder: (context, i, j, w, h) {
            return AlbumItem(
              key: _albums[j].scrollViewBuilderKey,
              album: _albums[j],
              width: w,
              height: h,
              outlined: true,
            );
          },
          itemWidth: MediaLibraryScrollViewBuilderDataProvider(context).album.itemWidth,
          itemHeight: MediaLibraryScrollViewBuilderDataProvider(context).album.itemHeight,
          padding: EdgeInsets.only(top: margin),
          displayHeaders: false,
          shrinkWrap: true,
          crossAxisAlignment: CrossAxisAlignment.start,
        ),
        ListItemTable(
          headerBuilder: (context, i, h) => Container(
            alignment: Alignment.centerLeft,
            height: h,
            padding: EdgeInsets.only(left: h + 8.0, right: 8.0),
            child: Text(
              i == 0 ? Localization.instance.PRIMARY : Localization.instance.FEATURED,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          isItemHeader: (i) => rows[i] == null,
          columns: [Localization.instance.TRACK, Localization.instance.ALBUM],
          itemCount: rows.length,
          itemBuilder: (context, i) => ListItemData(
            key: ValueKey(i.toString()),
            children: [
              rows[i]!.toTitleTappableText(),
              rows[i]!.toAlbumTappableText(context),
            ],
          ),
          leadingBuilder: (context, i) => rows[i]!.trackNumber == 0 ? kDefaultTrackNumber : rows[i]!.trackNumber,
          popupMenuBuilder: (context, i) => TrackMenuProvider(context, rows[i]!).getPopupMenuItems(),
          onItemPressed: (context, i) => MediaPlayer.instance.open(tracks.map((e) => e.toPlayable()), index: _featuredTracks.isEmpty ? i : (i < featuredHeaderIndex ? i - 1 : i - 2)),
          onPopupMenuItemSelected: (context, i, result) async {
            await TrackMenuProvider(context, rows[i]!).handlePopupMenuAction(
              result,
              recursivelyPopNavigatorOnDeleteIf: () => context.read<MediaLibrary>().tracksFromArtist(widget.artist).then((value) => value.isEmpty),
            );
            // NOTE: The track could've been deleted, so we need to check & update the list.
            final [tracks, featuredTracks] = await Future.wait([
              context.read<MediaLibrary>().tracksFromArtist(widget.artist),
              context.read<MediaLibrary>().featuredTracksFromArtist(widget.artist),
            ]);
            setState(() {
              _tracks
                ..clear()
                ..addAll(tracks);
              _featuredTracks
                ..clear()
                ..addAll(featuredTracks);
            });
          },
          showItemSelection: isDesktop || mediaLibrarySelectedTracks.value.isNotEmpty,
          isItemSelected: (i) => mediaLibrarySelectedTracks.value.contains(rows[i]!),
          onItemSelected: (context, i, value) {
            if (value) {
              mediaLibrarySelectedTracks.value = {...mediaLibrarySelectedTracks.value, rows[i]!};
            } else {
              mediaLibrarySelectedTracks.value = mediaLibrarySelectedTracks.value.difference({rows[i]!});
            }
          },
          itemSelectionChangeNotifier: mediaLibrarySelectedTracks,
        ),
      ],
    );
  }

  Widget _buildActions(BuildContext context) {
    if (!Configuration.instance.mediaLibraryArtistImages) {
      return const SizedBox.shrink();
    }
    return Row(
      spacing: 8.0,
      mainAxisSize: MainAxisSize.min,
      children: [
        Tooltip(
          message: Localization.instance.EDIT,
          child: InkWell(
            onTap: _editImage,
            borderRadius: BorderRadius.circular(32.0),
            child: Container(
              padding: const EdgeInsets.all(4.0),
              decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.black26),
              child: const Icon(Icons.edit, size: 16.0, color: Colors.white),
            ),
          ),
        ),
        Tooltip(
          message: Localization.instance.REMOVE,
          child: InkWell(
            onTap: _removeImage,
            borderRadius: BorderRadius.circular(32.0),
            child: Container(
              padding: const EdgeInsets.all(4.0),
              decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.black26),
              child: const Icon(Icons.close, size: 16.0, color: Colors.white),
            ),
          ),
        ),
        Tooltip(
          message: Localization.instance.REFRESH,
          child: InkWell(
            onTap: _refreshImage,
            borderRadius: BorderRadius.circular(32.0),
            child: Container(
              padding: const EdgeInsets.all(4.0),
              decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.black26),
              child: const Icon(Icons.refresh, size: 16.0, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}
