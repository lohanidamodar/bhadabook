import '../../../l10n/app_localizations.dart';
import '../models/monthly_bill.dart';
import '../models/room.dart';
import 'billing_calculator.dart';

/// Builds localized [ViberSummaryLabels] from [AppLocalizations] so both
/// English and Nepali WhatsApp/Viber summaries stay in sync with `lib/l10n/`.
ViberSummaryLabels viberLabelsFromL10n(
  AppLocalizations l10n,
  Room room,
  MonthlyBill bill,
) {
  final units = BillingCalculator.formatNumber(bill.unitsConsumed);
  final rate = BillingCalculator.formatRs(bill.ratePerUnit);
  final prev = BillingCalculator.formatNumber(bill.previousReading);
  final curr = BillingCalculator.formatNumber(bill.currentReading);

  return ViberSummaryLabels(
    header: l10n.viberHeader(bill.billingMonthLabel),
    greeting: l10n.viberGreeting(room.tenantName),
    roomLine: l10n.viberRoomLine(room.floor, room.roomNumber),
    meterLine: l10n.viberMeterLine(prev, curr, units, rate),
    baseRent: l10n.billBaseRent,
    electricity: l10n.billElectricity(units, rate),
    waterFee: l10n.billWaterFee,
    wasteFee: l10n.billWasteFee,
    previousDue: l10n.billPreviousDue,
    totalDue: l10n.billTotalDue,
    paidAmount: l10n.billPaidAmount,
    remainingBalance: l10n.billRemainingBalance,
    footer: l10n.viberFooter,
  );
}
