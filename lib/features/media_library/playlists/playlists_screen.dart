import 'package:material_ui/material_ui.dart';
import 'package:media_library/media_library.dart' hide FileSystemMediaLibrary;
import 'package:provider/provider.dart';

import 'package:harmonoid/features/media_library/playlists/playlist_item.dart';
import 'package:harmonoid/features/media_library/state/media_library_scroll_view_builder_data_provider.dart';
import 'package:harmonoid/utils/dimensions.dart';

class PlaylistsScreen extends StatefulWidget {
  const PlaylistsScreen({super.key});

  @override
  State<PlaylistsScreen> createState() => PlaylistsScreenState();
}

class PlaylistsScreenState extends State<PlaylistsScreen> {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, _) {
        return Scaffold(
          resizeToAvoidBottomInset: false,
          body: Consumer<MediaLibrary>(
            builder: (context, mediaLibrary, _) {
              return ListView.separated(
                separatorBuilder: (context, i) => const Divider(height: 1.0),
                itemCount: mediaLibrary.playlists.playlists.length,
                itemBuilder: (context, i) {
                  return PlaylistItem(
                    playlist: mediaLibrary.playlists.playlists[i],
                  );
                },
                padding: MediaLibraryScrollViewBuilderDataProvider(context).padding + EdgeInsets.only(top: margin),
              );
            },
          ),
        );
      },
    );
  }
}
