-- Inizializzazione database IoT
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS postgis_topology;

CREATE TABLE IF NOT EXISTS sensori (
    id SERIAL PRIMARY KEY,
    sensor_id VARCHAR(50) UNIQUE,
    tipo VARCHAR(50),
    latitude DECIMAL(10,6),
    longitude DECIMAL(10,6),
    attivo BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS sensor_data (
    id SERIAL PRIMARY KEY,
    sensor_id VARCHAR(50),
    timestamp TIMESTAMPTZ DEFAULT NOW(),
    latitude DECIMAL(10,6),
    longitude DECIMAL(10,6),
    data JSONB,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Inserisci sensori di esempio
INSERT INTO sensori (sensor_id, tipo, latitude, longitude) VALUES
('sensor_001', 'air_quality', 45.4642, 9.1900),
('sensor_002', 'traffic', 45.4660, 9.1950),
('sensor_003', 'weather', 45.4620, 9.1850)
ON CONFLICT (sensor_id) DO NOTHING;
