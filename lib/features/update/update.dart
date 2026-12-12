import 'package:material_ui/material_ui.dart';

import 'package:harmonoid/features/update/update_dialog.dart';

Future<bool> showUpdate(BuildContext context) async {
  final result = await showDialog<bool?>(
    context: context,
    barrierDismissible: false,
    builder: (context) => const UpdateDialog(),
  );
  return result ?? false;
}
