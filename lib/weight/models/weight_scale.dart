//
//  pushlog
//  weight_scale.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:pushlog/weight/models/data/weight_settings.dart';
import 'package:pushlog/weight/models/weight_math.dart';

/// Reads and writes a weight the way a bathroom scale shows one: whole
/// tenths of a kilogram or a pound.
class WeightScale {
  const WeightScale(this.unit);

  final WeightUnit unit;

  double get _gramsPerTenth => switch (unit) {
    WeightUnit.kg => gramsPerKilogram / 10,
    WeightUnit.lb => gramsPerPound / 10,
  };

  /// The lightest and heaviest the server will take.
  int get lowest => (minWeightGrams / _gramsPerTenth).ceil();
  int get highest => (maxWeightGrams / _gramsPerTenth).floor();

  /// Where to start someone who has never logged a weight.
  int get usual => switch (unit) {
    WeightUnit.kg => 750,
    WeightUnit.lb => 1650,
  };

  int tenthsOf(int grams) =>
      (grams / _gramsPerTenth).round().clamp(lowest, highest);

  int gramsOf(int tenths) => displayToGrams(tenths / 10, unit);

  /// What was typed, or null when it is not a weight anyone could have.
  int? read(String text) {
    final value = parseWeight(text);
    if (value == null || !value.isFinite) return null;
    final tenths = (value * 10).round();
    return tenths < lowest || tenths > highest ? null : tenths;
  }

  /// `82.4`
  String number(int tenths) => (tenths / 10).toStringAsFixed(1);

  /// `82.4 kg`
  String format(int tenths) =>
      '${number(tenths)} ${unit == WeightUnit.kg ? 'kg' : 'lb'}';
}
