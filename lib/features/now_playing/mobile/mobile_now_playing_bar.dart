import 'package:material_ui/material_ui.dart';

import 'package:harmonoid/features/now_playing/mobile/m2_mobile_now_playing_bar.dart';
import 'package:harmonoid/features/now_playing/mobile/m3_mobile_now_playing_bar.dart';
import 'package:harmonoid/utils/rendering.dart';

class MobileNowPlayingBar extends StatelessWidget {
  const MobileNowPlayingBar({super.key});

  @override
  Widget build(BuildContext context) {
    if (isMaterial3) {
      return const M3MobileNowPlayingBar();
    }
    if (isMaterial2) {
      return const M2MobileNowPlayingBar();
    }
    throw UnimplementedError();
  }
}
