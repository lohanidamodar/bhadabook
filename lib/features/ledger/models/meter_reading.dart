/// A recorded electricity sub-meter reading for a [Room].
class MeterReading {
  const MeterReading({
    required this.id,
    required this.roomId,
    required this.previousReading,
    required this.currentReading,
    required this.unitsConsumed,
    required this.recordedAt,
    required this.bsDateLabel,
  });

  final String id;
  final String roomId;
  final double previousReading;
  final double currentReading;
  final double unitsConsumed;
  final DateTime recordedAt;
  final String bsDateLabel;

  MeterReading copyWith({
    String? id,
    String? roomId,
    double? previousReading,
    double? currentReading,
    double? unitsConsumed,
    DateTime? recordedAt,
    String? bsDateLabel,
  }) {
    return MeterReading(
      id: id ?? this.id,
      roomId: roomId ?? this.roomId,
      previousReading: previousReading ?? this.previousReading,
      currentReading: currentReading ?? this.currentReading,
      unitsConsumed: unitsConsumed ?? this.unitsConsumed,
      recordedAt: recordedAt ?? this.recordedAt,
      bsDateLabel: bsDateLabel ?? this.bsDateLabel,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'room_id': roomId,
    'previous_reading': previousReading,
    'current_reading': currentReading,
    'units_consumed': unitsConsumed,
    'recorded_at': recordedAt.millisecondsSinceEpoch,
    'bs_date_label': bsDateLabel,
  };

  factory MeterReading.fromMap(Map<String, Object?> map) => MeterReading(
    id: map['id']! as String,
    roomId: map['room_id']! as String,
    previousReading: (map['previous_reading']! as num).toDouble(),
    currentReading: (map['current_reading']! as num).toDouble(),
    unitsConsumed: (map['units_consumed']! as num).toDouble(),
    recordedAt: DateTime.fromMillisecondsSinceEpoch(map['recorded_at']! as int),
    bsDateLabel: map['bs_date_label']! as String,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MeterReading &&
          id == other.id &&
          roomId == other.roomId &&
          previousReading == other.previousReading &&
          currentReading == other.currentReading &&
          unitsConsumed == other.unitsConsumed &&
          recordedAt == other.recordedAt &&
          bsDateLabel == other.bsDateLabel;

  @override
  int get hashCode => Object.hash(
    id,
    roomId,
    previousReading,
    currentReading,
    unitsConsumed,
    recordedAt,
    bsDateLabel,
  );
}
