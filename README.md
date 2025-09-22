# Attendance Manager

A cross-platform Flutter application for managing student attendance and marks. Built with Supabase for authentication and database management.

## Features

- **Google OAuth Authentication** - Secure sign-in with Google
- **Batch & Section Management** - Organize students into batches and sections
- **Student Management** - CRUD operations with import/export functionality
- **Attendance Tracking** - Sequential marking with Present/Absent/Pass options
- **Attendance History** - View and export past attendance sessions
- **Marks Management** - Record scores, notes, and star ratings
- **Import/Export** - Support for JSON and CSV formats
- **Responsive Design** - Optimized for mobile-first with tablet/desktop support
- **Data Security** - Row-level security with Supabase

## Setup Instructions

### Prerequisites

- Flutter SDK (3.0 or later)
- Dart 3.0 or later
- Supabase account

### Supabase Setup

1. **Create a new Supabase project** at [supabase.com](https://supabase.com)

2. **Enable Google OAuth:**
   - Go to Authentication → Providers
   - Enable Google provider
   - Add your Google OAuth credentials

3. **Configure Redirect URLs:**
   Add the following URLs in Authentication → URL Configuration:
   - For web: `http://localhost:3000` (or your web domain)
   - For Android: `com.example.attendance_manager://signin-callback`
   - For iOS: `com.example.attendance-manager://signin-callback`

4. **Run the database schema:**
   - Go to SQL Editor in your Supabase dashboard
   - Copy and paste the contents of `supabase/schema.sql`
   - Execute the SQL to create tables and policies

5. **Get your credentials:**
   - Go to Settings → API
   - Copy your Project URL and anon/public key

### Application Setup

1. **Clone and configure:**
   ```bash
   cd attendance_manager
   flutter pub get
   ```

2. **Update Supabase credentials:**
   Edit `lib/supabase_initializer.dart` and replace:
   ```dart
   static const String supabaseUrl = 'YOUR_SUPABASE_URL';
   static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
   ```

3. **Platform-specific configuration:**

   **Android:**
   - Update `android/app/build.gradle` with your package name
   - Ensure the redirect URL matches your OAuth settings

   **iOS:**
   - Update `ios/Runner/Info.plist` with URL schemes
   - Ensure bundle ID matches your OAuth settings

   **Web:**
   - Ensure your web domain is added to Supabase redirect URLs

### Running the App

```bash
# Web
flutter run -d chrome

# Android
flutter run -d android

# iOS
flutter run -d ios

# Desktop
flutter run -d windows
flutter run -d macos
flutter run -d linux
```

## Usage Guide

### Getting Started

1. **Sign In** - Use Google OAuth to authenticate
2. **Create Batches** - Go to Manage → Add batches (e.g., "Class 10A")
3. **Create Sections** - Add sections to batches (e.g., "Section A")
4. **Add Students** - Add students individually or import from CSV/JSON

### Taking Attendance

1. Go to Attendance tab → Take Attendance
2. Select batch and section
3. Click "Start Attendance"
4. For each student, choose:
   - **Present (P)** - Student is present
   - **Absent (A)** - Student is absent
   - **Pass** - Skip marking (stores null in database)
5. View summary at the end with attendance statistics

### Managing Marks

1. Go to Marksheet tab → Manage Marks
2. Select batch and section
3. For each student, you can:
   - Add marks with title, score, notes, and star rating (0-5)
   - View all marks for a student
   - Delete individual mark records

### Import/Export

**Student Import Formats:**

CSV format:
```csv
id,section_id,name,student_code,notes,stars
,section_id_here,John Doe,S001,Good student,5
,section_id_here,Jane Smith,S002,,3
```

JSON format:
```json
[
  {
    "name": "John Doe",
    "student_code": "S001",
    "notes": "Good student",
    "stars": 5
  }
]
```

**Export Options:**
- Students: JSON or CSV format
- Attendance Sessions: JSON with full details
- Preview data before importing/exporting

## Troubleshooting

### OAuth Issues

**"Invalid redirect URL" error:**
- Ensure redirect URLs in Supabase match your app configuration
- For Android: Check package name in `build.gradle`
- For iOS: Check bundle ID in `Info.plist`
- For Web: Ensure domain is added to Supabase settings

**Google Sign-in not working:**
- Verify Google OAuth is enabled in Supabase
- Check Google Cloud Console OAuth configuration
- Ensure redirect URIs match in both Google and Supabase

### Database Issues

**"Row Level Security" errors:**
- Ensure you're signed in
- Check that policies are created correctly
- Verify the SQL schema was executed properly

**Data not loading:**
- Check network connection
- Verify Supabase URL and key are correct
- Check browser console (web) or device logs for errors

### Import/Export Issues

**CSV import failing:**
- Ensure CSV has proper headers
- Check for special characters or encoding issues
- Verify section_id exists if provided

**File download not working:**
- On mobile: Check storage permissions
- On web: Ensure pop-ups are allowed
- Try different file formats

## Architecture

### Project Structure
```
lib/
├── main.dart                 # App entry point
├── supabase_initializer.dart # Supabase configuration
├── app_router.dart          # Navigation routing
├── models/                  # Data models
├── services/               # Business logic
├── pages/                  # UI screens
├── widgets/               # Reusable components
└── utils/                 # Helper functions
```

### Key Dependencies

- `supabase_flutter` - Backend services
- `go_router` - Navigation
- `provider` - State management
- `file_picker` - File selection
- `file_saver` - File downloads
- `csv` - CSV processing
- `intl` - Date formatting

## Security Features

- **Row Level Security (RLS)** - All data scoped to authenticated user
- **Google OAuth** - Secure authentication
- **PKCE Flow** - Enhanced OAuth security
- **Data Isolation** - Users can only access their own data

## Performance Considerations

- **Mobile-first design** - Optimized for touch interfaces
- **Responsive layouts** - Adapts to different screen sizes
- **Efficient queries** - Minimal database calls
- **Lazy loading** - Load data when needed

## Support

For issues and questions:
1. Check this README for common problems
2. Review Supabase documentation
3. Check Flutter documentation for platform-specific issues

## License

This project is built as an educational example. Modify and use as needed for your requirements.