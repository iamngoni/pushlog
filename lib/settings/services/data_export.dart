//
//  pushlog
//  data_export.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';

import 'package:pushlog/weight/models/repos/abs/weight_repository.dart';
import 'package:pushlog/weight/models/weight_export.dart';
import 'package:pushlog/workout/models/repos/abs/workout_repository.dart';
import 'package:share_plus/share_plus.dart';

/// Puts everything Pushlog knows about someone into one file and hands it
/// to the phone's share sheet.
class DataExport {
  const DataExport({required this.workouts, required this.weights});

  final WorkoutRepository workouts;
  final WeightRepository weights;

  static const String fileName = 'pushlog-export.json';

  /// The file's contents, or null when they could not be put together.
  Future<String?> contents() async {
    final exported = await workouts.exportJson();
    return exported.fold(
      (_) => null,
      (json) => json.isEmpty
          ? null
          : mergeWeightExport(json, weights.exportEntries()),
    );
  }

  /// False when there was nothing to share.
  Future<bool> share({Rect? origin}) async {
    final text = await contents();
    if (text == null) return false;
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            Uint8List.fromList(utf8.encode(text)),
            mimeType: 'application/json',
            name: fileName,
          ),
        ],
        fileNameOverrides: const [fileName],
        subject: fileName,
        sharePositionOrigin: origin,
      ),
    );
    return true;
  }
}
