//
//  pushlog
//  app_icons.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';

/// Phosphor icons, cut down to the ones the app draws.
///
/// Outlines are for tabs you are not on. Bold is for small arrows and signs
/// that would vanish at a regular weight. Solid is for things: a phone, a
/// flag, a heart, the tab you are on.
abstract final class AppIcons {
  static const String _regular = 'PushlogIcons';
  static const String _bold = 'PushlogIconsBold';
  static const String _solid = 'PushlogIconsFill';

  static const IconData today = IconData(0xe10a, fontFamily: _regular);
  static const IconData history = IconData(0xe152, fontFamily: _regular);
  static const IconData friends = IconData(0xe68e, fontFamily: _regular);
  static const IconData you = IconData(0xe4c2, fontFamily: _regular);

  static const IconData todaySolid = IconData(0xe10a, fontFamily: _solid);
  static const IconData historySolid = IconData(0xe152, fontFamily: _solid);
  static const IconData friendsSolid = IconData(0xe68e, fontFamily: _solid);
  static const IconData youSolid = IconData(0xe4c2, fontFamily: _solid);

  static const IconData right = IconData(
    0xe13a,
    fontFamily: _bold,
    matchTextDirection: true,
  );
  static const IconData left = IconData(
    0xe138,
    fontFamily: _bold,
    matchTextDirection: true,
  );
  static const IconData up = IconData(0xe13c, fontFamily: _bold);
  static const IconData down = IconData(0xe136, fontFamily: _bold);
  static const IconData plus = IconData(0xe3d4, fontFamily: _bold);
  static const IconData minus = IconData(0xe32a, fontFamily: _bold);
  static const IconData check = IconData(0xe182, fontFamily: _bold);
  static const IconData close = IconData(0xe4f6, fontFamily: _bold);
  static const IconData search = IconData(0xe30c, fontFamily: _bold);
  static const IconData addFriend = IconData(0xe4d0, fontFamily: _bold);
  static const IconData share = IconData(0xeaf0, fontFamily: _bold);
  static const IconData slide = IconData(0xeb06, fontFamily: _bold);
  static const IconData more = IconData(0xe1fe, fontFamily: _bold);
  static const IconData again = IconData(0xe038, fontFamily: _bold);

  static const IconData phoneCamera = IconData(0xe1e2, fontFamily: _solid);
  static const IconData lock = IconData(0xe308, fontFamily: _solid);
  static const IconData heart = IconData(0xe2a8, fontFamily: _solid);
  static const IconData flag = IconData(0xe244, fontFamily: _solid);
  static const IconData wall = IconData(0xe688, fontFamily: _solid);
  static const IconData done = IconData(0xe184, fontFamily: _solid);
  static const IconData clear = IconData(0xe4f8, fontFamily: _solid);
  static const IconData problem = IconData(0xe4e2, fontFamily: _solid);
  static const IconData info = IconData(0xe2ce, fontFamily: _solid);
  static const IconData apple = IconData(0xe516, fontFamily: _solid);
  static const IconData pause = IconData(0xe39e, fontFamily: _solid);
  static const IconData play = IconData(0xe3d0, fontFamily: _solid);
  static const IconData hand = IconData(0xe57e, fontFamily: _solid);
  static const IconData backedUp = IconData(0xe1b0, fontFamily: _solid);
  static const IconData notBackedUp = IconData(0xe1b6, fontFamily: _solid);
  static const IconData watch = IconData(0xe4e6, fontFamily: _solid);
  static const IconData camera = IconData(0xe10e, fontFamily: _solid);
}
