import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../models/monthly_bill.dart';
import '../models/room.dart';
import '../services/billing_calculator.dart';
import 'status_badge.dart';

/// Interactive card summarising a room's tenant, sub-meter units, and due status.
class RoomCard extends StatelessWidget {
  const RoomCard({
    required this.room,
    required this.bill,
    required this.onTap,
    this.isSelected = false,
    super.key,
  });

  final Room room;
  final MonthlyBill bill;
  final VoidCallback onTap;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    final unitsText = l10n.billUnitsLabel(
      BillingCalculator.formatNumber(bill.unitsConsumed),
    );
    final dueLabel = bill.remainingBalance > 0
        ? l10n.ledgerRemaining
        : l10n.billTotalDue;
    final dueAmount = bill.remainingBalance > 0
        ? bill.remainingBalance
        : bill.totalDue;

    return Semantics(
      button: true,
      selected: isSelected,
      label:
          '${l10n.roomFloorAndNumber(room.floor, room.roomNumber)}, '
          '${room.tenantName}, ${BillingCalculator.formatRs(dueAmount)}',
      child: Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: isSelected
            ? scheme.secondaryContainer.withValues(alpha: 0.45)
            : scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.md),
          side: BorderSide(
            color: isSelected ? scheme.primary : scheme.outlineVariant,
            width: isSelected ? BorderWidths.emphasis : BorderWidths.hairline,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: Sizes.minTouchTarget),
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
                        l10n.roomFloorAndNumber(room.floor, room.roomNumber),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      StatusBadge(status: bill.status),
                    ],
                  ),
                  const SizedBox(height: Spacing.sm),
                  Text(
                    room.tenantName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: Spacing.xs),
                  Text(
                    '${l10n.billMeterRange(BillingCalculator.formatNumber(bill.previousReading), BillingCalculator.formatNumber(bill.currentReading))} · $unitsText',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: Spacing.md),
                  Wrap(
                    spacing: Spacing.md,
                    runSpacing: Spacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.end,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            dueLabel,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            BillingCalculator.formatRs(dueAmount),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: bill.remainingBalance > 0
                                  ? scheme.error
                                  : scheme.primary,
                            ),
                          ),
                        ],
                      ),
                      if (bill.paidAmount > 0 && bill.remainingBalance > 0)
                        Text(
                          '${l10n.billPaidAmount}: ${BillingCalculator.formatRs(bill.paidAmount)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
