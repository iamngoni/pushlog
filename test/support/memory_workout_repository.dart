//
//  pushlog
//  memory_workout_repository.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:dartz/dartz.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pushlog/core/models/data/application_error.dart';
import 'package:pushlog/workout/models/data/workout_snapshot.dart';
import 'package:pushlog/workout/models/repos/abs/workout_repository.dart';

/// A training log that lasts as long as the test does.
class MemoryWorkoutRepository extends Fake implements WorkoutRepository {
  MemoryWorkoutRepository([this.snapshot = const WorkoutSnapshot()]);

  WorkoutSnapshot snapshot;

  @override
  Future<Either<ApplicationError, WorkoutSnapshot>> loadFromPhone() async =>
      Right(snapshot);

  @override
  Future<Either<ApplicationError, WorkoutSnapshot>> loadSnapshot() async =>
      Right(snapshot);

  @override
  Future<Either<ApplicationError, WorkoutSnapshot>> saveSnapshot(
    WorkoutSnapshot snapshot,
  ) async => Right(this.snapshot = snapshot);
}
