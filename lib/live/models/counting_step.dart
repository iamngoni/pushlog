//
//  pushlog
//  counting_step.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

/// Where someone is between opening the counter and leaving it.
enum CountingStep {
  /// Waiting for the camera.
  opening,

  /// Putting the phone down and getting over it.
  position,

  counting,

  /// Checking the set before it is saved.
  review,

  /// Kept. The page can close.
  saved,

  /// Thrown away, or there was nothing to keep. The page can close.
  dropped,
}
