import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:bhadabook/core/db/migrations/migrations.dart';
import 'package:bhadabook/features/ledger/data/seed_data.dart';
import 'package:bhadabook/features/ledger/models/monthly_bill.dart';
import 'package:bhadabook/features/ledger/models/room.dart';
import 'package:bhadabook/features/ledger/services/billing_calculator.dart';
import 'package:bhadabook/features/ledger/services/ledger_repository.dart';

void main() {
  const sampleRoom = Room(
    id: 'room-101',
    floor: 'Ground Floor',
    roomNumber: '101',
    tenantName: 'Sita Shrestha',
    baseRent: 12000,
    ratePerUnit: 15,
    waterFee: 400,
    wasteFee: 150,
    previousMeterReading: 1240,
    currentMeterReading: 1282,
    previousBalanceDue: 0,
    paidAmount: 0,
    billingMonthLabel: 'Poush 2083',
  );

  group('BillingCalculator.calculateUnitsConsumed', () {
    test('computes normal positive unit delta', () {
      final units = BillingCalculator.calculateUnitsConsumed(
        previousReading: 1240,
        currentReading: 1282,
      );
      expect(units, 42);
    });

    test('supports zero-usage month when readings are equal', () {
      final units = BillingCalculator.calculateUnitsConsumed(
        previousReading: 1240,
        currentReading: 1240,
      );
      expect(units, 0);
    });

    test('throws ArgumentError when current reading is lower than previous', () {
      expect(
        () => BillingCalculator.calculateUnitsConsumed(
          previousReading: 1240,
          currentReading: 1200,
        ),
        throwsArgumentError,
      );
    });

    test('throws ArgumentError on negative meter readings', () {
      expect(
        () => BillingCalculator.calculateUnitsConsumed(
          previousReading: -5,
          currentReading: 10,
        ),
        throwsArgumentError,
      );
      expect(
        () => BillingCalculator.calculateUnitsConsumed(
          previousReading: 0,
          currentReading: -1,
        ),
        throwsArgumentError,
      );
    });
  });

  group('BillingCalculator.calculateBill', () {
    test('calculates normal month bill accurately', () {
      final bill = BillingCalculator.calculateBill(room: sampleRoom);

      expect(bill.unitsConsumed, 42);
      expect(bill.electricityCharge, 630); // 42 * 15
      expect(bill.totalDue, 13180); // 12000 + 630 + 400 + 150
      expect(bill.paidAmount, 0);
      expect(bill.remainingBalance, 13180);
      expect(bill.status, BillPaymentStatus.unpaid);
    });

    test('handles zero-usage month with Rs. 0 electricity', () {
      final zeroUsageRoom = sampleRoom.copyWith(currentMeterReading: 1240);
      final bill = BillingCalculator.calculateBill(room: zeroUsageRoom);

      expect(bill.unitsConsumed, 0);
      expect(bill.electricityCharge, 0);
      expect(bill.totalDue, 12550); // 12000 + 0 + 400 + 150
    });

    test('supports partial payments and carries forward remaining balance', () {
      final roomWithArrears = sampleRoom.copyWith(
        previousBalanceDue: 1500,
        paidAmount: 10000,
      );
      final bill = BillingCalculator.calculateBill(room: roomWithArrears);

      expect(bill.totalDue, 14680); // 13180 + 1500
      expect(bill.paidAmount, 10000);
      expect(bill.remainingBalance, 4680);
      expect(bill.status, BillPaymentStatus.partial);
    });

    test('marks bill as paid when paidAmount covers totalDue', () {
      final paidRoom = sampleRoom.copyWith(paidAmount: 13180);
      final bill = BillingCalculator.calculateBill(room: paidRoom);

      expect(bill.remainingBalance, 0);
      expect(bill.status, BillPaymentStatus.paid);
    });

    test('respects custom per-room electricity tariff', () {
      final customTariff = sampleRoom.copyWith(ratePerUnit: 18);
      final bill = BillingCalculator.calculateBill(room: customTariff);

      expect(bill.electricityCharge, 756); // 42 * 18
      expect(bill.totalDue, 13306);
    });

    test('rejects negative paidAmount', () {
      expect(
        () => BillingCalculator.calculateBill(
          room: sampleRoom,
          paidAmount: -500,
        ),
        throwsArgumentError,
      );
    });
  });

  group('BillingCalculator.formatRs', () {
    test('formats whole and fractional Nepali Rupees cleanly', () {
      expect(BillingCalculator.formatRs(0), 'Rs. 0');
      expect(BillingCalculator.formatRs(630), 'Rs. 630');
      expect(BillingCalculator.formatRs(12450), 'Rs. 12,450');
      expect(BillingCalculator.formatRs(12450.5), 'Rs. 12,450.50');
    });
  });

  group('BillingCalculator.formatViberBillSummary', () {
    test('formats clean English WhatsApp/Viber breakdown with partial due', () {
      final room = sampleRoom.copyWith(
        previousBalanceDue: 1150,
        paidAmount: 10000,
      );
      final bill = BillingCalculator.calculateBill(room: room);
      final text = BillingCalculator.formatViberBillSummary(room, bill);

      expect(text, contains('BhadaBook Rent Bill — Poush 2083'));
      expect(text, contains('Namaste Sita Shrestha,'));
      expect(text, contains('Ground Floor · Room 101'));
      expect(text, contains('1240 → 1282 (42 units × Rs. 15)'));
      expect(text, contains('Base rent: Rs. 12,000'));
      expect(text, contains('Electricity (42 units × Rs. 15): Rs. 630'));
      expect(text, contains('Water fee: Rs. 400'));
      expect(text, contains('Waste fee: Rs. 150'));
      expect(text, contains('Previous due: Rs. 1,150'));
      expect(text, contains('Total due: Rs. 14,330'));
      expect(text, contains('Paid: Rs. 10,000'));
      expect(text, contains('Balance carry-forward: Rs. 4,330'));
    });

    test('supports localized Nepali summary labels', () {
      final bill = BillingCalculator.calculateBill(room: sampleRoom);
      const nepaliLabels = ViberSummaryLabels(
        header: 'BhadaBook भाडा बिल — Poush 2083',
        greeting: 'नमस्ते Sita Shrestha,',
        roomLine: 'कोठा: Ground Floor · कोठा 101',
        meterLine: 'सब-मिटर: 1240 → 1282 (42 युनिट × Rs. 15)',
        baseRent: 'मासिक भाडा',
        electricity: 'बिजुली (42 युनिट × Rs. 15)',
        waterFee: 'पानी शुल्क',
        wasteFee: 'फोहोर शुल्क',
        previousDue: 'अघिल्लो बाँकी',
        totalDue: 'जम्मा तिर्नुपर्ने',
        paidAmount: 'तिरेको रकम',
        remainingBalance: 'अर्को महिनामा सार्ने बाँकी',
        footer: 'धन्यवाद! — BhadaBook बाट पठाइएको',
      );
      final text = BillingCalculator.formatViberBillSummary(
        sampleRoom,
        bill,
        labels: nepaliLabels,
      );

      expect(text, contains('नमस्ते Sita Shrestha,'));
      expect(text, contains('मासिक भाडा: Rs. 12,000'));
      expect(text, contains('जम्मा तिर्नुपर्ने: Rs. 13,180'));
      expect(text, contains('धन्यवाद! — BhadaBook बाट पठाइएको'));
    });
  });

  group('LedgerRepository persistence round-trips', () {
    setUpAll(() {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    });

    test('SqfliteLedgerRepository saves and reloads rooms and readings', () async {
      final db = await databaseFactory.openDatabase(inMemoryDatabasePath);
      addTearDown(db.close);
      await db.execute('PRAGMA foreign_keys = ON');
      for (final migration in migrations) {
        await migration.run(db, (path) async => File(path).readAsString());
      }

      final repo = SqfliteLedgerRepository(db);
      expect(await repo.load(), isNull);

      final seed = LedgerSeedData.kathmanduDemo(DateTime(2026, 12, 18));
      await repo.saveAll(seed.rooms, seed.readings);

      final reloaded = await repo.load();
      expect(reloaded, isNotNull);
      expect(reloaded!.rooms, seed.rooms);
      expect(reloaded.readings.length, seed.readings.length);
    });

    test('PrefsLedgerRepository saves and reloads rooms and readings', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = PrefsLedgerRepository(prefs);

      expect(await repo.load(), isNull);

      final seed = LedgerSeedData.kathmanduDemo(DateTime(2026, 12, 18));
      await repo.saveAll(seed.rooms, seed.readings);

      final reloaded = await repo.load();
      expect(reloaded, isNotNull);
      expect(reloaded!.rooms, seed.rooms);
      expect(reloaded.readings.length, seed.readings.length);
    });
  });
}
