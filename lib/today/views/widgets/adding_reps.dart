//
//  pushlog
//  adding_reps.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:math' as math;

import 'package:pushlog/core/views/widgets/rep_marks_geometry.dart';
import 'package:pushlog/today/models/set_lane.dart';
import 'package:pushlog/workout/models/data/rep_mark.dart';

/// Works out what the sets look like with a few more reps in them, and which
/// rep is under a finger.
class AddingReps {
  const AddingReps({required this.lanes, required this.adding});

  final List<SetLane> lanes;

  /// Reps about to be added by hand. Nothing is saved yet.
  final int adding;

  int get perSet => lanes.first.target;

  int get done => lanes.fold(0, (total, lane) => total + lane.done.length);

  /// The most that can be added before every set is full.
  int get room => lanes.length * perSet - done;

  int get left => math.max(0, room - adding);

  /// Where the handle stands: on the set being filled.
  int get activeSet {
    final last = lanes.length - 1;
    final rep = adding > 0 ? done + adding - 1 : done;
    return math.min(rep ~/ perSet, last);
  }

  /// Reps standing in the set at [index], the new ones included.
  int filledIn(int index) => (done + adding - index * perSet).clamp(0, perSet);

  /// The set at [index] as it would be.
  List<RepMark> marksIn(int index) {
    final lane = lanes[index];
    final filled = filledIn(index);
    return [
      ...lane.done,
      for (var rep = lane.done.length; rep < filled; rep++) RepMark.byHand,
      for (var rep = math.max(filled, lane.done.length); rep < perSet; rep++)
        RepMark.toGo,
    ];
  }

  /// How far the colour of a set holding [reps] runs, given that its marks
  /// stand [side] in from the edges of a lane [width] wide.
  double fillWidth(int reps, {required double width, required double side}) {
    if (reps <= 0) return 0;
    if (reps >= perSet) return width;
    final marks = marksFor(width: width, side: side);
    return side + (marks.xOf(reps - 1) + marks.markWidth + marks.xOf(reps)) / 2;
  }

  RepMarksGeometry marksFor({required double width, required double side}) =>
      RepMarksGeometry.fit(width: width - side * 2, sets: [perSet]);

  /// How many reps to add so that the set at [index] is filled up to [x].
  int addingUpTo(
    double x, {
    required int index,
    required double width,
    required double side,
  }) {
    final marks = marksFor(width: width, side: side);
    var reps = 0;
    while (reps < perSet && side + marks.xOf(reps) + marks.markWidth / 2 <= x) {
      reps++;
    }
    return (index * perSet + reps - done).clamp(0, room);
  }
}
