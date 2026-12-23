//
//  pushlog
//  pictures.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/painting.dart';
import 'package:pushlog/core/configs/app_theme.dart';

import 'picture.dart';

/// What the listings show, in order. The first three are all most people
/// see.
const List<Picture> pictures = [
  Picture(
    '1-today',
    page: 'today',
    title: 'Every push-up\nleaves a mark',
    detail: 'The deeper you go, the taller it stands.',
    theme: AppTheme.finished,
    ground: Color(0xFFC8F135),
  ),
  Picture(
    '2-counting',
    page: 'counting-down',
    title: 'Put your phone\ndown. It counts.',
    detail: 'The camera picture never leaves your phone.',
  ),
  Picture(
    '3-review',
    page: 'review',
    title: 'See how deep\nyou really went',
    detail: 'Rep by rep, from the first to the last.',
  ),
  Picture(
    '4-plan',
    page: 'plan',
    title: 'A plan for the\ndays you have',
    detail: 'It starts from your best set and builds.',
  ),
  Picture(
    '5-done',
    page: 'today-done',
    title: 'Finish, and the\npage turns lime',
    detail: 'Then rest. That’s in the plan too.',
    theme: AppTheme.dark,
    ground: Color(0xFF14160E),
  ),
  Picture(
    '6-history',
    page: 'history',
    title: 'Look back on\nevery set',
    detail: 'Months of them, drawn to the same scale.',
  ),
  Picture(
    '7-friends',
    page: 'friends',
    title: 'Friends train in\nthe next lane',
    detail: 'Only people you accept can see your reps.',
  ),
  Picture(
    '8-weight',
    page: 'weight',
    title: 'Your weight,\nabove your reps',
    detail: 'Private, unless you choose to share it.',
  ),
];
