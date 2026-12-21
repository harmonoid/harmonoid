import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:harmonoid/localization/localization.dart';
import 'package:harmonoid/features/update/state/update_notifier.dart';
import 'package:harmonoid/features/update/update_button.dart';
import 'package:harmonoid/routing/utils/constants.dart';
import 'package:harmonoid/utils/widgets.dart';

class DesktopMediaLibrarySearchField extends StatefulWidget {
  const DesktopMediaLibrarySearchField({super.key});

  @override
  State<DesktopMediaLibrarySearchField> createState() => DesktopMediaLibrarySearchFieldState();
}

class DesktopMediaLibrarySearchFieldState extends State<DesktopMediaLibrarySearchField> {
  static final FocusNode focusNode = FocusNode();

  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    context.push(Uri(path: '/$kMediaLibraryPath/$kSearchPath', queryParameters: {kSearchArgQuery: _controller.text}).toString());
    // The pushed route takes the focus in its first frame
    await WidgetsBinding.instance.endOfFrame;
    focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UpdateNotifier>(
      builder: (context, updateNotifier, child) => ListenableBuilder(
        listenable: Listenable.merge([focusNode, _controller, updateNotifier.desktopAutoUpdater?.downloadedVersion, updateNotifier.desktopAutoUpdater?.downloadProgress]),
        builder: (context, child) {
          final desktopAutoUpdater = updateNotifier.desktopAutoUpdater;
          final hasUpdate = updateNotifier.manualUpdateRelease != null || desktopAutoUpdater?.downloadedVersion.value != null || desktopAutoUpdater?.downloadProgress.value != null;
          // The title bar has no room for both the update button & the search field
          final collapsed = hasUpdate && !focusNode.hasFocus && _controller.text.isEmpty;
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (collapsed) ...[
                const Flexible(child: UpdateButton()),
                IconButton(
                  tooltip: Localization.instance.SEARCH,
                  icon: const Icon(Icons.search),
                  iconSize: 20.0,
                  splashRadius: 18.0,
                  color: Theme.of(context).appBarTheme.actionsIconTheme?.color,
                  onPressed: focusNode.requestFocus,
                ),
              ],
              // Focusable while collapsed
              Offstage(
                offstage: collapsed,
                child: child,
              ),
            ],
          );
        },
        child: child,
      ),
      child: Container(
        height: 40.0,
        width: 280.0,
        margin: const EdgeInsets.only(right: 8.0),
        child: DefaultTextFormField(
          focusNode: focusNode,
          controller: _controller,
          onFieldSubmitted: (_) => _search(),
          style: Theme.of(context).textTheme.bodyMedium,
          textAlignVertical: TextAlignVertical.center,
          decoration: InputDecoration(
            isCollapsed: true,
            hintText: Localization.instance.SEARCH_BANNER_SUBTITLE,
            suffixIcon: GestureDetector(
              onTap: _search,
              child: Transform.rotate(
                angle: pi / 2,
                child: Tooltip(
                  message: Localization.instance.SEARCH,
                  child: Icon(
                    Icons.search,
                    size: 20.0,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
