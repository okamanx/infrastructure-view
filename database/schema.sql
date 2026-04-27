-- ============================================
-- Infrastructure View - Database Schema
-- Supabase PostgreSQL with PostGIS Extension
-- ============================================

-- Enable PostGIS extension for spatial data
CREATE EXTENSION IF NOT EXISTS postgis;

-- ============================================
-- ENUMS
-- ============================================

CREATE TYPE land_status AS ENUM (
  'available',      -- 🟢 Available for Sale
  'investment',     -- 🔵 Investment Project
  'under_construction', -- 🟡 Under Construction
  'sold'            -- 🔴 Sold
);

CREATE TYPE project_status AS ENUM (
  'planning',
  'in_progress',
  'completed',
  'cancelled'
);

-- ============================================
-- INFRASTRUCTURE FACILITIES TABLE
-- ============================================

CREATE TABLE infrastructure_facilities (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name VARCHAR(255) NOT NULL,
  facility_type VARCHAR(50) NOT NULL, -- 'road', 'water', 'electricity', 'internet', 'school', 'hospital', 'market'
  location GEOGRAPHY(POINT, 4326) NOT NULL,
  coverage_radius_meters INTEGER DEFAULT 1000,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_infra_facilities_location ON infrastructure_facilities USING GIST(location);
CREATE INDEX idx_infra_facilities_type ON infrastructure_facilities(facility_type);

-- ============================================
-- LANDS TABLE
-- ============================================

CREATE TABLE lands (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  parcel_id VARCHAR(100) UNIQUE NOT NULL,
  
  -- Spatial Data (PostGIS Polygon)
  geo_polygon GEOGRAPHY(POLYGON, 4326) NOT NULL,
  centroid GEOGRAPHY(POINT, 4326) NOT NULL,
  
  -- Basic Info
  area_sqm DECIMAL(12, 2) NOT NULL,
  price DECIMAL(15, 2),
  status land_status NOT NULL DEFAULT 'available',
  
  -- Owner/Seller Info
  owner_name VARCHAR(255),
  owner_contact VARCHAR(100),
  is_public BOOLEAN DEFAULT true,
  
  -- Infrastructure Score (calculated)
  infra_score INTEGER DEFAULT 0, -- 0-100
  road_access_score INTEGER DEFAULT 0,
  water_score INTEGER DEFAULT 0,
  electricity_score INTEGER DEFAULT 0,
  internet_score INTEGER DEFAULT 0,
  school_distance_meters INTEGER,
  hospital_distance_meters INTEGER,
  market_distance_meters INTEGER,
  
  -- Metadata
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  CONSTRAINT valid_infra_score CHECK (infra_score >= 0 AND infra_score <= 100)
);

CREATE INDEX idx_lands_polygon ON lands USING GIST(geo_polygon);
CREATE INDEX idx_lands_centroid ON lands USING GIST(centroid);
CREATE INDEX idx_lands_status ON lands(status);
CREATE INDEX idx_lands_infra_score ON lands(infra_score);

-- ============================================
-- PROJECTS TABLE (Investment Projects)
-- ============================================

CREATE TABLE projects (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  land_id UUID NOT NULL REFERENCES lands(id) ON DELETE CASCADE,
  
  -- Project Info
  name VARCHAR(255) NOT NULL,
  description TEXT,
  status project_status DEFAULT 'planning',
  
  -- Investment Details
  total_project_value DECIMAL(15, 2) NOT NULL,
  minimum_investment DECIMAL(15, 2) NOT NULL,
  current_investment DECIMAL(15, 2) DEFAULT 0,
  roi_expected_percent DECIMAL(5, 2) NOT NULL, -- Expected ROI percentage
  duration_months INTEGER NOT NULL,
  
  -- Risk & Progress
  risk_score INTEGER DEFAULT 50, -- 0-100 (lower is safer)
  completion_percent INTEGER DEFAULT 0,
  
  -- Timeline
  start_date DATE,
  expected_completion_date DATE,
  actual_completion_date DATE,
  
  -- Metadata
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  CONSTRAINT valid_roi CHECK (roi_expected_percent >= -100 AND roi_expected_percent <= 1000),
  CONSTRAINT valid_completion CHECK (completion_percent >= 0 AND completion_percent <= 100)
);

CREATE INDEX idx_projects_land_id ON projects(land_id);
CREATE INDEX idx_projects_status ON projects(status);

-- ============================================
-- INVESTMENTS TABLE
-- ============================================

CREATE TABLE investments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  user_id UUID NOT NULL, -- Supabase auth.users.id
  
  -- Investment Details
  amount DECIMAL(15, 2) NOT NULL,
  investment_date TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  -- Returns
  expected_return DECIMAL(15, 2),
  actual_return DECIMAL(15, 2),
  
  -- Status
  status VARCHAR(50) DEFAULT 'active', -- 'active', 'completed', 'cancelled'
  
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_investments_project_id ON investments(project_id);
CREATE INDEX idx_investments_user_id ON investments(user_id);

-- ============================================
-- FUNCTIONS
-- ============================================

-- Function to calculate distance between two points (Haversine)
CREATE OR REPLACE FUNCTION calculate_distance(
  point1 GEOGRAPHY(POINT, 4326),
  point2 GEOGRAPHY(POINT, 4326)
) RETURNS DECIMAL AS $$
BEGIN
  RETURN ST_Distance(point1, point2);
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- Function to calculate infrastructure score for a land parcel
CREATE OR REPLACE FUNCTION calculate_infrastructure_score(
  land_centroid GEOGRAPHY(POINT, 4326)
) RETURNS JSONB AS $$
DECLARE
  road_score INTEGER := 0;
  water_score INTEGER := 0;
  electricity_score INTEGER := 0;
  internet_score INTEGER := 0;
  school_dist INTEGER;
  hospital_dist INTEGER;
  market_dist INTEGER;
  final_score INTEGER;
BEGIN
  -- Road Access (within 500m = 100, 1km = 75, 2km = 50, 5km = 25, >5km = 0)
  SELECT COALESCE(
    CASE 
      WHEN MIN(ST_Distance(land_centroid, location)) <= 500 THEN 100
      WHEN MIN(ST_Distance(land_centroid, location)) <= 1000 THEN 75
      WHEN MIN(ST_Distance(land_centroid, location)) <= 2000 THEN 50
      WHEN MIN(ST_Distance(land_centroid, location)) <= 5000 THEN 25
      ELSE 0
    END, 0
  ) INTO road_score
  FROM infrastructure_facilities
  WHERE facility_type = 'road';
  
  -- Water Supply (similar logic)
  SELECT COALESCE(
    CASE 
      WHEN MIN(ST_Distance(land_centroid, location)) <= 1000 THEN 100
      WHEN MIN(ST_Distance(land_centroid, location)) <= 2000 THEN 75
      WHEN MIN(ST_Distance(land_centroid, location)) <= 5000 THEN 50
      ELSE 0
    END, 0
  ) INTO water_score
  FROM infrastructure_facilities
  WHERE facility_type = 'water';
  
  -- Electricity
  SELECT COALESCE(
    CASE 
      WHEN MIN(ST_Distance(land_centroid, location)) <= 2000 THEN 100
      WHEN MIN(ST_Distance(land_centroid, location)) <= 5000 THEN 75
      ELSE 0
    END, 0
  ) INTO electricity_score
  FROM infrastructure_facilities
  WHERE facility_type = 'electricity';
  
  -- Internet
  SELECT COALESCE(
    CASE 
      WHEN MIN(ST_Distance(land_centroid, location)) <= 2000 THEN 100
      WHEN MIN(ST_Distance(land_centroid, location)) <= 5000 THEN 50
      ELSE 0
    END, 0
  ) INTO internet_score
  FROM infrastructure_facilities
  WHERE facility_type = 'internet';
  
  -- School Distance
  SELECT CAST(MIN(ST_Distance(land_centroid, location)) AS INTEGER)
  INTO school_dist
  FROM infrastructure_facilities
  WHERE facility_type = 'school';
  
  -- Hospital Distance
  SELECT CAST(MIN(ST_Distance(land_centroid, location)) AS INTEGER)
  INTO hospital_dist
  FROM infrastructure_facilities
  WHERE facility_type = 'hospital';
  
  -- Market Distance
  SELECT CAST(MIN(ST_Distance(land_centroid, location)) AS INTEGER)
  INTO market_dist
  FROM infrastructure_facilities
  WHERE facility_type = 'market';
  
  -- Calculate weighted final score
  -- Formula: (road*0.25) + (water*0.20) + (electricity*0.20) + (internet*0.15) + 
  --          (school_score*0.10) + (hospital_score*0.10)
  final_score := CAST(
    (road_score * 0.25) +
    (water_score * 0.20) +
    (electricity_score * 0.20) +
    (internet_score * 0.15) +
    (LEAST(COALESCE(school_dist, 10000), 5000) / 50.0 * 0.10) +
    (LEAST(COALESCE(hospital_dist, 10000), 5000) / 50.0 * 0.10)
  AS INTEGER);
  
  -- Ensure score is between 0-100
  final_score := GREATEST(0, LEAST(100, final_score));
  
  RETURN jsonb_build_object(
    'infra_score', final_score,
    'road_access_score', road_score,
    'water_score', water_score,
    'electricity_score', electricity_score,
    'internet_score', internet_score,
    'school_distance_meters', school_dist,
    'hospital_distance_meters', hospital_dist,
    'market_distance_meters', market_dist
  );
END;
$$ LANGUAGE plpgsql;

-- Trigger to update infrastructure score when land is created/updated
CREATE OR REPLACE FUNCTION update_land_infrastructure_score()
RETURNS TRIGGER AS $$
DECLARE
  score_data JSONB;
BEGIN
  score_data := calculate_infrastructure_score(NEW.centroid);
  
  NEW.infra_score := (score_data->>'infra_score')::INTEGER;
  NEW.road_access_score := (score_data->>'road_access_score')::INTEGER;
  NEW.water_score := (score_data->>'water_score')::INTEGER;
  NEW.electricity_score := (score_data->>'electricity_score')::INTEGER;
  NEW.internet_score := (score_data->>'internet_score')::INTEGER;
  NEW.school_distance_meters := (score_data->>'school_distance_meters')::INTEGER;
  NEW.hospital_distance_meters := (score_data->>'hospital_distance_meters')::INTEGER;
  NEW.market_distance_meters := (score_data->>'market_distance_meters')::INTEGER;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_land_infra_score
  BEFORE INSERT OR UPDATE OF centroid ON lands
  FOR EACH ROW
  EXECUTE FUNCTION update_land_infrastructure_score();

-- ============================================
-- VIEWS
-- ============================================

-- View for lands with project info
CREATE VIEW lands_with_projects AS
SELECT 
  l.*,
  p.id as project_id,
  p.name as project_name,
  p.status as project_status,
  p.total_project_value,
  p.minimum_investment,
  p.roi_expected_percent,
  p.completion_percent
FROM lands l
LEFT JOIN projects p ON l.id = p.land_id AND p.status != 'cancelled';

-- ============================================
-- SAMPLE DATA (Optional - for testing)
-- ============================================

-- Insert sample infrastructure facilities
-- Note: Replace coordinates with your actual location data

-- Example: Insert a road facility
-- INSERT INTO infrastructure_facilities (name, facility_type, location)
-- VALUES ('Main Highway', 'road', ST_GeogFromText('POINT(77.2090 28.6139)'));

-- Example: Insert a land parcel
-- INSERT INTO lands (parcel_id, geo_polygon, centroid, area_sqm, price, status, owner_name)
-- VALUES (
--   'PARCEL-001',
--   ST_GeogFromText('POLYGON((77.2090 28.6139, 77.2100 28.6139, 77.2100 28.6149, 77.2090 28.6149, 77.2090 28.6139))'),
--   ST_GeogFromText('POINT(77.2095 28.6144)'),
--   1000.00,
--   5000000.00,
--   'available',
--   'John Doe'
-- );

-- ============================================
-- ROW LEVEL SECURITY (RLS) Policies
-- ============================================

-- Enable RLS
ALTER TABLE lands ENABLE ROW LEVEL SECURITY;
ALTER TABLE projects ENABLE ROW LEVEL SECURITY;
ALTER TABLE investments ENABLE ROW LEVEL SECURITY;

-- Public read access for lands (if is_public = true)
CREATE POLICY "Public lands are viewable by everyone"
  ON lands FOR SELECT
  USING (is_public = true);

-- Users can view their own investments
CREATE POLICY "Users can view own investments"
  ON investments FOR SELECT
  USING (auth.uid() = user_id);

-- Users can create their own investments
CREATE POLICY "Users can create own investments"
  ON investments FOR INSERT
  WITH CHECK (auth.uid() = user_id);


