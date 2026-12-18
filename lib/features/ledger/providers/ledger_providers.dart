import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/error_logger.dart';
import '../../../core/settings/settings_controller.dart';
import '../data/seed_data.dart';
import '../models/meter_reading.dart';
import '../models/monthly_bill.dart';
import '../models/room.dart';
import '../services/billing_calculator.dart';
import '../services/ledger_repository.dart';

/// Optional pre-loaded ledger snapshot installed by `main.dart` from bootstrap.
final initialLedgerProvider = Provider<LedgerSnapshot?>((ref) => null);

/// Immutable snapshot of all rooms, meter readings, and the active room.
class LedgerState {
  const LedgerState({
    required this.rooms,
    required this.readings,
    this.selectedRoomId,
  });

  final List<Room> rooms;
  final List<MeterReading> readings;
  final String? selectedRoomId;

  Room? get selectedRoom {
    if (rooms.isEmpty) return null;
    if (selectedRoomId != null) {
      for (final room in rooms) {
        if (room.id == selectedRoomId) return room;
      }
    }
    return rooms.first;
  }

  List<MeterReading> readingsForRoom(String roomId) {
    final matching = readings.where((r) => r.roomId == roomId).toList()
      ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
    return matching;
  }

  LedgerState copyWith({
    List<Room>? rooms,
    List<MeterReading>? readings,
    String? selectedRoomId,
    bool clearSelectedRoomId = false,
  }) {
    return LedgerState(
      rooms: rooms ?? this.rooms,
      readings: readings ?? this.readings,
      selectedRoomId: clearSelectedRoomId
          ? null
          : (selectedRoomId ?? this.selectedRoomId),
    );
  }
}

/// Aggregated monthly totals across all rooms in the ledger.
class LedgerSummary {
  const LedgerSummary({
    required this.totalExpected,
    required this.totalCollected,
    required this.totalRemaining,
    required this.roomCount,
    required this.paidCount,
    required this.partialCount,
    required this.unpaidCount,
    required this.billingMonthLabel,
  });

  final double totalExpected;
  final double totalCollected;
  final double totalRemaining;
  final int roomCount;
  final int paidCount;
  final int partialCount;
  final int unpaidCount;
  final String billingMonthLabel;
}

/// Riverpod 3 notifier owning BhadaBook's rooms and sub-meter readings.
///
/// Hydrates from [initialLedgerProvider] (populated by bootstrap from `sqflite`
/// on mobile/desktop or `SharedPreferences` on web) and persists every change
/// via [ledgerRepositoryProvider].
class LedgerNotifier extends Notifier<LedgerState> {
  @override
  LedgerState build() {
    final preloaded = ref.watch(initialLedgerProvider);
    if (preloaded != null) {
      return LedgerState(
        rooms: preloaded.rooms,
        readings: preloaded.readings,
        selectedRoomId: preloaded.rooms.isNotEmpty
            ? preloaded.rooms.first.id
            : null,
      );
    }

    // Synchronous fallback for widget tests or web restarts where bootstrap
    // was bypassed and SharedPreferences is already available.
    final prefs = ref.watch(sharedPreferencesProvider);
    final stored = PrefsLedgerRepository(prefs).loadSync();
    if (stored != null) {
      return LedgerState(
        rooms: stored.rooms,
        readings: stored.readings,
        selectedRoomId: stored.rooms.isNotEmpty ? stored.rooms.first.id : null,
      );
    }

    final seed = LedgerSeedData.kathmanduDemo();
    return LedgerState(
      rooms: seed.rooms,
      readings: seed.readings,
      selectedRoomId: seed.rooms.isNotEmpty ? seed.rooms.first.id : null,
    );
  }

  void _persist(LedgerState next) {
    final repo = ref.read(ledgerRepositoryProvider);
    unawaited(
      repo
          .saveAll(next.rooms, next.readings)
          .catchError((Object error, StackTrace stackTrace) {
            ErrorLogger.instance.record(
              error,
              stackTrace,
              source: 'ledger_persist',
            );
          }),
    );
  }

  void selectRoom(String roomId) {
    state = state.copyWith(selectedRoomId: roomId);
  }

  void addRoom({
    required String floor,
    required String roomNumber,
    required String tenantName,
    required double baseRent,
    required double ratePerUnit,
    required double waterFee,
    required double wasteFee,
    required double initialMeterReading,
    double previousBalanceDue = 0,
  }) {
    final now = DateTime.now();
    final id = 'room-${now.microsecondsSinceEpoch}';
    final room = Room(
      id: id,
      floor: floor.trim(),
      roomNumber: roomNumber.trim(),
      tenantName: tenantName.trim(),
      baseRent: baseRent,
      ratePerUnit: ratePerUnit,
      waterFee: waterFee,
      wasteFee: wasteFee,
      previousMeterReading: initialMeterReading,
      currentMeterReading: initialMeterReading,
      previousBalanceDue: previousBalanceDue,
      paidAmount: 0,
      billingMonthLabel: currentBsMonthLabel(now),
    );

    final next = state.copyWith(
      rooms: [...state.rooms, room],
      selectedRoomId: room.id,
    );
    state = next;
    _persist(next);
  }

