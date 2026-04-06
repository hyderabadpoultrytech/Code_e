CREATE TABLE IF NOT EXISTS sensor_data (
    time TIMESTAMPTZ NOT NULL,
    device_id VARCHAR(17) REFERENCES devices(id) ON DELETE CASCADE,
    temperature REAL,
    humidity REAL,
    ammonia_ppm REAL,
    water_flow_count INTEGER,
    audio_rms REAL
);

-- Convert the standard table into a hypertable partitioned by the 'time' column
SELECT create_hypertable('sensor_data', 'time', if_not_exists => TRUE);

-- Create an index to quickly lookup telemetry points by device_id and time
CREATE INDEX IF NOT EXISTS ix_sensor_data_device_time ON sensor_data (device_id, time DESC);
