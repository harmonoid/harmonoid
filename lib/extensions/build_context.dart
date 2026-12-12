import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

/// Extensions for [BuildContext].
extension BuildContextExtensions on BuildContext {
  /// Location.
  String get location => GoRouterState.of(this).fullPath!;
}
