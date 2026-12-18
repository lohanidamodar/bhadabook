import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../providers/ledger_providers.dart';
import '../services/billing_calculator.dart';

/// Monthly expected vs. collected rent overview card.
class SummaryBanner extends StatelessWidget {
  const SummaryBanner({required this.summary, super.key});

  final LedgerSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    final progress = summary.totalExpected > 0
        ? (summary.totalCollected / summary.totalExpected).clamp(0.0, 1.0)
        : 0.0;

    return Card(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        side: BorderSide(
          color: scheme.outlineVariant,
          width: BorderWidths.hairline,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: Spacing.sm,
              runSpacing: Spacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Text(
                  '${l10n.ledgerSummaryTitle} · ${summary.billingMonthLabel}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  l10n.ledgerRoomsCount(summary.roomCount),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Spacing.md),
            Semantics(
              label:
                  '${l10n.ledgerCollected} ${BillingCalculator.formatRs(summary.totalCollected)} / ${BillingCalculator.formatRs(summary.totalExpected)}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(Radii.pill),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: Spacing.sm,
                  backgroundColor: scheme.surfaceContainerHighest,
                ),
              ),
            ),
            const SizedBox(height: Spacing.md),
            Wrap(
              spacing: Spacing.xl,
              runSpacing: Spacing.md,
              children: [
                _MetricBlock(
                  label: l10n.ledgerExpected,
                  value: BillingCalculator.formatRs(summary.totalExpected),
                  valueColor: scheme.onSurface,
                ),
                _MetricBlock(
                  label: l10n.ledgerCollected,
                  value: BillingCalculator.formatRs(summary.totalCollected),
                  valueColor: scheme.primary,
                ),
                _MetricBlock(
                  label: l10n.ledgerRemaining,
                  value: BillingCalculator.formatRs(summary.totalRemaining),
                  valueColor: summary.totalRemaining > 0
                      ? scheme.error
                      : scheme.onSurfaceVariant,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricBlock extends StatelessWidget {
  const _MetricBlock({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Spacing.xxs),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            color: valueColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
