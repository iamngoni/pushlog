import 'package:dartz/dartz.dart';
import 'package:pushlog/core/models/data/application_error.dart';
import 'package:pushlog/workout/models/data/workout_snapshot.dart';

abstract class WorkoutRepository {
  /// What is on this phone. Answers at once, with or without signal.
  Future<Either<ApplicationError, WorkoutSnapshot>> loadFromPhone();

  /// What is on this phone together with what is on the server.
  Future<Either<ApplicationError, WorkoutSnapshot>> loadSnapshot();

  Future<Either<ApplicationError, WorkoutSnapshot>> saveSnapshot(
    WorkoutSnapshot snapshot,
  );

  /// Clears everything on this phone, at once. Saving what this gives back
  /// clears it everywhere else.
  Future<Either<ApplicationError, WorkoutSnapshot>> resetSnapshot();

  /// Clears this phone's copy for [uid] only. Deleting an account calls this
  /// once the server has let go of its own copy, when nobody is signed in to
  /// reset anything.
  Future<Either<ApplicationError, Unit>> clearLocal({required String uid});

  Future<Either<ApplicationError, String>> exportJson();
}
