import '../models/monthly_bill.dart';
import '../models/room.dart';

/// Localized text labels passed into [BillingCalculator.formatViberBillSummary].
///
/// Keeps [BillingCalculator] pure Dart with zero Flutter widget imports while
/// allowing both English and Nepali summaries sourced from `AppLocalizations`.
class ViberSummaryLabels {
  const ViberSummaryLabels({
    required this.header,
    required this.greeting,
    required this.roomLine,
    required this.meterLine,
    required this.baseRent,
    required this.electricity,
    required this.waterFee,
    required this.wasteFee,
    required this.previousDue,
    required this.totalDue,
    required this.paidAmount,
    required this.remainingBalance,
    required this.footer,
  });

  final String header;
  final String greeting;
  final String roomLine;
  final String meterLine;
  final String baseRent;
  final String electricity;
  final String waterFee;
  final String wasteFee;
  final String previousDue;
  final String totalDue;
  final String paidAmount;
  final String remainingBalance;
  final String footer;

  /// Default English labels for pure-Dart callers and tests.
  factory ViberSummaryLabels.english(Room room, MonthlyBill bill) {
    final units = BillingCalculator.formatNumber(bill.unitsConsumed);
    final rate = BillingCalculator.formatRs(bill.ratePerUnit);
    final prev = BillingCalculator.formatNumber(bill.previousReading);
    final curr = BillingCalculator.formatNumber(bill.currentReading);
    return ViberSummaryLabels(
      header: 'BhadaBook Rent Bill — ${bill.billingMonthLabel}',
      greeting: 'Namaste ${room.tenantName},',
      roomLine: 'Room: ${room.floor} · Room ${room.roomNumber}',
      meterLine: 'Sub-meter: $prev → $curr ($units units × $rate)',
      baseRent: 'Base rent',
      electricity: 'Electricity ($units units × $rate)',
      waterFee: 'Water fee',
      wasteFee: 'Waste fee',
      previousDue: 'Previous due',
      totalDue: 'Total due',
      paidAmount: 'Paid',
      remainingBalance: 'Balance carry-forward',
      footer: 'Thank you! — Sent via BhadaBook',
    );
  }
}

/// Pure Dart rent, electricity sub-meter, and partial-payment calculator.
abstract final class BillingCalculator {
  /// Default Kathmandu sub-meter electricity tariff in Nepali Rupees per unit.
  static const double defaultRatePerUnit = 15.0;

  /// Computes `currentReading - previousReading` and throws [ArgumentError]
  /// when readings are negative or the meter moved backwards.
  static double calculateUnitsConsumed({
    required double previousReading,
    required double currentReading,
  }) {
    if (previousReading < 0) {
      throw ArgumentError.value(
        previousReading,
        'previousReading',
        'Previous meter reading cannot be negative.',
      );
    }
    if (currentReading < 0) {
      throw ArgumentError.value(
        currentReading,
        'currentReading',
        'Current meter reading cannot be negative.',
      );
    }
    if (currentReading < previousReading) {
      throw ArgumentError(
        'Current meter reading ($currentReading) cannot be lower than '
        'previous reading ($previousReading).',
      );
    }
    return currentReading - previousReading;
  }

  /// Computes `unitsConsumed * ratePerUnit`, validating non-negative inputs.
  static double calculateElectricityCharge({
    required double unitsConsumed,
    double ratePerUnit = defaultRatePerUnit,
  }) {
    if (unitsConsumed < 0) {
      throw ArgumentError.value(
        unitsConsumed,
        'unitsConsumed',
        'Units consumed cannot be negative.',
      );
    }
    if (ratePerUnit < 0) {
      throw ArgumentError.value(
        ratePerUnit,
        'ratePerUnit',
        'Rate per unit cannot be negative.',
      );
    }
    return unitsConsumed * ratePerUnit;
  }

