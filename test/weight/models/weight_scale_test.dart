//
//  pushlog
//  weight_scale_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:glados/glados.dart';
import 'package:pushlog/weight/models/data/weight_settings.dart';
import 'package:pushlog/weight/models/weight_math.dart';
import 'package:pushlog/weight/models/weight_scale.dart';
import 'package:pushlog/weight/models/weight_sharing.dart';

void main() {
  test('reads what people type, comma or point', () {
    const scale = WeightScale(WeightUnit.kg);
    expect(scale.read('82.4'), 824);
    expect(scale.read('82,4'), 824);
    expect(scale.read(' 82 '), 820);
    expect(scale.read('0.2'), isNull);
    expect(scale.read('900'), isNull);
    expect(scale.read('eighty'), isNull);
    expect(scale.format(824), '82.4 kg');
    expect(const WeightScale(WeightUnit.lb).format(1817), '181.7 lb');
  });

  Glados2(any.choose(WeightUnit.values), any.intInRange(0, 12000)).test(
    'a weight survives being shown, typed back and stored',
    (unit, step) {
      final scale = WeightScale(unit);
      final tenths = scale.lowest + step;
      if (tenths > scale.highest) return;
      expect(scale.read(scale.number(tenths)), tenths);
      final grams = scale.gramsOf(tenths);
      expect(grams, inInclusiveRange(minWeightGrams, maxWeightGrams));
      expect(scale.tenthsOf(grams), tenths);
    },
  );

  Glados(any.choose(WeightSharing.values)).test(
    'what friends can see is exactly what was picked',
    (sharing) {
      const before = WeightSettings(unit: WeightUnit.lb, goal: WeightGoal.gain);
      final after = sharing.applyTo(before);
      expect(WeightSharing.of(after), sharing);
      expect(after.unit, before.unit);
      expect(after.goal, before.goal);
      expect(WeightSharing.nothing.applyTo(after).shareLatestWeight, isFalse);
    },
  );
}
