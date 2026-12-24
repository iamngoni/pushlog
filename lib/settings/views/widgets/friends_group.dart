//
//  pushlog
//  friends_group.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/core/views/widgets/section_heading.dart';
import 'package:pushlog/injection.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/settings/services/alert_access.dart';
import 'package:pushlog/settings/views/widgets/switch_row.dart';
import 'package:pushlog/weight/models/weight_sharing.dart';
import 'package:pushlog/weight/state/weight_cubit.dart';
import 'package:pushlog/workout/models/data/workout_preferences.dart';

/// What friends hear from someone, and what they hear about friends.
class FriendsGroup extends StatelessWidget {
  const FriendsGroup({required this.preferences, super.key});

  final WorkoutPreferences preferences;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final weight = context.watch<WeightCubit>();
    final sharing = WeightSharing.of(weight.state.settings);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(l10n.friendsTitle),
        SwitchRow(
          label: l10n.alertLead,
          detail: l10n.alertLeadHelp,
          isOn: preferences.competitionNotificationsEnabled,
          onChanged: ({required isOn}) => getIt<AlertAccess>().change(
            context,
            isOn: isOn,
            apply: (now) => now.copyWith(competitionNotificationsEnabled: isOn),
          ),
        ),
        SwitchRow(
          label: l10n.shareWeight,
          detail: sharing == WeightSharing.changeAndWeight
              ? l10n.shareWeightAll
              : l10n.shareWeightHelp,
          hasRule: false,
          isOn: sharing != WeightSharing.nothing,
          onChanged: ({required isOn}) => weight.updateSettings(
            (isOn ? WeightSharing.change : WeightSharing.nothing).applyTo(
              weight.state.settings,
            ),
          ),
        ),
      ],
    );
  }
}
