import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/tokens.dart';
import '../../core/ui/feedback.dart';
import '../../core/ui/views.dart';
import '../../core/util/responsive.dart';
import '../../l10n/app_localizations.dart';
import '../ledger/models/monthly_bill.dart';
import '../ledger/models/room.dart';
import '../ledger/providers/ledger_providers.dart';
import '../ledger/services/billing_calculator.dart';
import '../ledger/services/viber_summary_helper.dart';
import '../ledger/widgets/status_badge.dart';

/// Quick Meter Entry (Field Mode) screen.
///
/// Lets a Gharbeti select a room, type the new sub-meter reading, see the
/// live unit delta and total bill immediately, record full or partial payment,
/// and copy a localized Viber/WhatsApp breakdown.
class MeterScreen extends ConsumerStatefulWidget {
  const MeterScreen({super.key});

  @override
  ConsumerState<MeterScreen> createState() => _MeterScreenState();
}

class _MeterScreenState extends ConsumerState<MeterScreen> {
  final _readingController = TextEditingController();
  final _paymentController = TextEditingController();
  String? _syncedRoomId;

  @override
  void dispose() {
    _readingController.dispose();
    _paymentController.dispose();
    super.dispose();
  }

  void _syncFieldsForRoom(Room room) {
    if (_syncedRoomId == room.id) return;
    _syncedRoomId = room.id;
    _readingController.text = BillingCalculator.formatNumber(
      room.currentMeterReading,
    );
    _paymentController.text = BillingCalculator.formatNumber(room.paidAmount);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = ref.watch(ledgerNotifierProvider);

    if (state.rooms.isEmpty) {
      return EmptyView(
        icon: Icons.electric_meter_outlined,
        title: l10n.ledgerEmptyTitle,
        message: l10n.ledgerEmptyBody,
      );
    }

    final room = state.selectedRoom!;
    _syncFieldsForRoom(room);

    final parsedReading = double.tryParse(_readingController.text.trim());
    final rawPayment = _paymentController.text.trim();
    final parsedPayment = rawPayment.isEmpty
        ? 0.0
        : double.tryParse(rawPayment);

    String? readingError;
    if (parsedReading == null || parsedReading < room.previousMeterReading) {
      readingError = l10n.meterErrorLowerThanPrevious(
        BillingCalculator.formatNumber(room.previousMeterReading),
      );
    }

    String? paymentError;
    if (parsedPayment == null || parsedPayment < 0) {
      paymentError = l10n.meterErrorNegativePayment;
    }

    MonthlyBill? previewBill;
    if (readingError == null && paymentError == null) {
      previewBill = BillingCalculator.calculateBill(
        room: room,
        previousReading: room.previousMeterReading,
        currentReading: parsedReading,
        paidAmount: parsedPayment,
      );
    }

    Future<void> copyViber() async {
      final bill = previewBill ?? BillingCalculator.calculateBill(room: room);
      final summary = BillingCalculator.formatViberBillSummary(
        room,
        bill,
        labels: viberLabelsFromL10n(l10n, room, bill),
      );
      await Clipboard.setData(ClipboardData(text: summary));
      if (!context.mounted) return;
      context.toast(l10n.copiedForViberToast);
    }

    void saveReading() {
      if (readingError != null ||
          paymentError != null ||
          parsedReading == null ||
          parsedPayment == null) {
        return;
      }
      ref
          .read(ledgerNotifierProvider.notifier)
          .recordMeterReading(
            roomId: room.id,
            newReading: parsedReading,
            paidAmount: parsedPayment,
          );
      context.toast(l10n.meterSavedToast(room.roomNumber));
    }

    return ContentWidth(
      maxWidth: 760,
      child: ListView(
        padding: context.pagePadding,
        children: [
          Text(
            l10n.meterQuickEntryTitle,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: Spacing.lg),

          // Room selector
          DropdownButtonFormField<String>(
            initialValue: room.id,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l10n.meterSelectRoom,
              border: const OutlineInputBorder(),
            ),
            items: [
              for (final r in state.rooms)
                DropdownMenuItem(
                  value: r.id,
                  child: Text(
                    '${l10n.roomFloorAndNumber(r.floor, r.roomNumber)} — ${r.tenantName}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (value) {
              if (value == null) return;
              ref.read(ledgerNotifierProvider.notifier).selectRoom(value);
              final picked = state.rooms.firstWhere((r) => r.id == value);
              setState(() {
                _syncedRoomId = null;
                _syncFieldsForRoom(picked);
              });
            },
          ),
          const SizedBox(height: Spacing.md),

          // Previous meter context banner
          Card(
            elevation: 0,
            margin: EdgeInsets.zero,
            color: scheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Radii.sm),
              side: BorderSide(
                color: scheme.outlineVariant,
                width: BorderWidths.hairline,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(Spacing.md),
              child: Wrap(
                spacing: Spacing.xl,
                runSpacing: Spacing.sm,
                children: [
                  Text(
                    '${l10n.meterPreviousReading}: ${BillingCalculator.formatNumber(room.previousMeterReading)} kWh',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${BillingCalculator.formatRs(room.ratePerUnit)} / unit',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Spacing.lg),

          // New meter reading input
          TextField(
            key: const ValueKey('meter-reading-input'),
            controller: _readingController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.meterCurrentReadingLabel,
              suffixText: 'kWh',
              errorText: readingError,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: Spacing.md),

          // Payment received input + fill full button
          TextField(
            key: const ValueKey('meter-payment-input'),
            controller: _paymentController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.meterPaymentReceivedLabel,
              prefixText: 'Rs. ',
              errorText: paymentError,
              border: const OutlineInputBorder(),
            ),
          ),
          if (previewBill != null) ...[
            const SizedBox(height: Spacing.xs),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () {
                  setState(() {
                    _paymentController.text = BillingCalculator.formatNumber(
                      previewBill!.totalDue,
                    );
                  });
                },
                child: Text(l10n.meterMarkFullPaid),
              ),
            ),
          ],
          const SizedBox(height: Spacing.md),

          // Live bill preview card
          if (previewBill != null)
            Card(
              key: const ValueKey('meter-live-preview'),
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
                    Wrap(
                      spacing: Spacing.sm,
                      runSpacing: Spacing.xs,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          l10n.meterLivePreviewTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        StatusBadge(status: previewBill.status),
                      ],
                    ),
                    const SizedBox(height: Spacing.md),
                    _PreviewRow(
                      label: l10n.billBaseRent,
                      value: BillingCalculator.formatRs(previewBill.baseRent),
                    ),
                    _PreviewRow(
                      label: l10n.billElectricity(
                        BillingCalculator.formatNumber(
                          previewBill.unitsConsumed,
                        ),
                        BillingCalculator.formatRs(previewBill.ratePerUnit),
                      ),
                      value: BillingCalculator.formatRs(
                        previewBill.electricityCharge,
                      ),
                    ),
                    _PreviewRow(
                      label: l10n.billWaterFee,
                      value: BillingCalculator.formatRs(previewBill.waterFee),
                    ),
                    _PreviewRow(
                      label: l10n.billWasteFee,
                      value: BillingCalculator.formatRs(previewBill.wasteFee),
                    ),
                    if (previewBill.previousBalanceDue > 0)
                      _PreviewRow(
                        label: l10n.billPreviousDue,
                        value: BillingCalculator.formatRs(
                          previewBill.previousBalanceDue,
                        ),
                      ),
                    const Divider(height: Spacing.xl),
                    _PreviewRow(
                      label: l10n.billTotalDue,
                      value: BillingCalculator.formatRs(previewBill.totalDue),
                      emphasize: true,
                    ),
                    _PreviewRow(
                      label: l10n.billRemainingBalance,
                      value: BillingCalculator.formatRs(
                        previewBill.remainingBalance,
                      ),
                      emphasize: true,
                      valueColor: previewBill.remainingBalance > 0
                          ? scheme.error
                          : scheme.primary,
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: Spacing.lg),

          // Actions: Save + Copy for Viber/WhatsApp
          Wrap(
            spacing: Spacing.sm,
            runSpacing: Spacing.sm,
            children: [
              FilledButton.icon(
                onPressed: previewBill == null ? null : saveReading,
                icon: const Icon(Icons.check_outlined),
                label: Text(l10n.meterSaveAction),
              ),
              FilledButton.tonalIcon(
                onPressed: copyViber,
                icon: const Icon(Icons.copy_all_outlined),
                label: Text(l10n.copyForViberAction),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PreviewRow extends StatelessWidget {
  const _PreviewRow({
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
