import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:harmonoid/features/update/models/github_release.dart';
import 'package:harmonoid/features/update/update_dialog.dart';
import 'package:harmonoid/localization/localization.dart';

Future<bool> showWelcome(BuildContext context, GithubRelease release) async {
  final result = await showDialog<bool?>(
    context: context,
    barrierDismissible: false,
    builder: (context) => UpdateDialog(
      title: Localization.instance.WELCOME_TO_LATEST_VERSION,
      release: release,
      actions: [
        TextButton(
          onPressed: () => context.pop(true),
          child: Text(Localization.instance.OK),
        ),
      ],
    ),
  );
  return result ?? false;
}
