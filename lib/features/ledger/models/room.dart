/// A rental room or flat tracked in BhadaBook.
class Room {
  const Room({
    required this.id,
    required this.floor,
    required this.roomNumber,
    required this.tenantName,
    required this.baseRent,
    this.ratePerUnit = 15.0,
    required this.waterFee,
    required this.wasteFee,
    required this.previousMeterReading,
    required this.currentMeterReading,
    this.previousBalanceDue = 0.0,
    this.paidAmount = 0.0,
    required this.billingMonthLabel,
  });

  final String id;
  final String floor;
  final String roomNumber;
  final String tenantName;
  final double baseRent;
  final double ratePerUnit;
  final double waterFee;
  final double wasteFee;
  final double previousMeterReading;
  final double currentMeterReading;
  final double previousBalanceDue;
  final double paidAmount;
  final String billingMonthLabel;

  Room copyWith({
    String? id,
    String? floor,
    String? roomNumber,
    String? tenantName,
    double? baseRent,
    double? ratePerUnit,
    double? waterFee,
    double? wasteFee,
    double? previousMeterReading,
    double? currentMeterReading,
    double? previousBalanceDue,
    double? paidAmount,
    String? billingMonthLabel,
  }) {
    return Room(
      id: id ?? this.id,
      floor: floor ?? this.floor,
      roomNumber: roomNumber ?? this.roomNumber,
      tenantName: tenantName ?? this.tenantName,
      baseRent: baseRent ?? this.baseRent,
      ratePerUnit: ratePerUnit ?? this.ratePerUnit,
      waterFee: waterFee ?? this.waterFee,
      wasteFee: wasteFee ?? this.wasteFee,
      previousMeterReading: previousMeterReading ?? this.previousMeterReading,
      currentMeterReading: currentMeterReading ?? this.currentMeterReading,
      previousBalanceDue: previousBalanceDue ?? this.previousBalanceDue,
      paidAmount: paidAmount ?? this.paidAmount,
      billingMonthLabel: billingMonthLabel ?? this.billingMonthLabel,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'floor': floor,
    'room_number': roomNumber,
    'tenant_name': tenantName,
    'base_rent': baseRent,
    'rate_per_unit': ratePerUnit,
    'water_fee': waterFee,
    'waste_fee': wasteFee,
    'previous_meter_reading': previousMeterReading,
    'current_meter_reading': currentMeterReading,
    'previous_balance_due': previousBalanceDue,
    'paid_amount': paidAmount,
    'billing_month_label': billingMonthLabel,
  };

  factory Room.fromMap(Map<String, Object?> map) => Room(
    id: map['id']! as String,
    floor: map['floor']! as String,
    roomNumber: map['room_number']! as String,
    tenantName: map['tenant_name']! as String,
    baseRent: (map['base_rent']! as num).toDouble(),
    ratePerUnit: (map['rate_per_unit']! as num).toDouble(),
    waterFee: (map['water_fee']! as num).toDouble(),
    wasteFee: (map['waste_fee']! as num).toDouble(),
    previousMeterReading: (map['previous_meter_reading']! as num).toDouble(),
    currentMeterReading: (map['current_meter_reading']! as num).toDouble(),
    previousBalanceDue: (map['previous_balance_due']! as num).toDouble(),
    paidAmount: (map['paid_amount']! as num).toDouble(),
    billingMonthLabel: map['billing_month_label']! as String,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Room &&
          id == other.id &&
          floor == other.floor &&
          roomNumber == other.roomNumber &&
          tenantName == other.tenantName &&
          baseRent == other.baseRent &&
          ratePerUnit == other.ratePerUnit &&
          waterFee == other.waterFee &&
          wasteFee == other.wasteFee &&
          previousMeterReading == other.previousMeterReading &&
          currentMeterReading == other.currentMeterReading &&
          previousBalanceDue == other.previousBalanceDue &&
          paidAmount == other.paidAmount &&
          billingMonthLabel == other.billingMonthLabel;

  @override
  int get hashCode => Object.hash(
    id,
    floor,
    roomNumber,
    tenantName,
    baseRent,
    ratePerUnit,
    waterFee,
    wasteFee,
    previousMeterReading,
    currentMeterReading,
    previousBalanceDue,
    paidAmount,
    billingMonthLabel,
  );
}
