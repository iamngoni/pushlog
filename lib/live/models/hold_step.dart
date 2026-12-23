//
//  pushlog
//  hold_step.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

enum HoldStep {
  /// Nothing to hold yet: no face, or the phone is not on the floor.
  wait,

  /// They moved. Measure the top again from where they are now.
  measureAgain,

  /// Holding. Keep going.
  hold,

  /// Held for long enough.
  start,
}
