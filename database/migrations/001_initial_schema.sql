-- Core Entities
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE farms (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    location VARCHAR(255)
);

CREATE TABLE barns (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    farm_id UUID REFERENCES farms(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL
);

CREATE TABLE devices (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    barn_id UUID REFERENCES barns(id) ON DELETE RESTRICT,
    mac_address VARCHAR(17) UNIQUE NOT NULL
);

-- TimescaleDB Hypertable for Telemetry Data
CREATE TABLE sensor_telemetry (
    time TIMESTAMPTZ NOT NULL,
    device_id UUID REFERENCES devices(id) ON DELETE CASCADE,
    temperature NUMERIC,
    humidity NUMERIC,
    ammonia_ppm NUMERIC,
    water_flow_l_min NUMERIC,
    stress_level_db NUMERIC
);

SELECT create_hypertable('sensor_telemetry', 'time');

-- Multi-column index mapping device to time for fast retrieval
CREATE INDEX ix_sensor_telemetry_device_id_time ON sensor_telemetry (device_id, time DESC);
