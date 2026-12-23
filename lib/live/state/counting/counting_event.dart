//
//  pushlog
//  counting_event.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

part of 'counting_bloc.dart';

@freezed
sealed class CountingEvent with _$CountingEvent {
  /// The page opened, or the person wants to try the camera again.
  const factory CountingEvent.opened() = CountingOpened;

  const factory CountingEvent.phoneTurned({required bool isFlat}) =
      CountingPhoneTurned;

  /// The phone is propped up and they want to count anyway.
  const factory CountingEvent.tiltAccepted() = CountingTiltAccepted;

  const factory CountingEvent.frameSeen(FaceTrackingSnapshot frame) =
      CountingFrameSeen;

  const factory CountingEvent.watchReported(WatchStatus status) =
      CountingWatchReported;

  const factory CountingEvent.ticked() = CountingTicked;

  /// Measure the top of the rep again.
  const factory CountingEvent.measuredAgain() = CountingMeasuredAgain;

  /// Leave the camera out of it.
  const factory CountingEvent.byHandChosen() = CountingByHandChosen;

  const factory CountingEvent.repsAdded(int reps) = CountingRepsAdded;

  const factory CountingEvent.paused() = CountingPaused;

  const factory CountingEvent.resumed() = CountingResumed;

  const factory CountingEvent.ended() = CountingEnded;

  /// The count was put right before saving.
  const factory CountingEvent.countFixed(int reps) = CountingCountFixed;

  const factory CountingEvent.effortChosen(int effort) = CountingEffortChosen;

  /// Kept. [isHealthOn] is whether the person wants it in their health app.
  const factory CountingEvent.saved({required bool isHealthOn}) = CountingSaved;

  const factory CountingEvent.discarded() = CountingDiscarded;
}
