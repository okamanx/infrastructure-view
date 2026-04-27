# How to Run the App

## Flutter Not Found?

If you see "flutter is not recognized", you need to install Flutter or add it to your PATH.

## Option 1: Install Flutter (If Not Installed)

1. **Download Flutter SDK:**
   - Go to https://flutter.dev/docs/get-started/install/windows
   - Download the Flutter SDK zip file
   - Extract to a location like `C:\src\flutter`

2. **Add Flutter to PATH:**
   - Open System Properties → Environment Variables
   - Add `C:\src\flutter\bin` to your PATH
   - Restart terminal/PowerShell

3. **Verify Installation:**
   ```powershell
   flutter doctor
   ```

## Option 2: Use Flutter if Already Installed

If Flutter is installed but not in PATH, you can:

1. **Find Flutter installation:**
   - Common locations:
     - `C:\src\flutter\bin\flutter.bat`
     - `C:\flutter\bin\flutter.bat`
     - `%LOCALAPPDATA%\Pub\Cache\bin\flutter.bat`

2. **Run using full path:**
   ```powershell
   C:\src\flutter\bin\flutter.bat pub get
   C:\src\flutter\bin\flutter.bat run
   ```

## Option 3: Use Android Studio / VS Code

1. **Android Studio:**
   - Open project in Android Studio
   - Click "Pub get" button
   - Click "Run" button

2. **VS Code:**
   - Install Flutter extension
   - Press F5 to run
   - Or use Command Palette: "Flutter: Run"

## Quick Run Commands

Once Flutter is available:

```powershell
# Install dependencies
flutter pub get

# Check for issues
flutter doctor

# List available devices
flutter devices

# Run on connected device/emulator
flutter run

# Run on specific device
flutter run -d <device-id>

# Run in Chrome (for web testing)
flutter run -d chrome
```

## Prerequisites Checklist

Before running, ensure you have:

- [ ] Flutter SDK installed
- [ ] Android Studio / Xcode (for mobile)
- [ ] Android Emulator running OR Physical device connected
- [ ] Supabase configured (see SETUP_GUIDE.md)
- [ ] Internet connection (for map tiles)

## Troubleshooting

### "No devices found"
- Start an Android emulator from Android Studio
- Or connect a physical device via USB with USB debugging enabled

### "Supabase connection error"
- Check `lib/config/supabase_config.dart` has correct credentials
- Ensure Supabase project is active

### "Map not loading"
- Check internet connection
- Verify OpenStreetMap tiles are accessible

---

**Need help?** Check SETUP_GUIDE.md for detailed instructions.


