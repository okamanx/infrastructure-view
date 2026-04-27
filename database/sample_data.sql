-- ============================================
-- Sample Data for Infrastructure View
-- Run this after schema.sql to populate test data
-- ============================================

-- Sample Infrastructure Facilities
-- Note: Coordinates are examples (Delhi, India area). Replace with your actual location data.

-- Roads
INSERT INTO infrastructure_facilities (name, facility_type, location, coverage_radius_meters)
VALUES 
  ('Main Highway', 'road', ST_GeogFromText('POINT(77.2090 28.6139)'), 500),
  ('Secondary Road', 'road', ST_GeogFromText('POINT(77.2150 28.6200)'), 300);

-- Water Supply
INSERT INTO infrastructure_facilities (name, facility_type, location, coverage_radius_meters)
VALUES 
  ('Water Treatment Plant', 'water', ST_GeogFromText('POINT(77.2100 28.6140)'), 2000);

-- Electricity
INSERT INTO infrastructure_facilities (name, facility_type, location, coverage_radius_meters)
VALUES 
  ('Power Substation', 'electricity', ST_GeogFromText('POINT(77.2080 28.6120)'), 3000);

-- Internet
INSERT INTO infrastructure_facilities (name, facility_type, location, coverage_radius_meters)
VALUES 
  ('Fiber Hub', 'internet', ST_GeogFromText('POINT(77.2110 28.6150)'), 2000);

-- Schools
INSERT INTO infrastructure_facilities (name, facility_type, location, coverage_radius_meters)
VALUES 
  ('Primary School', 'school', ST_GeogFromText('POINT(77.2120 28.6160)'), 1000),
  ('High School', 'school', ST_GeogFromText('POINT(77.2070 28.6110)'), 1500);

-- Hospitals
INSERT INTO infrastructure_facilities (name, facility_type, location, coverage_radius_meters)
VALUES 
  ('City Hospital', 'hospital', ST_GeogFromText('POINT(77.2130 28.6170)'), 5000);

-- Markets
INSERT INTO infrastructure_facilities (name, facility_type, location, coverage_radius_meters)
VALUES 
  ('Central Market', 'market', ST_GeogFromText('POINT(77.2140 28.6180)'), 2000);

-- ============================================
-- Sample Land Parcels
-- ============================================

-- Available Land (Green)
INSERT INTO lands (
  parcel_id,
  geo_polygon,
  centroid,
  area_sqm,
  price,
  status,
  owner_name,
  owner_contact,
  is_public
) VALUES (
  'PARCEL-001',
  ST_GeogFromText('POLYGON((77.2090 28.6139, 77.2100 28.6139, 77.2100 28.6149, 77.2090 28.6149, 77.2090 28.6139))'),
  ST_GeogFromText('POINT(77.2095 28.6144)'),
  1000.00,
  5000000.00,
  'available',
  'John Doe',
  '+91-9876543210',
  true
);

-- Investment Project Land (Blue)
INSERT INTO lands (
  parcel_id,
  geo_polygon,
  centroid,
  area_sqm,
  price,
  status,
  owner_name,
  is_public
) VALUES (
  'PARCEL-002',
  ST_GeogFromText('POLYGON((77.2110 28.6150, 77.2120 28.6150, 77.2120 28.6160, 77.2110 28.6160, 77.2110 28.6150))'),
  ST_GeogFromText('POINT(77.2115 28.6155)'),
  1500.00,
  7500000.00,
  'investment',
  'ABC Developers',
  true
);

-- Under Construction Land (Yellow)
INSERT INTO lands (
  parcel_id,
  geo_polygon,
  centroid,
  area_sqm,
  price,
  status,
  owner_name,
  is_public
) VALUES (
  'PARCEL-003',
  ST_GeogFromText('POLYGON((77.2070 28.6110, 77.2080 28.6110, 77.2080 28.6120, 77.2070 28.6120, 77.2070 28.6110))'),
  ST_GeogFromText('POINT(77.2075 28.6115)'),
  800.00,
  4000000.00,
  'under_construction',
  'XYZ Builders',
  true
);

-- Sold Land (Red)
INSERT INTO lands (
  parcel_id,
  geo_polygon,
  centroid,
  area_sqm,
  price,
  status,
  owner_name,
  is_public
) VALUES (
  'PARCEL-004',
  ST_GeogFromText('POLYGON((77.2130 28.6170, 77.2140 28.6170, 77.2140 28.6180, 77.2130 28.6180, 77.2130 28.6170))'),
  ST_GeogFromText('POINT(77.2135 28.6175)'),
  1200.00,
  6000000.00,
  'sold',
  'Private Owner',
  true
);

-- ============================================
-- Sample Investment Project
-- ============================================

-- Get the land_id for PARCEL-002 (investment project)
INSERT INTO projects (
  land_id,
  name,
  description,
  status,
  total_project_value,
  minimum_investment,
  roi_expected_percent,
  duration_months,
  risk_score,
  completion_percent,
  start_date,
  expected_completion_date
)
SELECT 
  l.id,
  'Residential Complex Development',
  'Modern residential complex with 100 units, parking, and amenities',
  'in_progress',
  50000000.00,
  100000.00,
  25.00,
  24,
  30,
  45,
  CURRENT_DATE - INTERVAL '6 months',
  CURRENT_DATE + INTERVAL '18 months'
FROM lands l
WHERE l.parcel_id = 'PARCEL-002'
LIMIT 1;

-- ============================================
-- Notes:
-- ============================================
-- 1. Infrastructure scores will be automatically calculated by the trigger
-- 2. Replace coordinates with your actual location data
-- 3. Adjust prices and values according to your market
-- 4. Add more facilities and lands as needed


