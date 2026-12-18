import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../core/db/database.dart';
import '../../../core/settings/settings_controller.dart';
import '../models/meter_reading.dart';
import '../models/room.dart';

/// Persisted snapshot of rooms and meter reading history.
class LedgerSnapshot {
  const LedgerSnapshot({required this.rooms, required this.readings});

  final List<Room> rooms;
  final List<MeterReading> readings;
}

/// Persistence contract for BhadaBook's ledger data.
///
/// Backed by `sqflite` (via `appDataDirectory()`) on Android, iOS, Windows,
/// macOS, and Linux, and by `SharedPreferences` (`localStorage`) on Web.
abstract class LedgerRepository {
  Future<LedgerSnapshot?> load();

  Future<void> saveAll(List<Room> rooms, List<MeterReading> readings);
}

/// SQLite-backed implementation for mobile and desktop platforms.
class SqfliteLedgerRepository implements LedgerRepository {
  const SqfliteLedgerRepository(this.database);

  final Database database;

  @override
  Future<LedgerSnapshot?> load() async {
    final roomRows = await database.query(
      'rooms',
      orderBy: 'sort_order ASC, room_number ASC',
    );
    if (roomRows.isEmpty) return null;

    final readingRows = await database.query(
      'meter_readings',
      orderBy: 'recorded_at DESC',
    );

    return LedgerSnapshot(
      rooms: [for (final row in roomRows) Room.fromMap(row)],
      readings: [for (final row in readingRows) MeterReading.fromMap(row)],
    );
  }

  @override
  Future<void> saveAll(List<Room> rooms, List<MeterReading> readings) async {
    await database.transaction((txn) async {
      await txn.delete('meter_readings');
      await txn.delete('rooms');

      for (var i = 0; i < rooms.length; i++) {
        await txn.insert('rooms', {
          ...rooms[i].toMap(),
          'sort_order': i,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }

      for (final reading in readings) {
        await txn.insert(
          'meter_readings',
          reading.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }
}

/// Web-safe (and widget-test-safe) implementation backed by `SharedPreferences`.
class PrefsLedgerRepository implements LedgerRepository {
  const PrefsLedgerRepository(this.preferences);

  final SharedPreferences preferences;

  static const String storageKey = 'bhadabook.ledger.v1';

  /// Synchronous read used on first frame when preferences are already open.
  LedgerSnapshot? loadSync() {
    final raw = preferences.getString(storageKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final roomsJson = (decoded['rooms'] as List<dynamic>? ?? const []);
      final readingsJson = (decoded['readings'] as List<dynamic>? ?? const []);
      return LedgerSnapshot(
        rooms: [
          for (final item in roomsJson)
            Room.fromMap(Map<String, Object?>.from(item as Map)),
        ],
        readings: [
          for (final item in readingsJson)
            MeterReading.fromMap(Map<String, Object?>.from(item as Map)),
        ],
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<LedgerSnapshot?> load() async => loadSync();

  @override
  Future<void> saveAll(List<Room> rooms, List<MeterReading> readings) async {
    final payload = jsonEncode({
      'rooms': [for (final r in rooms) r.toMap()],
      'readings': [for (final rd in readings) rd.toMap()],
    });
    await preferences.setString(storageKey, payload);
  }
}

/// Active persistence repository selected automatically by platform capability.
final ledgerRepositoryProvider = Provider<LedgerRepository>((ref) {
  final db = ref.watch(databaseProvider);
  if (db != null) return SqfliteLedgerRepository(db.raw);
  final prefs = ref.watch(sharedPreferencesProvider);
  return PrefsLedgerRepository(prefs);
});
