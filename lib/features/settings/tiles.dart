import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/error/error_logger.dart';
import '../../core/error/error_record.dart';
import '../../core/hooks/user_feedback.dart';
import '../../core/router/navigation.dart';
import '../../core/router/routes.dart';
import '../../core/ui/feedback.dart';
import '../../core/util/launcher.dart';
import '../../l10n/app_localizations.dart';
import '../ledger/providers/ledger_providers.dart';
import 'widgets/accent_tile.dart';
import 'widgets/language_tile.dart';
import 'widgets/text_scale_tile.dart';
import 'widgets/theme_mode_tile.dart';

/// A titled group of rows on the Settings screen.
class SettingsSection {
  const SettingsSection({required this.title, required this.tiles});

  final String title;
  final List<Widget> tiles;
}

/// The Settings screen's content, assembled here rather than inline in the
/// screen.
///
/// This is the seam a feature extends: a brick that adds a settings row adds a
/// section here instead of editing the screen's build method, so two features
/// can be added without touching the same lines.
List<SettingsSection> settingsSections(BuildContext context, WidgetRef ref) {
  final l10n = AppLocalizations.of(context);
  final feedback = ref.watch(userFeedbackProvider);

  return [
    SettingsSection(
      title: l10n.settingsAppearance,
      tiles: const [AccentTile(), ThemeModeTile(), TextScaleTile()],
    ),
    SettingsSection(
      title: l10n.settingsGeneral,
      tiles: [
        const LanguageTile(),
        ListTile(
          leading: const Icon(Icons.restore_outlined),
          title: Text(l10n.resetDemoDataTitle),
          subtitle: Text(l10n.resetDemoDataSubtitle),
          onTap: () async {
            final confirmed = await context.confirm(
              title: l10n.resetDemoDataTitle,
              message: l10n.resetDemoDataConfirm,
              confirmLabel: l10n.actionConfirm,
              cancelLabel: l10n.actionCancel,
              isDestructive: true,
            );
            if (!confirmed || !context.mounted) return;
            ref.read(ledgerNotifierProvider.notifier).resetDemoData();
            context.toast(l10n.resetDemoDataToast);
          },
        ),
      ],
    ),
    SettingsSection(
      title: l10n.settingsAbout,
      tiles: [
        // Only when a feedback package is installed: see
        // core/hooks/user_feedback.dart. A row that does nothing is
        // worse than no row.
        if (feedback.isAvailable)
          ListTile(
            leading: const Icon(Icons.feedback_outlined),
            title: Text(l10n.settingsFeedback),
            subtitle: Text(l10n.settingsFeedbackSubtitle),
            onTap: () => feedback.request(context),
          ),
        // Rebuilds itself as errors arrive, so the row shows a count
        // without Settings having to watch anything.
        ValueListenableBuilder<List<ErrorRecord>>(
          valueListenable: ErrorLogger.instance.records,
          builder: (context, records, _) => ListTile(
            leading: Icon(
              Icons.bug_report_outlined,
              color: records.isEmpty
                  ? null
                  : Theme.of(context).colorScheme.error,
            ),
            title: Text(l10n.settingsDiagnostics),
            subtitle: Text(
              records.isEmpty
                  ? l10n.settingsDiagnosticsNone
                  : l10n.settingsDiagnosticsBody(records.length),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.pushTo(Routes.diagnostics),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.info_outline),
          title: Text(l10n.aboutTitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.pushTo(Routes.about),
        ),
        ListTile(
          leading: const Icon(Icons.share_outlined),
          title: Text(l10n.aboutShare),
          subtitle: Text(l10n.aboutShareSubtitle),
          onTap: () => Launcher.shareApp(l10n.aboutShareMessage),
        ),
        ListTile(
          leading: const Icon(Icons.star_outline),
          title: Text(l10n.aboutRate),
          subtitle: Text(l10n.aboutRateSubtitle),
          onTap: () => Launcher.openStoreListing(),
        ),
      ],
    ),
  ];
}
