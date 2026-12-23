//
//  pushlog
//  licences_page.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:pushlog/app/app_routes.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/views/widgets/ledger_row.dart';
import 'package:pushlog/core/views/widgets/loading_marks.dart';
import 'package:pushlog/core/views/widgets/page_header.dart';
import 'package:pushlog/core/views/widgets/pushlog_page.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/settings/views/pages/licence_page.dart';

/// Everything open source that Pushlog is built with.
class LicencesPage extends StatefulWidget {
  const LicencesPage({super.key});

  @override
  State<LicencesPage> createState() => _LicencesPageState();
}

class _LicencesPageState extends State<LicencesPage> {
  final ValueNotifier<Map<String, List<LicenseEntry>>?> packages =
      ValueNotifier(null);

  @override
  void initState() {
    super.initState();
    unawaited(load());
  }

  Future<void> load() async {
    final found = <String, List<LicenseEntry>>{};
    await for (final entry in LicenseRegistry.licenses) {
      for (final name in entry.packages) {
        found.putIfAbsent(name, () => []).add(entry);
      }
    }
    if (!mounted) return;
    final names = found.keys.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    packages.value = {for (final name in names) name: found[name]!};
  }

  @override
  void dispose() {
    packages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    return PushlogPage(
      child: ValueListenableBuilder<Map<String, List<LicenseEntry>>?>(
        valueListenable: packages,
        builder: (context, found, _) {
          final names = found?.keys.toList() ?? const <String>[];
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(
              AppLayout.side,
              0,
              AppLayout.side,
              24,
            ),
            itemCount: names.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PageHeader(title: l10n.legalLicences),
                    const SizedBox(height: 12),
                    Text(
                      l10n.licencesHelp,
                      style: AppType.body(theme.ink2),
                    ),
                    const SizedBox(height: 6),
                    if (found == null)
                      const Padding(
                        padding: EdgeInsets.only(top: 60),
                        child: Center(child: LoadingMarks()),
                      ),
                  ],
                );
              }
              final name = names[index - 1];
              final entries = found![name]!;
              return LedgerRow(
                label: name,
                value: l10n.licencesCount(entries.length),
                quietValue: true,
                minHeight: 50,
                hasRule: index != names.length,
                onTap: () => unawaited(
                  AppRoutes.push<void>(
                    context,
                    (_) => LicencePage(name: name, entries: entries),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
