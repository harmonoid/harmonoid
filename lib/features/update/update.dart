import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:harmonoid/features/update/models/github_release.dart';
import 'package:harmonoid/features/update/state/update_notifier.dart';
import 'package:harmonoid/features/update/update_dialog.dart';
import 'package:harmonoid/localization/localization.dart';

Future<bool> showUpdate(BuildContext context, GithubRelease release) async {
  final result = await showDialog<bool?>(
    context: context,
    barrierDismissible: false,
    builder: (context) => UpdateDialog(
      title: Localization.instance.UPDATE_AVAILABLE,
      release: release,
      actions: [
        TextButton(
          onPressed: () {
            context.read<UpdateNotifier>().manualDownload();
            context.pop(true);
          },
          child: Text(Localization.instance.OK),
        ),
        TextButton(
          onPressed: () => context.pop(false),
          child: Text(Localization.instance.CANCEL),
        ),
      ],
    ),
  );
  return result ?? false;
}
