/// Payment settlement state for a [MonthlyBill].
enum BillPaymentStatus { paid, partial, unpaid }

/// Computed monthly rent + utility breakdown for a room.
class MonthlyBill {
  const MonthlyBill({
    required this.roomId,
    required this.billingMonthLabel,
    required this.previousReading,
    required this.currentReading,
    required this.unitsConsumed,
    required this.ratePerUnit,
    required this.baseRent,
    required this.electricityCharge,
    required this.waterFee,
    required this.wasteFee,
    required this.previousBalanceDue,
    required this.totalDue,
    required this.paidAmount,
    required this.remainingBalance,
    required this.status,
  });

  final String roomId;
  final String billingMonthLabel;
  final double previousReading;
  final double currentReading;
  final double unitsConsumed;
  final double ratePerUnit;
  final double baseRent;
  final double electricityCharge;
  final double waterFee;
  final double wasteFee;
  final double previousBalanceDue;
  final double totalDue;
  final double paidAmount;
  final double remainingBalance;
  final BillPaymentStatus status;

  MonthlyBill copyWith({
    String? roomId,
    String? billingMonthLabel,
    double? previousReading,
    double? currentReading,
    double? unitsConsumed,
    double? ratePerUnit,
    double? baseRent,
    double? electricityCharge,
    double? waterFee,
    double? wasteFee,
    double? previousBalanceDue,
    double? totalDue,
    double? paidAmount,
    double? remainingBalance,
    BillPaymentStatus? status,
  }) {
    return MonthlyBill(
      roomId: roomId ?? this.roomId,
      billingMonthLabel: billingMonthLabel ?? this.billingMonthLabel,
      previousReading: previousReading ?? this.previousReading,
      currentReading: currentReading ?? this.currentReading,
      unitsConsumed: unitsConsumed ?? this.unitsConsumed,
      ratePerUnit: ratePerUnit ?? this.ratePerUnit,
      baseRent: baseRent ?? this.baseRent,
      electricityCharge: electricityCharge ?? this.electricityCharge,
      waterFee: waterFee ?? this.waterFee,
      wasteFee: wasteFee ?? this.wasteFee,
      previousBalanceDue: previousBalanceDue ?? this.previousBalanceDue,
      totalDue: totalDue ?? this.totalDue,
      paidAmount: paidAmount ?? this.paidAmount,
      remainingBalance: remainingBalance ?? this.remainingBalance,
      status: status ?? this.status,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MonthlyBill &&
          roomId == other.roomId &&
          billingMonthLabel == other.billingMonthLabel &&
          previousReading == other.previousReading &&
          currentReading == other.currentReading &&
          unitsConsumed == other.unitsConsumed &&
          ratePerUnit == other.ratePerUnit &&
          baseRent == other.baseRent &&
          electricityCharge == other.electricityCharge &&
          waterFee == other.waterFee &&
          wasteFee == other.wasteFee &&
          previousBalanceDue == other.previousBalanceDue &&
          totalDue == other.totalDue &&
          paidAmount == other.paidAmount &&
          remainingBalance == other.remainingBalance &&
          status == other.status;

  @override
  int get hashCode => Object.hash(
    roomId,
    billingMonthLabel,
    previousReading,
    currentReading,
    unitsConsumed,
    ratePerUnit,
    baseRent,
    electricityCharge,
    waterFee,
    wasteFee,
    previousBalanceDue,
    totalDue,
    paidAmount,
    remainingBalance,
    status,
  );
}
