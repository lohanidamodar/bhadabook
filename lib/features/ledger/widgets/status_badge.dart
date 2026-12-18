import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../models/monthly_bill.dart';

/// Accessible pill badge showing a room's [BillPaymentStatus].
///
/// Uses Material 3 container/on-container pairs from the active [ColorScheme]
/// so text contrast meets WCAG AA in both light and dark themes across every
/// accent.
class StatusBadge extends StatelessWidget {
  const StatusBadge({required this.status, super.key});

  final BillPaymentStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    final (label, bg, fg, icon) = switch (status) {
      BillPaymentStatus.paid => (
        l10n.statusPaid,
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
        Icons.check_circle_outline,
      ),
      BillPaymentStatus.partial => (
        l10n.statusPartial,
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
        Icons.timelapse_outlined,
      ),
      BillPaymentStatus.unpaid => (
        l10n.statusUnpaid,
        scheme.errorContainer,
        scheme.onErrorContainer,
        Icons.schedule_outlined,
      ),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.md,
          vertical: Spacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(child: Icon(icon, size: 16, color: fg)),
            const SizedBox(width: Spacing.xs),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: fg,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
