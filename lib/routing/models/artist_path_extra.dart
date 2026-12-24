import 'package:material_ui/material_ui.dart';
import 'package:media_library/media_library.dart';

class ArtistPathExtra {
  final Artist artist;
  final List<Track> tracks;
  final List<Track> featuredTracks;
  final List<Album> albums;
  final List<Color>? palette;

  const ArtistPathExtra({
    required this.artist,
    required this.tracks,
    required this.featuredTracks,
    required this.albums,
    required this.palette,
  });
}
