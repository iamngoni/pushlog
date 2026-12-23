//
//  pushlog
//  screen_reader_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/demo_app.dart';
import '../../support/demo_services.dart';
import '../../support/fonts.dart';
import '../../support/page_tester.dart';
import '../../support/pages.dart';

/// Everything a screen reader would stop at.
Iterable<SemanticsData> stops(SemanticsNode node) sync* {
  if (!node.isInvisible) yield node.getSemanticsData();
  if (node.mergeAllDescendantsIntoThisNode) return;
  final children = <SemanticsNode>[];
  node.visitChildren((child) {
    children.add(child);
    return true;
  });
  for (final child in children) {
    yield* stops(child);
  }
}

/// Goes through every page there is the way someone who cannot see it does.
void main() {
  setUpAll(loadFonts);
  setUp(prepareServices);

  for (final screen in pages) {
    testWidgets('${screen.name} can be used without seeing it', (tester) async {
      final handle = tester.ensureSemantics();
      // Tall enough for every page to be seen whole. A row that is half
      // scrolled away would pass for one too small to tap.
      await tester.open(DemoApp(screen), size: const Size(402, 2600));
      await screen.then?.call(tester);

      final root = tester
          .binding
          .renderViews
          .first
          .owner!
          .semanticsOwner!
          .rootSemanticsNode!;
      for (final stop in stops(root)) {
        final lines = stop.label.split('\n');
        expect(
          lines.toSet(),
          hasLength(lines.length),
          reason: 'says something twice: ${lines.join(' / ')}',
        );
      }
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      handle.dispose();
    });
  }
}
