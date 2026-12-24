//
//  pushlog
//  bundled_licences.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Adds the typefaces and icons to the app's list of licences.
///
/// Packages bring their own. These are plain files in the app, so nobody
/// else would mention them.
void registerBundledLicences() {
  LicenseRegistry.addLicense(() async* {
    for (final (name, file) in const [
      ('Barlow', 'assets/fonts/Barlow-OFL.txt'),
      ('Phosphor Icons', 'assets/fonts/Phosphor-LICENSE.txt'),
    ]) {
      yield LicenseEntryWithLineBreaks(
        [name],
        await rootBundle.loadString(file),
      );
    }
  });
}
