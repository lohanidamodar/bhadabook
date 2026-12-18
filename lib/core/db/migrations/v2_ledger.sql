-- v2 — BhadaBook rooms and electricity sub-meter readings tables.

CREATE TABLE rooms (
  id                     TEXT PRIMARY KEY NOT NULL,
  floor                  TEXT NOT NULL,
  room_number            TEXT NOT NULL,
  tenant_name            TEXT NOT NULL,
  base_rent              REAL NOT NULL,
  rate_per_unit          REAL NOT NULL,
  water_fee              REAL NOT NULL,
  waste_fee              REAL NOT NULL,
  previous_meter_reading REAL NOT NULL,
  current_meter_reading  REAL NOT NULL,
  previous_balance_due   REAL NOT NULL,
  paid_amount            REAL NOT NULL,
  billing_month_label    TEXT NOT NULL,
  sort_order             INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE meter_readings (
  id               TEXT PRIMARY KEY NOT NULL,
  room_id          TEXT NOT NULL,
  previous_reading REAL NOT NULL,
  current_reading  REAL NOT NULL,
  units_consumed   REAL NOT NULL,
  recorded_at      INTEGER NOT NULL,
  bs_date_label    TEXT NOT NULL,
  FOREIGN KEY (room_id) REFERENCES rooms (id) ON DELETE CASCADE
);

CREATE INDEX idx_meter_readings_room_time
  ON meter_readings (room_id, recorded_at DESC);
