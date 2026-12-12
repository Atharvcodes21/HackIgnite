# SOS Guardian - Personal Emergency SOS App

A Flutter-based mobile application for HackIgnite PS04 - Personal Emergency SOS & Trusted Responder Coordination App.

## Features Implemented

### Must-Have Features (MVP)
1. **Trusted Contact Setup & Safe SOS Trigger**
   - Primary and secondary contacts with priority ordering
   - One-tap SOS button with 5-second cancellation countdown
   - Visual feedback with pulse animation

2. **Continuous Location & Telemetry Sharing**
   - Live GPS coordinates with high accuracy
   - Movement trajectory tracking
   - Battery percentage monitoring
   - Background location services

3. **Responder Acknowledgment & ETA Tracking**
   - Three status states: Acknowledged, En Route, Resolved
   - Live distance and ETA calculation
   - Real-time responder location on map

4. **Timer-Driven Escalation & Access Controls**
   - Configurable escalation timeout (default 2 minutes)
   - Automatic escalation to secondary contacts
   - Clear resolution and stop-sharing controls

5. **Multi-User SOS Detection & Location-Based Alert Coordination**
   - Proximity-based incident grouping (500m radius, 10min window)
   - Individual user tracking within incidents
   - Incident center location calculation
   - Independent acknowledgment/resolution per user

### Optional Extensions (Simulated)
- SMS fallback payload preparation
- Safe-journey check-in timer framework

## Tech Stack

- **Framework**: Flutter 3.19+
- **Language**: Dart 3.2+
- **State Management**: flutter_bloc (BLoC pattern)
- **Backend**: Supabase (PostgreSQL + Realtime + Auth)
- **Maps**: Google Maps Flutter
- **Location**: Geolocator + Background Services
- **Notifications**: Flutter Local Notifications
- **Storage**: Hive (local) + SharedPreferences
- **Architecture**: Clean Architecture with Domain-Driven Design

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── src/
│   ├── core/
│   │   ├── constants/        # App constants
│   │   ├── errors/           # Exceptions, Failures, Result types
│   │   ├── utils/            # Theme, Router, AppUtils
│   │   └── widgets/          # Shared widgets (CustomButton, CustomTextField)
│   ├── data/
│   │   ├── datasources/      # Data sources
│   │   ├── models/           # Data models (DTOs)
│   │   └── repositories/     # Repository implementations
│   ├── domain/
│   │   ├── entities/         # Domain entities
│   │   ├── repositories/     # Repository interfaces
│   │   └── usecases/         # Business logic use cases
│   ├── presentation/
│   │   ├── bloc/             # BLoC state management
│   │   ├── pages/            # UI Pages
│   │   │   ├── auth/         # Auth pages (Login, Register, Verify)
│   │   │   ├── home/         # Home dashboard
│   │   │   ├── sos/          # SOS flow pages
│   │   │   ├── contacts/     # Contact management
│   │   │   ├── responder/    # Responder dashboard
│   │   │   └── settings/     # Settings pages
│   │   └── widgets/          # Feature-specific widgets
│   └── services/             # Platform services
│       ├── supabase/         # Supabase client
│       ├── location/         # Location tracking
│       ├── notifications/    # Local notifications
│       └── background/       # Background services
```

## Getting Started

### Prerequisites
- Flutter SDK 3.19+
- Dart SDK 3.2+
- Android Studio / VS Code
- Supabase account (free tier)

### Installation

1. Clone the repository
```bash
cd sos_app
```

2. Install dependencies
```bash
flutter pub get
```

3. Configure Supabase
   - Create a Supabase project at https://supabase.com
   - Run the migration in `supabase/migrations/20241212000000_initial_schema.sql`
   - Copy your project URL and anon key

4. Set environment variables
```bash
# Option 1: Create .env file
echo "SUPABASE_URL=https://your-project.supabase.co" > .env
echo "SUPABASE_ANON_KEY=your-anon-key" >> .env

# Option 2: Pass during build
flutter run --dart-define=SUPABASE_URL=https://your-project.supabase.co --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

5. Run the app
```bash
flutter run
```

### Building for Release

```bash
# Android
flutter build apk --release --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...

# iOS
flutter build ios --release --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
```

## Key Implementation Details

### SOS Flow
1. User taps SOS button → 5-second countdown starts
2. User can cancel during countdown
3. After countdown: Alert created, location sharing starts
4. Primary contacts notified via push notification
5. Escalation timer starts (configurable, default 2 min)
6. If no acknowledgment → Secondary contacts notified
7. Responders can: Acknowledge → En Route → Resolve
8. User can cancel or resolve at any time

### Multi-User Incident Detection
- When SOS triggered, check for nearby active alerts (500m, 10min)
- If found, group into existing incident or create new
- Track each user independently within incident
- Responder sees all users in incident on single map

### Background Location
- Uses `flutter_background_service` for Android
- Foreground service with persistent notification
- Configurable update interval (default 10 seconds)
- Battery-optimized with distance filter

### Offline Support
- Local Hive storage for SOS history
- SharedPreferences for settings
- Queue location updates when offline
- Sync when connectivity restored

## Evaluation Criteria Mapping

| Criteria | Weight | Implementation |
|----------|--------|----------------|
| Alert dispatch & cancellation reliability | 25% | Countdown with cancel, reliable Supabase writes |
| Acknowledgment & timeout escalation | 30% | 3-state responder flow, timer-based escalation |
| Live location update consistency | 20% | 10s interval, background service, trajectory |
| Privacy & access controls | 15% | RLS policies, contact-type permissions |
| Mobile usability | 10% | Material 3, animations, responsive design |

## Demo Script

1. **Setup**: Create 2-3 test accounts, add each other as contacts
2. **Trigger SOS**: From User A, tap SOS button
3. **Countdown**: Show 5-second cancellation window
4. **Active Alert**: Observe live location on User A device
5. **Responder View**: Switch to User B (primary contact)
6. **Acknowledge**: User B taps "Acknowledge"
7. **En Route**: User B taps "En Route" with simulated location
7. **Resolve**: User B taps "Resolve"
8. **Escalation**: Wait for timeout without acknowledgment
9. **Multi-user**: Trigger SOS from User C near User A
10. **Incident View**: Responder sees grouped incident

## Free Tier Compliance

- ✅ Supabase Free Tier (500MB DB, 50k MAU)
- ✅ Google Maps Free Tier ($200/month credit)
- ✅ No paid third-party services
- ✅ All notifications local (FCM optional)
- ✅ Simulated SMS fallback (no Twilio needed)

## License

MIT License - Built for HackIgnite 2026
