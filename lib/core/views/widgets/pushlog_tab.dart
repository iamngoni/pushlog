//
//  pushlog
//  pushlog_tab.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/configs/app_icons.dart';

enum PushlogTab {
  today(AppIcons.today, AppIcons.todaySolid),
  history(AppIcons.history, AppIcons.historySolid),
  friends(AppIcons.friends, AppIcons.friendsSolid),
  you(AppIcons.you, AppIcons.youSolid);

  const PushlogTab(this.icon, this.selectedIcon);

  final IconData icon;
  final IconData selectedIcon;
}
