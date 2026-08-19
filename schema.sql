-- Enable the uuid-ossp extension if it's not already enabled
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- -----------------------------------------------------
-- ENUMS
-- -----------------------------------------------------
CREATE TYPE tree_status AS ENUM ('Healthy', 'Needs Water', 'Needs Attention', 'Critical', 'Dead');
CREATE TYPE user_role AS ENUM ('Citizen', 'FieldWorker', 'Admin', 'Government Officer', 'Caretaker', 'Community User', 'Public User');
CREATE TYPE alert_severity AS ENUM ('INFO', 'WARNING', 'CRITICAL');
CREATE TYPE alert_type AS ENUM ('MOISTURE', 'HUMIDITY', 'TEMPERATURE', 'WATER_LEVEL', 'LOCATION_DRIFT', 'SYSTEM');

-- -----------------------------------------------------
-- TABLE: users
-- -----------------------------------------------------
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  email TEXT UNIQUE NOT NULL,
  role user_role NOT NULL DEFAULT 'Community User',
  points INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- -----------------------------------------------------
-- TABLE: trees
-- -----------------------------------------------------
CREATE TABLE trees (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  tree_code TEXT UNIQUE NOT NULL, -- e.g., TREE-0001
  species TEXT NOT NULL,
  variety TEXT,
  plantation_date TIMESTAMPTZ,
  organization TEXT,
  owner_id UUID REFERENCES users(id),
  contact_number TEXT,
  latitude DOUBLE PRECISION NOT NULL,
  longitude DOUBLE PRECISION NOT NULL,
  water_source TEXT,
  plantation_area TEXT,
  initial_height DOUBLE PRECISION,
  status tree_status NOT NULL DEFAULT 'Healthy',
  health_score INTEGER NOT NULL DEFAULT 100 CHECK (health_score >= 0 AND health_score <= 100),
  qr_code_url TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- -----------------------------------------------------
-- TABLE: sensor_data
-- -----------------------------------------------------
CREATE TABLE sensor_data (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  tree_id TEXT NOT NULL REFERENCES trees(tree_code) ON DELETE CASCADE,
  soil_moisture DOUBLE PRECISION,
  temperature DOUBLE PRECISION,
  humidity DOUBLE PRECISION,
  water_level DOUBLE PRECISION,
  latitude DOUBLE PRECISION, -- To check for location drift
  longitude DOUBLE PRECISION,
  recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- -----------------------------------------------------
-- TABLE: alerts
-- -----------------------------------------------------
CREATE TABLE alerts (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  tree_id TEXT NOT NULL REFERENCES trees(tree_code) ON DELETE CASCADE,
  type alert_type NOT NULL,
  severity alert_severity NOT NULL,
  message TEXT NOT NULL,
  resolved BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  resolved_at TIMESTAMPTZ,
  resolved_by UUID REFERENCES users(id)
);

-- -----------------------------------------------------
-- TABLE: watering_records
-- -----------------------------------------------------
CREATE TABLE watering_records (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  tree_id TEXT NOT NULL REFERENCES trees(tree_code) ON DELETE CASCADE,
  user_id UUID REFERENCES users(id),
  amount_liters DOUBLE PRECISION,
  watered_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- -----------------------------------------------------
-- TABLE: tree_photos
-- -----------------------------------------------------
CREATE TABLE tree_photos (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  tree_id TEXT NOT NULL REFERENCES trees(tree_code) ON DELETE CASCADE,
  user_id UUID REFERENCES users(id),
  photo_url TEXT NOT NULL, -- Could be a Supabase storage URL or Base64 for demo
  type TEXT NOT NULL DEFAULT 'general', -- e.g., 'initial', 'growth', 'damage'
  latitude DOUBLE PRECISION,
  longitude DOUBLE PRECISION,
  uploaded_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- -----------------------------------------------------
-- TABLE: rewards
-- -----------------------------------------------------
CREATE TABLE rewards (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  tree_id TEXT REFERENCES trees(tree_code) ON DELETE SET NULL,
  action_type TEXT NOT NULL, -- e.g., 'WATER', 'PHOTO_UPLOAD', 'ADOPT'
  points_awarded INTEGER NOT NULL,
  awarded_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- -----------------------------------------------------
-- ROW LEVEL SECURITY (RLS) SETUP
-- -----------------------------------------------------
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE trees ENABLE ROW LEVEL SECURITY;
ALTER TABLE sensor_data ENABLE ROW LEVEL SECURITY;
ALTER TABLE alerts ENABLE ROW LEVEL SECURITY;
ALTER TABLE watering_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE tree_photos ENABLE ROW LEVEL SECURITY;
ALTER TABLE rewards ENABLE ROW LEVEL SECURITY;

-- Read Access: Allow everyone (including anonymous public users scanning a QR) to read public tree data
CREATE POLICY "Enable read access for all users" ON users FOR SELECT USING (true);
CREATE POLICY "Enable read access for all users" ON trees FOR SELECT USING (true);
CREATE POLICY "Enable read access for all users" ON sensor_data FOR SELECT USING (true);
CREATE POLICY "Enable read access for all users" ON alerts FOR SELECT USING (true);
CREATE POLICY "Enable read access for all users" ON watering_records FOR SELECT USING (true);
CREATE POLICY "Enable read access for all users" ON tree_photos FOR SELECT USING (true);
CREATE POLICY "Enable read access for all users" ON rewards FOR SELECT USING (true);

-- Insert Access: For the hackathon MVP, we can allow authenticated or anonymous (if not using strict auth) to insert data
-- NOTE: In production, these should be locked down to specific roles or edge functions.
CREATE POLICY "Enable insert access for all" ON sensor_data FOR INSERT WITH CHECK (true);
CREATE POLICY "Enable insert access for all" ON trees FOR INSERT WITH CHECK (true);
CREATE POLICY "Enable update access for all" ON trees FOR UPDATE USING (true);
CREATE POLICY "Enable insert access for all" ON alerts FOR INSERT WITH CHECK (true);
CREATE POLICY "Enable update access for all" ON alerts FOR UPDATE USING (true);
CREATE POLICY "Enable insert access for all" ON watering_records FOR INSERT WITH CHECK (true);
CREATE POLICY "Enable insert access for all" ON tree_photos FOR INSERT WITH CHECK (true);
CREATE POLICY "Enable insert access for all" ON rewards FOR INSERT WITH CHECK (true);
CREATE POLICY "Enable update access for all" ON users FOR UPDATE USING (true);
