import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pushlog/app/app_routes.dart';
import 'package:pushlog/core/configs/app_haptics.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/utils/calendar.dart';
import 'package:pushlog/core/utils/format.dart';
import 'package:pushlog/core/views/widgets/big_number.dart';
import 'package:pushlog/core/views/widgets/button_tone.dart';
import 'package:pushlog/core/views/widgets/fitting_text.dart';
import 'package:pushlog/core/views/widgets/lock_note.dart';
import 'package:pushlog/core/views/widgets/pushlog_button.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/weight/models/data/weight_settings.dart';
import 'package:pushlog/weight/models/weight_math.dart';
import 'package:pushlog/weight/models/weight_scale.dart';
import 'package:pushlog/weight/models/weight_sharing.dart';
import 'package:pushlog/weight/state/weight_cubit.dart';
import 'package:pushlog/weight/views/widgets/weight_ruler.dart';

/// Today's weight, slid into place or typed.
class LogWeightSheet extends StatefulWidget {
  const LogWeightSheet({super.key});

  @override
  State<LogWeightSheet> createState() => _LogWeightSheetState();
}

class _LogWeightSheetState extends State<LogWeightSheet> {
  late final WeightCubit weight = context.read<WeightCubit>();
  late final WeightScale scale = WeightScale(weight.state.settings.unit);
  final DateTime today = DateTime.now();

  late final ValueNotifier<int> tenths = ValueNotifier(starting);
  final TextEditingController typed = TextEditingController();
  final ValueNotifier<bool> isTyping = ValueNotifier(false);
  final ValueNotifier<bool> isSaving = ValueNotifier(false);
  final ValueNotifier<String?> problem = ValueNotifier(null);

  late final Listenable anything = Listenable.merge([
    tenths,
    typed,
    isTyping,
    isSaving,
    problem,
  ]);

  /// Today's weight if there is one, else the last one, else a guess.
  int get starting {
    final entries = weight.state.entries;
    final latest = entries.isEmpty ? null : entries.last;
    return latest == null ? scale.usual : scale.tenthsOf(latest.weightGrams);
  }

  /// The weigh-in before today's.
  ({int tenths, DateTime day})? get before {
    final key = localDayKey(today);
    for (final entry in weight.state.entries.reversed) {
      if (entry.recordedOn.compareTo(key) >= 0) continue;
      final day = DateTime.tryParse(entry.recordedOn);
      if (day == null) continue;
      return (tenths: scale.tenthsOf(entry.weightGrams), day: day);
    }
    return null;
  }

  /// What would be saved now, or null when what was typed is not a weight.
  int? get value => isTyping.value ? scale.read(typed.text) : tenths.value;

  void type() {
    typed.value = TextEditingValue(
      text: scale.number(tenths.value),
      selection: TextSelection(
        baseOffset: 0,
        extentOffset: scale.number(tenths.value).length,
      ),
    );
    problem.value = null;
    isTyping.value = true;
  }

  void slide() {
    tenths.value = value ?? tenths.value;
    problem.value = null;
    isTyping.value = false;
  }

  Future<void> save() async {
    // A second tap would close the page under the sheet as well.
    if (isSaving.value) return;
    final l10n = context.l10n;
    final chosen = value;
    if (chosen == null) {
      AppHaptics.warn();
      problem.value = l10n.weightRange(
        scale.number(scale.lowest),
        scale.format(scale.highest),
      );
      return;
    }
    problem.value = null;
    isSaving.value = true;
    final isSaved = await weight.logToday(scale.gramsOf(chosen));
    if (!mounted) return;
    if (!isSaved) {
      AppHaptics.warn();
      isSaving.value = false;
      problem.value = l10n.weightNotSaved;
      return;
    }
    AppHaptics.commit();
    AppRoutes.close<void>(context);
  }

  String comparisonFor(int? chosen) {
    final l10n = context.l10n;
    final last = before;
    if (last == null || chosen == null) return l10n.weightSlideHint;
    final ago = daysBetween(last.day, today);
    final when = switch (ago) {
      1 => l10n.weightYesterday,
      <= 7 => l10n.weightLastDay(formatDayName(last.day)),
      _ => l10n.weightOnDay(formatShortDay(last.day)),
    };
    final change = chosen - last.tenths;
    if (change == 0) return l10n.weightSameAs(when);
    final amount = scale.format(change.abs());
    return change < 0
        ? l10n.weightLessThan(amount, when)
        : l10n.weightMoreThan(amount, when);
  }

