//
//  pushlog
//  weight_words.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/weight/models/data/weight_settings.dart';
import 'package:pushlog/weight/models/weight_math.dart';

/// `Down 1.3 kg`, or `down 1.3 kg` partway through a sentence.
String weightChangeWords(
  int grams,
  WeightUnit unit,
  AppLocalizations l10n, {
  bool isSentence = true,
}) {
  final amount = formatWeight(grams.abs(), unit);
  // Goes by what is shown. A change of 30 grams reads as "0.0 kg".
  final isSame = gramsToDisplay(grams.abs(), unit) == 0;
  final words = isSame
      ? l10n.weightSame
      : grams < 0
      ? l10n.weightDown(amount)
      : l10n.weightUp(amount);
  if (isSentence) return words;
  return words.substring(0, 1).toLowerCase() + words.substring(1);
}
