import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/navigation.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/feedback.dart';
import '../../../l10n/app_localizations.dart';
import '../models/meter_reading.dart';
import '../models/monthly_bill.dart';
import '../models/room.dart';
import '../providers/ledger_providers.dart';
import '../services/billing_calculator.dart';
import '../services/viber_summary_helper.dart';
import 'status_badge.dart';

/// Live bill breakdown, quick payment update, Viber copy, and meter history
/// for a selected [Room]. Used inline in Desktop/Web master-detail and inside
/// a modal bottom sheet on Mobile/Tablet.
class RoomDetailPane extends ConsumerStatefulWidget {
  const RoomDetailPane({
    required this.room,
    required this.readings,
    this.onClose,
    super.key,
  });

  final Room room;
  final List<MeterReading> readings;
  final VoidCallback? onClose;

  @override
  ConsumerState<RoomDetailPane> createState() => _RoomDetailPaneState();
}

class _RoomDetailPaneState extends ConsumerState<RoomDetailPane> {
  late final TextEditingController _paymentController;
  String? _paymentError;

  @override
  void initState() {
    super.initState();
    _paymentController = TextEditingController(
      text: BillingCalculator.formatNumber(widget.room.paidAmount),
    );
  }

  @override
  void didUpdateWidget(covariant RoomDetailPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.room.id != widget.room.id ||
        oldWidget.room.paidAmount != widget.room.paidAmount) {
      _paymentController.text = BillingCalculator.formatNumber(
        widget.room.paidAmount,
      );
      _paymentError = null;
    }
  }

  @override
  void dispose() {
    _paymentController.dispose();
    super.dispose();
  }

  Future<void> _copyViberSummary(MonthlyBill bill) async {
    final l10n = AppLocalizations.of(context);
    final summary = BillingCalculator.formatViberBillSummary(
      widget.room,
      bill,
      labels: viberLabelsFromL10n(l10n, widget.room, bill),
    );
    await Clipboard.setData(ClipboardData(text: summary));
    if (!mounted) return;
    context.toast(l10n.copiedForViberToast);
  }

  void _savePayment(MonthlyBill bill) {
    final l10n = AppLocalizations.of(context);
    final raw = _paymentController.text.trim();
    final parsed = raw.isEmpty ? 0.0 : double.tryParse(raw);
    if (parsed == null || parsed < 0) {
      setState(() => _paymentError = l10n.meterErrorNegativePayment);
      return;
    }
    setState(() => _paymentError = null);
    ref
        .read(ledgerNotifierProvider.notifier)
        .updatePayment(roomId: widget.room.id, paidAmount: parsed);
    context.toast(l10n.paymentUpdatedToast(widget.room.roomNumber));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final room = widget.room;
    final bill = BillingCalculator.calculateBill(room: room);

    return ListView(
      padding: const EdgeInsets.all(Spacing.lg),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.roomFloorAndNumber(room.floor, room.roomNumber),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: Spacing.xs),
                  Text(
                    room.tenantName,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: Spacing.sm),
            StatusBadge(status: bill.status),
            if (widget.onClose != null) ...[
              const SizedBox(width: Spacing.xs),
              IconButton(
                onPressed: widget.onClose,
                tooltip: l10n.actionClose,
                icon: const Icon(Icons.close),
              ),
            ],
          ],
        ),
        const SizedBox(height: Spacing.lg),

        // Itemised bill breakdown card
        Card(
          elevation: 0,
          margin: EdgeInsets.zero,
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
                Text(
                  '${l10n.billBreakdownTitle} · ${bill.billingMonthLabel}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: Spacing.md),
                _BillRow(
                  label: l10n.billBaseRent,
                  value: BillingCalculator.formatRs(bill.baseRent),
                ),
                _BillRow(
                  label: l10n.billElectricity(
                    BillingCalculator.formatNumber(bill.unitsConsumed),
                    BillingCalculator.formatRs(bill.ratePerUnit),
                  ),
                  value: BillingCalculator.formatRs(bill.electricityCharge),
                ),
                _BillRow(
                  label: l10n.billWaterFee,
                  value: BillingCalculator.formatRs(bill.waterFee),
                ),
                _BillRow(
                  label: l10n.billWasteFee,
                  value: BillingCalculator.formatRs(bill.wasteFee),
                ),
                if (bill.previousBalanceDue > 0)
                  _BillRow(
                    label: l10n.billPreviousDue,
                    value: BillingCalculator.formatRs(bill.previousBalanceDue),
                  ),
                const Divider(height: Spacing.xl),
                _BillRow(
                  label: l10n.billTotalDue,
                  value: BillingCalculator.formatRs(bill.totalDue),
                  emphasize: true,
                ),
                _BillRow(
                  label: l10n.billPaidAmount,
                  value: BillingCalculator.formatRs(bill.paidAmount),
                  valueColor: scheme.primary,
                ),
                _BillRow(
                  label: l10n.billRemainingBalance,
                  value: BillingCalculator.formatRs(bill.remainingBalance),
                  emphasize: true,
                  valueColor: bill.remainingBalance > 0
                      ? scheme.error
                      : scheme.primary,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Spacing.lg),

        // Primary actions: Copy for Viber/WhatsApp + Enter New Reading
        Wrap(
          spacing: Spacing.sm,
          runSpacing: Spacing.sm,
          children: [
            FilledButton.icon(
              onPressed: () => _copyViberSummary(bill),
              icon: const Icon(Icons.copy_all_outlined),
              label: Text(l10n.copyForViberAction),
            ),
            OutlinedButton.icon(
              onPressed: () {
                ref.read(ledgerNotifierProvider.notifier).selectRoom(room.id);
                widget.onClose?.call();
                context.goTo(Routes.meter);
              },
              icon: const Icon(Icons.electric_meter_outlined),
              label: Text(l10n.meterOpenForRoom),
            ),
          ],
        ),
        const SizedBox(height: Spacing.lg),

        // Quick payment recorder
        Card(
          elevation: 0,
          margin: EdgeInsets.zero,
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
                Text(
                  l10n.recordPaymentTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: Spacing.md),
                TextField(
                  controller: _paymentController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.meterPaymentReceivedLabel,
                    prefixText: 'Rs. ',
                    errorText: _paymentError,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: Spacing.sm),
                Wrap(
                  spacing: Spacing.sm,
                  runSpacing: Spacing.sm,
                  children: [
                    FilledButton.tonal(
                      onPressed: () => _savePayment(bill),
                      child: Text(l10n.recordPaymentAction),
                    ),
                    TextButton(
                      onPressed: () {
                        _paymentController.text =
                            BillingCalculator.formatNumber(bill.totalDue);
                        _savePayment(bill);
                      },
                      child: Text(l10n.meterMarkFullPaid),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Spacing.lg),

        // Meter History
        Text(
          l10n.meterHistoryTitle,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: Spacing.sm),
        if (widget.readings.isEmpty)
          Text(
            l10n.meterHistoryEmpty,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          )
        else
          Card(
            elevation: 0,
            margin: EdgeInsets.zero,
            color: scheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Radii.md),
              side: BorderSide(
                color: scheme.outlineVariant,
                width: BorderWidths.hairline,
              ),
            ),
            child: Column(
              children: [
                for (var i = 0; i < widget.readings.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  ListTile(
                    leading: const ExcludeSemantics(
                      child: Icon(Icons.electric_bolt_outlined),
                    ),
                    title: Text(
                      l10n.billMeterRange(
                        BillingCalculator.formatNumber(
                          widget.readings[i].previousReading,
                        ),
                        BillingCalculator.formatNumber(
                          widget.readings[i].currentReading,
                        ),
                      ),
                    ),
                    subtitle: Text(widget.readings[i].bsDateLabel),
                    trailing: Text(
                      l10n.billUnitsLabel(
                        BillingCalculator.formatNumber(
                          widget.readings[i].unitsConsumed,
                        ),
                      ),
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _BillRow extends StatelessWidget {
  const _BillRow({
    required this.label,
    required this.value,
    this.emphasize = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool emphasize;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelStyle = emphasize
        ? theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)
        : theme.textTheme.bodyMedium;
    final valStyle =
        (emphasize
                ? theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  )
                : theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ))
            ?.copyWith(color: valueColor);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: labelStyle)),
          const SizedBox(width: Spacing.md),
          Text(value, style: valStyle),
        ],
      ),
    );
  }
}
