//
//  pushlog
//  memory_storage.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:mocktail/mocktail.dart';
import 'package:pushlog/core/services/storage_service.dart';

/// What one run of the app can reach of a phone's storage.
class MemoryStorage extends Fake implements StorageService {
  MemoryStorage(this.disk);

  /// Outlives the app.
  final Map<String, String> disk;

  /// Once the app is closed, nothing it was still busy with is written.
  bool isClosed = false;

  @override
  String? getString(String key) => disk[key];

  @override
  Future<bool> setString(String key, String value) async {
    if (!isClosed) disk[key] = value;
    return !isClosed;
  }

  @override
  Future<bool> remove(String key) async {
    if (!isClosed) disk.remove(key);
    return !isClosed;
  }
}
