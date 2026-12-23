//
//  pushlog
//  day_stage.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

/// What Today is about, which decides the whole page.
enum DayStage {
  /// Sets are still to be done.
  training,

  /// Every planned rep is in. The page turns lime.
  done,

  /// The plan asks for nothing today.
  rest,

  /// The last week of the plan has gone by.
  planFinished,
}
