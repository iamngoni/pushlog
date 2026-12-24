//
//  pushlog
//  ruler_physics.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

/// Scrolls like any list, but always comes to rest on a tick.
class RulerPhysics extends ScrollPhysics {
  const RulerPhysics({required this.step, super.parent});

  /// Between two ticks.
  final double step;

  @override
  RulerPhysics applyTo(ScrollPhysics? ancestor) =>
      RulerPhysics(step: step, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    final free = super.createBallisticSimulation(position, velocity);
    if (position.outOfRange) return free;

    final landing = free?.x(double.infinity) ?? position.pixels;
    final target = ((landing / step).round() * step).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    final tolerance = toleranceFor(position);
    final distance = (target - position.pixels).abs();
    if (distance < tolerance.distance && velocity.abs() < tolerance.velocity) {
      return null;
    }
    // A flick coasts to its tick. Anything slower is pulled onto one.
    if (velocity.abs() < step * 12 || distance < step) {
      return SpringSimulation(
        spring,
        position.pixels,
        target,
        velocity,
        tolerance: tolerance,
      );
    }
    return FrictionSimulation.through(
      position.pixels,
      target,
      velocity,
      tolerance.velocity * velocity.sign,
    );
  }

  @override
  bool get allowImplicitScrolling => false;
}
