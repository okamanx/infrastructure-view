# Infrastructure View - 3D Land Parcel Visualization App

A cross-platform Flutter mobile application that displays real-time 3D maps of land parcels with infrastructure scoring, investment tracking, and ROI estimation.

## 🎯 Features

### Core Features
- **3D Map View** - Interactive map with OpenStreetMap tiles
- **Land Parcel Visualization** - Color-coded land parcels based on status
- **Infrastructure Scoring** - AI-powered scoring based on:
  - Road access (25%)
  - Water supply (20%)
  - Electricity (20%)
  - Internet connectivity (15%)
  - School distance (10%)
  - Hospital distance (10%)
- **Investment Tracking** - Invest in land development projects
- **ROI Estimation** - Calculate projected returns
- **Real-time Updates** - Live data synchronization via Supabase

### Land Status Types
- 🟢 **Available** - Available for Sale
- 🔵 **Investment** - Investment Project
- 🟡 **Under Construction** - Currently being developed
- 🔴 **Sold** - Already sold

## 🛠 Tech Stack

- **Frontend**: Flutter (Dart) - Cross-platform mobile app
- **Backend**: Supabase (PostgreSQL + PostGIS)
- **Maps**: OpenStreetMap + Flutter Map
- **State Management**: Provider
- **Real-time**: Supabase Realtime

## 📋 Prerequisites

- Flutter SDK (>=3.0.0)
- Dart SDK
- Supabase account (free tier available)
- Android Studio / Xcode (for mobile development)

## 🚀 Setup Instructions

### 1. Clone and Install Dependencies

```bash
# Install Flutter dependencies
flutter pub get
```

### 2. Configure Supabase

1. Create a Supabase project at [supabase.com](https://supabase.com)
2. Enable PostGIS extension in your Supabase project
3. Run the database schema:

```bash
# Connect to your Supabase SQL editor and run:
database/schema.sql
```

4. Update Supabase credentials in `lib/config/supabase_config.dart`:

```dart
class SupabaseConfig {
  static const String url = 'YOUR_SUPABASE_URL';
  static const String anonKey = 'YOUR_SUPABASE_ANON_KEY';
}
```

### 3. Prepare Land Parcel Data

You need to import land parcel data (GeoJSON format) into your Supabase database. You can:

1. **Use QGIS** to prepare GeoJSON files from cadastral data
2. **Import via Supabase Dashboard** or use the PostGIS functions
3. **Add infrastructure facilities** (roads, water, electricity, etc.) to the `infrastructure_facilities` table

Example SQL to insert a land parcel:

```sql
INSERT INTO lands (
  parcel_id,
  geo_polygon,
  centroid,
  area_sqm,
  price,
  status,
  owner_name
) VALUES (
  'PARCEL-001',
  ST_GeogFromText('POLYGON((77.2090 28.6139, 77.2100 28.6139, 77.2100 28.6149, 77.2090 28.6149, 77.2090 28.6139))'),
  ST_GeogFromText('POINT(77.2095 28.6144)'),
  1000.00,
  5000000.00,
  'available',
  'John Doe'
);
```

### 4. Run the App

```bash
# For Android
flutter run

# For iOS
flutter run -d ios

# For Web (limited map support)
flutter run -d chrome
```

## 📁 Project Structure

```
lib/
├── config/
│   └── supabase_config.dart      # Supabase configuration
├── models/
│   ├── land_model.dart            # Land parcel model
│   └── project_model.dart         # Investment project model
├── services/
│   ├── land_service.dart          # Land data service
│   ├── project_service.dart       # Project/investment service
│   └── infrastructure_scoring_service.dart  # Scoring algorithm
├── providers/
│   ├── land_provider.dart         # Land state management
│   └── map_provider.dart          # Map state management
├── screens/
│   ├── home_screen.dart           # Main map screen
│   ├── land_detail_screen.dart   # Land details view
│   └── investment_screen.dart    # Investment interface
├── widgets/
│   ├── land_polygon_layer.dart   # Map polygon rendering
│   └── infrastructure_meter.dart # Infrastructure score widget
└── main.dart                      # App entry point

database/
└── schema.sql                     # Database schema with PostGIS
```

## 🗄 Database Schema

The app uses PostgreSQL with PostGIS extension for spatial data:

- **lands** - Land parcel data with GeoJSON polygons
- **projects** - Investment project information
- **investments** - User investment records
- **infrastructure_facilities** - Infrastructure points (roads, schools, etc.)

See `database/schema.sql` for complete schema.

## 🧮 Infrastructure Scoring Algorithm

The infrastructure score is calculated using a weighted formula:

```
Score = (road * 0.25) + 
        (water * 0.20) + 
        (electricity * 0.20) + 
        (internet * 0.15) + 
        (school_score * 0.10) + 
        (hospital_score * 0.10)
```

Distance-based scoring:
- **0-1km**: 100 points
- **1-2km**: 75 points
- **2-3km**: 50 points
- **3-5km**: 25 points
- **>5km**: 0 points

## 💰 Investment Feature

Users can:
- View investment projects
- See expected ROI percentages
- Track project progress
- Calculate projected returns
- Make investments (minimum amount required)

ROI Calculation:
```
ROI = (Future Value - Investment) / Investment * 100
```

## 🔄 Real-time Updates

The app uses Supabase Realtime to:
- Update land status changes
- Sync new land parcels
- Update project progress
- Track investment changes

## 🎨 UI/UX Features

- Material Design 3
- Google Fonts (Inter)
- Color-coded status indicators
- Interactive map with tap gestures
- Infrastructure score visualization
- Responsive layouts

## 🚧 Future Enhancements

### Phase 2
- [ ] True 3D map rendering (MapLibre GL)
- [ ] Terrain elevation data
- [ ] 3D building visualization
- [ ] Advanced filtering

### Phase 3
- [ ] AI price prediction
- [ ] Growth prediction models
- [ ] Risk scoring (flood, legal)
- [ ] Investment recommendation engine
- [ ] Blockchain-based land records

## 📝 Legal Considerations

⚠️ **IMPORTANT**: 
- Ensure land data is legally obtained
- Government approvals may be required
- Financial investment features may require regulatory compliance (SEBI, SEC, etc.)
- Consult legal experts before deploying investment features

## 🤝 Contributing

Contributions are welcome! Please:
1. Fork the repository
2. Create a feature branch
3. Submit a pull request

## 📄 License

This project is open source and available under the MIT License.

## 🆘 Support

For issues and questions:
- Check the [Issues](../../issues) page
- Review Supabase documentation
- Check Flutter documentation

## 🙏 Acknowledgments

- OpenStreetMap for free map tiles
- Supabase for backend infrastructure
- Flutter team for the framework

---

**Built with ❤️ using Flutter and Supabase**