  /// Records a new sub-meter reading and optional payment for [roomId].
  ///
  /// Throws [ArgumentError] if [newReading] is lower than the room's previous
  /// reading or [paidAmount] is negative.
  MonthlyBill recordMeterReading({
    required String roomId,
    required double newReading,
    required double paidAmount,
    double? ratePerUnit,
  }) {
    final roomIndex = state.rooms.indexWhere((r) => r.id == roomId);
    if (roomIndex == -1) {
      throw StateError('Room $roomId not found');
    }
    final existing = state.rooms[roomIndex];
    final previous = existing.previousMeterReading;
    final updatedRoom = existing.copyWith(
      ratePerUnit: ratePerUnit ?? existing.ratePerUnit,
      currentMeterReading: newReading,
      paidAmount: paidAmount,
      billingMonthLabel: currentBsMonthLabel(),
    );

    final bill = BillingCalculator.calculateBill(
      room: updatedRoom,
      previousReading: previous,
      currentReading: newReading,
      paidAmount: paidAmount,
    );

    final now = DateTime.now();
    final reading = MeterReading(
      id: 'rd-${now.microsecondsSinceEpoch}',
      roomId: roomId,
      previousReading: previous,
      currentReading: newReading,
      unitsConsumed: bill.unitsConsumed,
      recordedAt: now,
      bsDateLabel: formatBsDate(now),
    );

    final updatedRooms = [...state.rooms];
    updatedRooms[roomIndex] = updatedRoom;

    final next = state.copyWith(
      rooms: updatedRooms,
      readings: [reading, ...state.readings],
      selectedRoomId: roomId,
    );
    state = next;
    _persist(next);
    return bill;
  }

  /// Updates the recorded payment for [roomId] without adding a new meter entry.
  MonthlyBill updatePayment({
    required String roomId,
    required double paidAmount,
  }) {
    final roomIndex = state.rooms.indexWhere((r) => r.id == roomId);
    if (roomIndex == -1) {
      throw StateError('Room $roomId not found');
    }
    final existing = state.rooms[roomIndex];
    final updatedRoom = existing.copyWith(paidAmount: paidAmount);
    final bill = BillingCalculator.calculateBill(room: updatedRoom);

    final updatedRooms = [...state.rooms];
    updatedRooms[roomIndex] = updatedRoom;
    final next = state.copyWith(rooms: updatedRooms);
    state = next;
    _persist(next);
    return bill;
  }

  /// Restores the 4 default Kathmandu demo rooms and persists the reset.
  void resetDemoData() {
    final seed = LedgerSeedData.kathmanduDemo();
    final next = LedgerState(
      rooms: seed.rooms,
      readings: seed.readings,
      selectedRoomId: seed.rooms.isNotEmpty ? seed.rooms.first.id : null,
    );
    state = next;
    _persist(next);
  }
}

final ledgerNotifierProvider = NotifierProvider<LedgerNotifier, LedgerState>(
  LedgerNotifier.new,
);

/// Derived monthly collection summary across all rooms.
final ledgerSummaryProvider = Provider<LedgerSummary>((ref) {
  final rooms = ref.watch(ledgerNotifierProvider.select((s) => s.rooms));
  var expected = 0.0;
  var collected = 0.0;
  var remaining = 0.0;
  var paidCount = 0;
  var partialCount = 0;
  var unpaidCount = 0;

  for (final room in rooms) {
    final bill = BillingCalculator.calculateBill(room: room);
    expected += bill.totalDue;
    collected += bill.paidAmount.clamp(0, bill.totalDue);
    remaining += bill.remainingBalance;
    switch (bill.status) {
      case BillPaymentStatus.paid:
        paidCount++;
      case BillPaymentStatus.partial:
        partialCount++;
      case BillPaymentStatus.unpaid:
        unpaidCount++;
    }
  }

  final monthLabel = rooms.isNotEmpty
      ? rooms.first.billingMonthLabel
      : currentBsMonthLabel();

  return LedgerSummary(
    totalExpected: expected,
    totalCollected: collected,
    totalRemaining: remaining,
    roomCount: rooms.length,
    paidCount: paidCount,
    partialCount: partialCount,
    unpaidCount: unpaidCount,
    billingMonthLabel: monthLabel,
  );
});