  /// Computes a full [MonthlyBill] from a [Room] and optional overrides.
  ///
  /// Throws [ArgumentError] if readings are invalid or any fee/payment is
  /// negative.
  static MonthlyBill calculateBill({
    required Room room,
    double? previousReading,
    double? currentReading,
    double? paidAmount,
    String? billingMonthLabel,
  }) {
    final prev = previousReading ?? room.previousMeterReading;
    final curr = currentReading ?? room.currentMeterReading;
    final paid = paidAmount ?? room.paidAmount;

    if (room.baseRent < 0) {
      throw ArgumentError.value(
        room.baseRent,
        'baseRent',
        'Base rent cannot be negative.',
      );
    }
    if (room.waterFee < 0) {
      throw ArgumentError.value(
        room.waterFee,
        'waterFee',
        'Water fee cannot be negative.',
      );
    }
    if (room.wasteFee < 0) {
      throw ArgumentError.value(
        room.wasteFee,
        'wasteFee',
        'Waste fee cannot be negative.',
      );
    }
    if (room.previousBalanceDue < 0) {
      throw ArgumentError.value(
        room.previousBalanceDue,
        'previousBalanceDue',
        'Previous balance due cannot be negative.',
      );
    }
    if (paid < 0) {
      throw ArgumentError.value(
        paid,
        'paidAmount',
        'Paid amount cannot be negative.',
      );
    }

    final units = calculateUnitsConsumed(
      previousReading: prev,
      currentReading: curr,
    );
    final electricity = calculateElectricityCharge(
      unitsConsumed: units,
      ratePerUnit: room.ratePerUnit,
    );
    final totalDue =
        room.baseRent +
        electricity +
        room.waterFee +
        room.wasteFee +
        room.previousBalanceDue;

    final rawRemaining = totalDue - paid;
    final remaining = rawRemaining <= 0 ? 0.0 : rawRemaining;

    final BillPaymentStatus status;
    if (remaining == 0 && (totalDue == 0 || paid >= totalDue)) {
      status = BillPaymentStatus.paid;
    } else if (paid > 0) {
      status = BillPaymentStatus.partial;
    } else {
      status = BillPaymentStatus.unpaid;
    }

    return MonthlyBill(
      roomId: room.id,
      billingMonthLabel: billingMonthLabel ?? room.billingMonthLabel,
      previousReading: prev,
      currentReading: curr,
      unitsConsumed: units,
      ratePerUnit: room.ratePerUnit,
      baseRent: room.baseRent,
      electricityCharge: electricity,
      waterFee: room.waterFee,
      wasteFee: room.wasteFee,
      previousBalanceDue: room.previousBalanceDue,
      totalDue: totalDue,
      paidAmount: paid,
      remainingBalance: remaining,
      status: status,
    );
  }

  /// Formats a numeric value cleanly (no trailing `.0` for whole numbers).
  static String formatNumber(num value) {
    final rounded = value.roundToDouble();
    if ((value - rounded).abs() < 0.001) {
      return rounded.toInt().toString();
    }
    return value.toStringAsFixed(1);
  }

  /// Formats an amount in Nepali Rupees, e.g. `Rs. 14,500` or `Rs. 14,500.50`.
  static String formatRs(num amount) {
    final negative = amount < 0;
    final abs = amount.abs();
    final isWhole = (abs - abs.roundToDouble()).abs() < 0.005;
    final formatted = isWhole ? abs.round().toString() : abs.toStringAsFixed(2);
    final parts = formatted.split('.');
    final intPart = _groupWithCommas(parts[0]);
    final suffix = parts.length > 1 ? '.${parts[1]}' : '';
    return '${negative ? '-' : ''}Rs. $intPart$suffix';
  }

  static String _groupWithCommas(String digits) {
    final buffer = StringBuffer();
    final len = digits.length;
    for (var i = 0; i < len; i++) {
      buffer.write(digits[i]);
      final remaining = len - i - 1;
      if (remaining > 0 && remaining % 3 == 0) {
        buffer.write(',');
      }
    }
    return buffer.toString();
  }

  /// Generates a clean, copy-pasteable WhatsApp/Viber rent breakdown message.
  static String formatViberBillSummary(
    Room room,
    MonthlyBill bill, {
    ViberSummaryLabels? labels,
  }) {
    final text = labels ?? ViberSummaryLabels.english(room, bill);
    final lines = <String>[
      text.header,
      '------------------------',
      text.greeting,
      text.roomLine,
      text.meterLine,
      '',
      '• ${text.baseRent}: ${formatRs(bill.baseRent)}',
      '• ${text.electricity}: ${formatRs(bill.electricityCharge)}',
      '• ${text.waterFee}: ${formatRs(bill.waterFee)}',
      '• ${text.wasteFee}: ${formatRs(bill.wasteFee)}',
      if (bill.previousBalanceDue > 0)
        '• ${text.previousDue}: ${formatRs(bill.previousBalanceDue)}',
      '------------------------',
      '${text.totalDue}: ${formatRs(bill.totalDue)}',
      if (bill.paidAmount > 0)
        '${text.paidAmount}: ${formatRs(bill.paidAmount)}',
      if (bill.remainingBalance > 0)
        '${text.remainingBalance}: ${formatRs(bill.remainingBalance)}',
      '',
      text.footer,
    ];
    return lines.join('\n');
  }
}
