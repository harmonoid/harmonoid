import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:media_library/media_library.dart';
import 'package:provider/provider.dart';

import 'package:harmonoid/extensions/go_router.dart';
import 'package:harmonoid/routing/router.dart';
import 'package:harmonoid/routing/models/genre_path_extra.dart';
import 'package:harmonoid/routing/models/artist_path_extra.dart';
import 'package:harmonoid/routing/models/album_path_extra.dart';
import 'package:harmonoid/routing/utils/constants.dart';
import 'package:harmonoid/third_party/palette_generator.dart';
import 'package:harmonoid/utils/dimensions.dart';
import 'package:harmonoid/utils/rendering.dart';

final ValueNotifier<Set<Track>> mediaLibrarySelectedTracks = ValueNotifier<Set<Track>>({});

BuildContext? mediaLibraryAlbumOpenContainerBuildContext;
BuildContext? mediaLibraryArtistOpenContainerBuildContext;
BuildContext? mediaLibraryGenreOpenContainerBuildContext;
bool mediaLibrarySearchViewVisible = false;

Future<void> navigateToAlbum(BuildContext context, AlbumLookupKey key) async {
  final album = context.read<MediaLibrary>().lookupAlbum(key);
  if (album != null) {
    final tracks = await context.read<MediaLibrary>().tracksFromAlbum(album);

    List<Color>? palette;
    if (isMaterial2) {
      final result = await PaletteGenerator.fromImageProvider(
        cover(item: album, cacheWidth: 20),
      );
      palette = result.colors?.toList();
    }

    await precacheImage(cover(item: album, cacheWidth: kCoverCacheWidth), context);

    _sanitizeContext(context).push(
      '/$kMediaLibraryPath/$kAlbumPath',
      extra: AlbumPathExtra(
        album: album,
        tracks: tracks,
        palette: palette,
      ),
    );
  }
}

Future<void> navigateToArtist(BuildContext context, ArtistLookupKey key) async {
  final artist = context.read<MediaLibrary>().lookupArtist(key);
  if (artist != null) {
    final [tracks, featuredTracks, albums] = await Future.wait([
      context.read<MediaLibrary>().tracksFromArtist(artist),
      context.read<MediaLibrary>().featuredTracksFromArtist(artist),
      context.read<MediaLibrary>().albumsFromArtist(artist),
    ]);

    List<Color>? palette;
    if (isMaterial2) {
      final result = await PaletteGenerator.fromImageProvider(
        cover(item: artist, cacheWidth: 20),
      );
      palette = result.colors?.toList();
    }

    await precacheImage(cover(item: artist, cacheWidth: kCoverCacheWidth), context);

    _sanitizeContext(context).push(
      '/$kMediaLibraryPath/$kArtistPath',
      extra: ArtistPathExtra(
        artist: artist,
        tracks: tracks as List<Track>,
        featuredTracks: featuredTracks as List<Track>,
        albums: albums as List<Album>,
        palette: palette,
      ),
    );
  }
}

Future<void> navigateToGenre(BuildContext context, GenreLookupKey key) async {
  final genre = context.read<MediaLibrary>().lookupGenre(key);
  if (genre != null) {
    final tracks = await context.read<MediaLibrary>().tracksFromGenre(genre);

    // NOTE: Palette is not used for genres.
    // List<Color>? palette;
    // if (isMaterial2) {
    //   final result = await PaletteGenerator.fromImageProvider(cover(item: genre, cacheWidth: 20));
    //   palette = result.colors?.toList();
    // }

    _sanitizeContext(context).push(
      '/$kMediaLibraryPath/$kGenrePath',
      extra: GenrePathExtra(
        genre: genre,
        tracks: tracks,
        palette: null,
      ),
    );
  }
}

BuildContext _sanitizeContext(BuildContext context) {
  bool shouldPop() {
    try {
      return !router.location.startsWith('/$kMediaLibraryPath');
    } catch (_) {
      return true;
    }
  }

  final ctx = router.routerDelegate.navigatorKey.currentContext!;

  if (shouldPop()) {
    while (ctx.canPop()) {
      ctx.pop();
    }
  }

  return ctx;
}
