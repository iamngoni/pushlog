//
//  pushlog
//  button_size.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:pushlog/core/configs/app_radius.dart';

enum ButtonSize {
  large(height: 60, radius: AppRadius.button, text: 19, icon: 22),
  medium(height: 52, radius: AppRadius.button, text: 18, icon: 18),
  small(height: 44, radius: AppRadius.smallButton, text: 16.5, icon: 16);

  const ButtonSize({
    required this.height,
    required this.radius,
    required this.text,
    required this.icon,
  });

  final double height;
  final double radius;
  final double text;
  final double icon;
}
