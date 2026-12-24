//
//  pushlog
//  face_tracking_phase.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

enum FaceTrackingPhase {
  /// Nothing running.
  idle,

  /// Opening the camera.
  starting,

  /// No usable front camera on this device.
  unavailable,

  /// The user declined camera access.
  permissionDenied,

  /// Running, but no face over the phone yet.
  searching,

  /// A face is in frame; measuring the top of the rep.
  calibrating,

  /// Range locked. Waiting for the session to start.
  ready,

  /// Session live, reps counting.
  counting,

  /// Held by the user.
  paused,
}
