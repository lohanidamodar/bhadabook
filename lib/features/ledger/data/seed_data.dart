import 'package:nepali_utils/nepali_utils.dart';

import '../models/meter_reading.dart';
import '../models/room.dart';
import '../services/billing_calculator.dart';

/// Current Bikram Sambat month label, e.g. `Poush 2083`.
String currentBsMonthLabel([DateTime? now]) {
  final bs = (now ?? DateTime.now()).toNepaliDateTime();
  return NepaliDateFormat('MMMM yyyy', Language.english).format(bs);
}

/// Current Bikram Sambat short date label, e.g. `03 Poush 2083`.
String formatBsDate(DateTime date) {
  final bs = date.toNepaliDateTime();
  return NepaliDateFormat('dd MMMM yyyy', Language.english).format(bs);
}

/// Realistic pre-seeded Kathmandu rooms & meter history for workshop demos.
class LedgerSeedData {
  const LedgerSeedData({required this.rooms, required this.readings});

  final List<Room> rooms;
  final List<MeterReading> readings;

  factory LedgerSeedData.kathmanduDemo([DateTime? referenceDate]) {
    final now = referenceDate ?? DateTime.now();
    final monthLabel = currentBsMonthLabel(now);
    final prevMonthDate = DateTime(now.year, now.month - 1, 2);
    final currMonthDate = DateTime(now.year, now.month, 2);
    final prevBs = formatBsDate(prevMonthDate);
    final currBs = formatBsDate(currMonthDate);

    // Room 101: Paid in full
    // Base 12,000 + (42 * 15 = 630) + Water 400 + Waste 150 = 13,180
    final room101 = Room(
      id: 'room-101',
      floor: 'Ground Floor',
      roomNumber: '101',
      tenantName: 'Sita Shrestha',
      baseRent: 12000,
      ratePerUnit: BillingCalculator.defaultRatePerUnit,
      waterFee: 400,
      wasteFee: 150,
      previousMeterReading: 1240,
      currentMeterReading: 1282,
      previousBalanceDue: 0,
      paidAmount: 13180,
      billingMonthLabel: monthLabel,
    );

    // Room 201: Partial payment (Rs. 10,000 paid out of Rs. 17,670 -> Rs. 7,670 carry-forward)
    // Base 15,000 + (58 * 15 = 870) + Water 500 + Waste 150 + Prev due 1,150 = 17,670
    final room201 = Room(
      id: 'room-201',
      floor: 'First Floor',
      roomNumber: '201',
      tenantName: 'Bikash Gurung',
      baseRent: 15000,
      ratePerUnit: BillingCalculator.defaultRatePerUnit,
      waterFee: 500,
      wasteFee: 150,
      previousMeterReading: 2410,
      currentMeterReading: 2468,
      previousBalanceDue: 1150,
      paidAmount: 10000,
      billingMonthLabel: monthLabel,
    );

    // Room 202: Unpaid
    // Base 11,500 + (34 * 15 = 510) + Water 400 + Waste 150 = 12,560
    final room202 = Room(
      id: 'room-202',
      floor: 'First Floor',
      roomNumber: '202',
      tenantName: 'Prakash Tamang',
      baseRent: 11500,
      ratePerUnit: BillingCalculator.defaultRatePerUnit,
      waterFee: 400,
      wasteFee: 150,
      previousMeterReading: 980,
      currentMeterReading: 1014,
      previousBalanceDue: 0,
      paidAmount: 0,
      billingMonthLabel: monthLabel,
    );

    // Room 301: Unpaid with custom tariff (Rs. 16/unit for rooftop AC/heater sub-meter)
    // Base 18,000 + (75 * 16 = 1,200) + Water 600 + Waste 200 + Prev due 2,500 = 22,500
    final room301 = Room(
      id: 'room-301',
      floor: 'Top Floor',
      roomNumber: '301',
      tenantName: 'Anisha Karki',
      baseRent: 18000,
      ratePerUnit: 16,
      waterFee: 600,
      wasteFee: 200,
      previousMeterReading: 3120,
      currentMeterReading: 3195,
      previousBalanceDue: 2500,
      paidAmount: 0,
      billingMonthLabel: monthLabel,
    );

    final readings = <MeterReading>[
      MeterReading(
        id: 'rd-101-1',
        roomId: room101.id,
        previousReading: 1202,
        currentReading: 1240,
        unitsConsumed: 38,
        recordedAt: prevMonthDate,
        bsDateLabel: prevBs,
      ),
      MeterReading(
        id: 'rd-101-2',
        roomId: room101.id,
        previousReading: 1240,
        currentReading: 1282,
        unitsConsumed: 42,
        recordedAt: currMonthDate,
        bsDateLabel: currBs,
      ),
      MeterReading(
        id: 'rd-201-1',
        roomId: room201.id,
        previousReading: 2358,
        currentReading: 2410,
        unitsConsumed: 52,
        recordedAt: prevMonthDate,
        bsDateLabel: prevBs,
      ),
      MeterReading(
        id: 'rd-201-2',
        roomId: room201.id,
        previousReading: 2410,
        currentReading: 2468,
        unitsConsumed: 58,
        recordedAt: currMonthDate,
        bsDateLabel: currBs,
      ),
      MeterReading(
        id: 'rd-202-1',
        roomId: room202.id,
        previousReading: 950,
        currentReading: 980,
        unitsConsumed: 30,
        recordedAt: prevMonthDate,
        bsDateLabel: prevBs,
      ),
      MeterReading(
        id: 'rd-202-2',
        roomId: room202.id,
        previousReading: 980,
        currentReading: 1014,
        unitsConsumed: 34,
        recordedAt: currMonthDate,
        bsDateLabel: currBs,
      ),
      MeterReading(
        id: 'rd-301-1',
        roomId: room301.id,
        previousReading: 3055,
        currentReading: 3120,
        unitsConsumed: 65,
        recordedAt: prevMonthDate,
        bsDateLabel: prevBs,
      ),
      MeterReading(
        id: 'rd-301-2',
        roomId: room301.id,
        previousReading: 3120,
        currentReading: 3195,
        unitsConsumed: 75,
        recordedAt: currMonthDate,
        bsDateLabel: currBs,
      ),
    ];

    return LedgerSeedData(
      rooms: [room101, room201, room202, room301],
      readings: readings,
    );
  }
}
