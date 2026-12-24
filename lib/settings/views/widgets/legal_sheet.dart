//
//  pushlog
//  legal_sheet.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:pushlog/app/app_routes.dart';
import 'package:pushlog/core/configs/app_layout.dart';
import 'package:pushlog/core/configs/app_theme.dart';
import 'package:pushlog/core/configs/app_type.dart';
import 'package:pushlog/core/services/external_links.dart';
import 'package:pushlog/core/services/open_link.dart';
import 'package:pushlog/core/views/widgets/ledger_row.dart';
import 'package:pushlog/l10n/l10n.dart';
import 'package:pushlog/settings/views/pages/licences_page.dart';

/// The small print, all in one place.
class LegalSheet extends StatelessWidget {
  const LegalSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppLayout.side,
        6,
        AppLayout.side,
        12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.legal,
              style: AppType.number(38, color: theme.ink),
            ),
          ),
          const SizedBox(height: 6),
          for (final (label, uri) in [
            (l10n.privacyPolicy, PushlogLinks.privacy),
            (l10n.termsOfUse, PushlogLinks.terms),
            (l10n.legalDelete, PushlogLinks.deleteAccount),
          ])
            LedgerRow(
              label: label,
              onTap: () => unawaited(openLink(context, uri)),
            ),
          LedgerRow(
            label: l10n.legalLicences,
            hasRule: false,
            onTap: () => unawaited(
              AppRoutes.push<void>(context, (_) => const LicencesPage()),
            ),
          ),
        ],
      ),
    );
  }
}
