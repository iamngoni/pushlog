//
//  pushlog
//  rep_kind.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

/// How the app knows about a rep.
enum RepKind {
  /// Seen by the camera, with its depth.
  measured,

  /// Seen by the camera in a version that did not save depth yet.
  counted,

  /// Added by hand.
  byHand,

  /// Planned, and not done.
  toGo,
}
