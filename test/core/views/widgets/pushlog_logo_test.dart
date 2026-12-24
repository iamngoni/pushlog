//
//  pushlog
//  pushlog_logo_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/24.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pushlog/core/views/widgets/pushlog_logo.dart';
import 'package:pushlog/core/views/widgets/pushlog_logo_painter.dart';

void main() {
  testWidgets('the mark is as high as asked for, in its own shape', (
    tester,
  ) async {
    const ink = Color(0xFF14170C);
    await tester.pumpWidget(
      const Center(child: PushlogLogo(height: 56.7, color: ink)),
    );

    final mark = find.byType(PushlogLogo);
    expect(tester.getSize(mark).height, 56.7);
    expect(tester.getSize(mark).width, closeTo(61.4, 0.001));
    expect(mark, paints..path(color: ink));
  });

  test('nothing in the mark is cut off by its box', () {
    final box = Offset.zero & PushlogLogoPainter.box;
    for (final corner in [
      ...PushlogLogoPainter.tick,
      ...PushlogLogoPainter.shorterRep,
      ...PushlogLogoPainter.tallerRep,
    ]) {
      expect(box.inflate(0.001).contains(corner), isTrue, reason: '$corner');
    }
  });
}
