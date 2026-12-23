//
//  pushlog
//  best_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:freezed_annotation/freezed_annotation.dart';

part 'best_test.freezed.dart';
part 'best_test.g.dart';

/// How many push-ups someone managed in a row, and when.
@freezed
abstract class BestTest with _$BestTest {
  const factory BestTest({required DateTime date, required int reps}) =
      _BestTest;

  factory BestTest.fromJson(Map<String, dynamic> json) =>
      _$BestTestFromJson(json);
}
