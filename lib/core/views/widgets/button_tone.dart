//
//  pushlog
//  button_tone.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

/// How loudly a button speaks.
enum ButtonTone {
  /// The one thing to do next. At most one on a page.
  main,

  /// Available, and not pushing itself forward.
  quiet,

  /// Removes something, on the page that offers it.
  remove,

  /// Removes something, on the sheet that has just explained what is lost.
  removeForGood,
}