  String get promise => switch (WeightSharing.of(weight.state.settings)) {
    WeightSharing.nothing => context.l10n.weightPrivate,
    WeightSharing.change => context.l10n.weightChangeOnly,
    WeightSharing.changeAndWeight => context.l10n.weightShared,
  };

  @override
  void dispose() {
    tenths.dispose();
    typed.dispose();
    isTyping.dispose();
    isSaving.dispose();
    problem.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    const side = EdgeInsets.symmetric(horizontal: AppLayout.side);
    return ListenableBuilder(
      listenable: anything,
      builder: (context, _) {
        final chosen = value;
        final wrong = problem.value;
        return SingleChildScrollView(
          padding: const EdgeInsets.only(top: 6, bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: side,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  spacing: 12,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.weightToday,
                        style: AppType.section(theme.ink),
                      ),
                    ),
                    Flexible(
                      child: FittingText(
                        [formatDay(today), formatDayBrief(today)],
                        style: AppType.meta(theme.ink2),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 42),
              Padding(
                padding: side,
                child: isTyping.value
                    ? buildField(theme)
                    : buildNumber(theme, tenths.value),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: side,
                child: Semantics(
                  liveRegion: wrong != null,
                  child: Text(
                    wrong ?? comparisonFor(chosen),
                    textAlign: TextAlign.center,
                    style: AppType.row(wrong == null ? theme.ink2 : theme.red),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (!isTyping.value) ...[
                WeightRuler(
                  tenths: tenths.value,
                  scale: scale,
                  last: before?.tenths,
                  onChanged: (next) {
                    problem.value = null;
                    tenths.value = next;
                  },
                ),
                const SizedBox(height: 31),
              ],
              Padding(padding: side, child: LockNote(promise, isCentred: true)),
              const SizedBox(height: 21),
              Padding(
                padding: side,
                child: Row(
                  children: [
                    Expanded(
                      flex: isTyping.value ? 150 : 116,
                      child: PushlogButton(
                        label: isTyping.value
                            ? l10n.weightUseRuler
                            : l10n.weightTypeIt,
                        tone: ButtonTone.quiet,
                        onPressed: isTyping.value ? slide : type,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: isTyping.value ? 202 : 236,
                      child: PushlogButton(
                        label: chosen == null
                            ? l10n.save
                            : l10n.weightSave(scale.format(chosen)),
                        isBusy: isSaving.value,
                        onPressed: () => unawaited(save()),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String get unitLabel =>
      scale.unit == WeightUnit.kg ? context.l10n.kg : context.l10n.lb;

  Widget buildNumber(AppTheme theme, int chosen) => ExcludeSemantics(
    child: Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            BigNumber(
              scale.number(chosen),
              size: 150,
              spacing: -2.4,
              color: theme.ink,
            ),
            const SizedBox(width: 9),
            BigNumber(unitLabel, size: 46, color: theme.ink2),
          ],
        ),
      ),
    ),
  );

  Widget buildField(AppTheme theme) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.baseline,
    textBaseline: TextBaseline.alphabetic,
    children: [
      Flexible(
        child: IntrinsicWidth(
          child: TextField(
            controller: typed,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            textAlign: TextAlign.center,
            cursorColor: theme.blue,
            cursorWidth: 3,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
              LengthLimitingTextInputFormatter(6),
            ],
            decoration: InputDecoration.collapsed(
              hintText: scale.number(scale.usual),
              hintStyle: AppType.number(
                96,
                color: theme.slotMark,
                height: 1,
              ),
            ),
            style: AppType.number(96, color: theme.ink, height: 1),
            onChanged: (_) => problem.value = null,
            onSubmitted: (_) => unawaited(save()),
          ),
        ),
      ),
      const SizedBox(width: 8),
      ExcludeSemantics(
        child: Text(
          unitLabel,
          textScaler: TextScaler.noScaling,
          style: AppType.number(46, color: theme.ink2, height: 1),
        ),
      ),
    ],
  );
}
