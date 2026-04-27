# Quick Setup Guide

## Step-by-Step Setup

### 1. Prerequisites Check

```bash
# Check Flutter installation
flutter --version

# Check Dart version
dart --version
```

### 2. Install Dependencies

```bash
# Navigate to project directory
cd INFRASTRUCTURE-VIEW

# Install Flutter packages
flutter pub get
```

### 3. Supabase Setup

#### 3.1 Create Supabase Project

1. Go to [supabase.com](https://supabase.com)
2. Sign up / Log in
3. Click "New Project"
4. Fill in project details:
   - Name: `infrastructure-view`
   - Database Password: (save this!)
   - Region: Choose closest to you
5. Wait for project creation (~2 minutes)

#### 3.2 Enable PostGIS Extension

1. Go to your Supabase project dashboard
2. Navigate to **SQL Editor**
3. Run this command:

```sql
CREATE EXTENSION IF NOT EXISTS postgis;
```

#### 3.3 Run Database Schema

1. In SQL Editor, open `database/schema.sql`
2. Copy the entire contents
3. Paste into Supabase SQL Editor
4. Click "Run" (or press Ctrl+Enter)
5. Verify tables are created (check Table Editor)

#### 3.4 Insert Sample Data (Optional)

1. In SQL Editor, open `database/sample_data.sql`
2. Copy and run the SQL
3. This will create sample infrastructure facilities and land parcels

#### 3.5 Get API Credentials

1. Go to **Settings** → **API**
2. Copy:
   - **Project URL** (e.g., `https://xxxxx.supabase.co`)
   - **anon public key** (starts with `eyJ...`)

### 4. Configure App

1. Open `lib/config/supabase_config.dart`
2. Replace placeholders:

```dart
class SupabaseConfig {
  static const String url = 'https://your-project.supabase.co';
  static const String anonKey = 'your-anon-key-here';
}
```

### 5. Test the App

```bash
# Run on connected device/emulator
flutter run

# Or specify device
flutter devices
flutter run -d <device-id>
```

### 6. Import Real Land Data

#### Option A: Using QGIS

1. Install [QGIS](https://qgis.org)
2. Load your cadastral/land parcel data
3. Export as GeoJSON
4. Convert GeoJSON to PostGIS format
5. Import to Supabase using SQL

#### Option B: Using Supabase Dashboard

1. Prepare CSV with land data
2. Use Supabase Table Editor to import
3. Update geometry fields using SQL

#### Option C: Programmatic Import

Create a script to:
1. Read GeoJSON files
2. Convert to PostGIS format
3. Insert via Supabase API

Example SQL for inserting a polygon:

```sql
INSERT INTO lands (
  parcel_id,
  geo_polygon,
  centroid,
  area_sqm,
  price,
  status
) VALUES (
  'PARCEL-123',
  ST_GeogFromText('POLYGON((lng1 lat1, lng2 lat2, lng3 lat3, lng1 lat1))'),
  ST_GeogFromText('POINT(center_lng center_lat)'),
  1000.00,
  5000000.00,
  'available'
);
```

## Troubleshooting

### Issue: "PostGIS extension not found"

**Solution**: Run `CREATE EXTENSION postgis;` in Supabase SQL Editor

### Issue: "No lands showing on map"

**Solutions**:
1. Check if lands exist in database
2. Verify `is_public = true` for lands
3. Check map bounds match land locations
4. Ensure coordinates are in correct format (lng, lat)

### Issue: "Infrastructure score is 0"

**Solutions**:
1. Add infrastructure facilities to `infrastructure_facilities` table
2. Ensure facilities are within reasonable distance
3. Check trigger is working: `SELECT * FROM lands WHERE infra_score > 0;`

### Issue: "Map not loading"

**Solutions**:
1. Check internet connection
2. Verify OpenStreetMap tiles are accessible
3. Check Flutter Map package is installed
4. Try different zoom level

### Issue: "Supabase connection error"

**Solutions**:
1. Verify URL and API key in `supabase_config.dart`
2. Check Supabase project is active
3. Verify Row Level Security (RLS) policies allow access
4. Check network/firewall settings

## Next Steps

1. **Add Real Data**: Import your actual land parcel data
2. **Configure Infrastructure**: Add real infrastructure facility locations
3. **Customize UI**: Adjust colors, fonts, and layout
4. **Add Authentication**: Implement user login (optional)
5. **Deploy**: Build and deploy to app stores

## Testing Checklist

- [ ] App launches without errors
- [ ] Map displays correctly
- [ ] Land parcels appear on map
- [ ] Tapping land shows details
- [ ] Infrastructure scores calculate correctly
- [ ] Investment projects display
- [ ] Real-time updates work (if enabled)

## Support Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Supabase Documentation](https://supabase.com/docs)
- [PostGIS Documentation](https://postgis.net/documentation/)
- [OpenStreetMap](https://www.openstreetmap.org)

---

**Need Help?** Check the main README.md or open an issue.


