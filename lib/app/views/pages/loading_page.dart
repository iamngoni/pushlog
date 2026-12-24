//
//  pushlog
//  loading_page.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:pushlog/core/views/widgets/loading_marks.dart';
import 'package:pushlog/core/views/widgets/pushlog_page.dart';

/// Between opening the app and having something to show.
class LoadingPage extends StatelessWidget {
  const LoadingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PushlogPage(child: Center(child: LoadingMarks()));
  }
}
