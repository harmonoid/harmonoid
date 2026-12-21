import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:harmonoid/localization/localization.dart';
import 'package:harmonoid/features/update/state/update_notifier.dart';
import 'package:harmonoid/features/update/update.dart';
import 'package:harmonoid/utils/rendering.dart';

class UpdateButton extends StatelessWidget {
  const UpdateButton({super.key});

  Widget _buildDesktopLayout(BuildContext context) {
    return Consumer<UpdateNotifier>(
      builder: (context, updateNotifier, _) {
        final manualUpdateRelease = updateNotifier.manualUpdateRelease;
        if (manualUpdateRelease != null) {
          return _buildDesktopChip(
            avatar: const Icon(Icons.download),
            text: Localization.instance.UPDATE_AVAILABLE,
            tooltip: Localization.instance.UPDATE_AVAILABLE_TOOLTIP.replaceAll('"VERSION"', manualUpdateRelease.tagName),
            onPressed: () => showUpdate(context, manualUpdateRelease),
          );
        }
        final desktopAutoUpdater = updateNotifier.desktopAutoUpdater;
        if (desktopAutoUpdater == null) {
          return const SizedBox.shrink();
        }
        return ListenableBuilder(
          listenable: Listenable.merge([desktopAutoUpdater.downloadedVersion, desktopAutoUpdater.downloadProgress]),
          builder: (context, _) {
            final downloadedVersion = desktopAutoUpdater.downloadedVersion.value;
            if (downloadedVersion != null) {
              return _buildDesktopChip(
                avatar: const Icon(Icons.restart_alt),
                text: Localization.instance.RESTART_TO_UPDATE,
                tooltip: Localization.instance.RESTART_TO_UPDATE_TOOLTIP.replaceAll('"VERSION"', 'v$downloadedVersion'),
                onPressed: () async {
                  try {
                    await desktopAutoUpdater.restart();
                  } catch (exception, stacktrace) {
                    debugPrint(exception.toString());
                    debugPrint(stacktrace.toString());
                  }
                },
              );
            }
            final downloadProgress = desktopAutoUpdater.downloadProgress.value;
            if (downloadProgress != null) {
              return _buildDesktopChip(
                avatar: CircularProgressIndicator(
                  // Spins while the downloaded update is verified & extracted
                  value: downloadProgress == 1.0 ? null : downloadProgress,
                  strokeWidth: 2.0,
                  // Same size as the icons
                  padding: const EdgeInsets.all(2.0),
                  strokeAlign: CircularProgressIndicator.strokeAlignInside,
                  backgroundColor: Theme.of(context).dividerColor,
                ),
                text: Localization.instance.DOWNLOADING_UPDATE,
              );
            }
            return const SizedBox.shrink();
          },
        );
      },
    );
  }

  Widget _buildTabletLayout(BuildContext context) {
    throw UnimplementedError();
  }

  Widget _buildMobileLayout(BuildContext context) {
    return Consumer<UpdateNotifier>(
      builder: (context, updateNotifier, _) {
        final manualUpdateRelease = updateNotifier.manualUpdateRelease;
        if (manualUpdateRelease != null) {
          return IconButton(
            onPressed: () => showUpdate(context, manualUpdateRelease),
            tooltip: Localization.instance.UPDATE_AVAILABLE,
            icon: const Badge(child: Icon(Icons.download)),
            iconSize: 20.0,
            splashRadius: 18.0,
            color: Theme.of(context).appBarTheme.actionsIconTheme?.color,
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildDesktopChip({required Widget avatar, required String text, String? tooltip, VoidCallback? onPressed}) {
    // Without onPressed, the chip keeps the enabled look but takes no input
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: IgnorePointer(
        ignoring: onPressed == null,
        child: ExcludeFocus(
          excluding: onPressed == null,
          child: ActionChip(
            onPressed: onPressed ?? () {},
            tooltip: tooltip,
            avatar: avatar,
            label: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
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
