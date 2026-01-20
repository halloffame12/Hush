# HUSH 🕊️

**Silent presence, real conversation.**

HUSH is a production-ready anonymous chat application built with Flutter and Node.js. It provides real-time communication without identity, history, or noise.

## Features

✅ **Anonymous Entry** - Temporary aliases, no registration  
✅ **Live Lobby** - See online count in real-time  
✅ **Random Matching** - One-to-one anonymous conversations  
✅ **Public Rooms** - Themed spaces (Quiet, Tech, Music, Night)  
✅ **Private Whispers** - Request direct chats  
✅ **Real-time Messaging** - Socket.IO powered  
✅ **Zero History** - Everything is ephemeral  
✅ **Minimal Design** - Calm, intentional UI  

## Tech Stack

### Frontend
- **Flutter** (Dart)
- Material 3 with custom theme
- Provider for state management
- go_router for navigation
- socket_io_client for real-time

### Backend
- **Node.js** + Express
- Socket.IO for WebSocket communication
- In-memory storage (stateless)
- Deployable to Render, Railway, Heroku, AWS

## Quick Start

### Prerequisites
- Flutter SDK (stable channel)
- Node.js 16+
- Android SDK (API 21-35)

### 1. Install Dependencies

```bash
# Frontend
flutter pub get

# Backend
cd backend
npm install
```

### 2. Start Backend

```bash
cd backend
npm start
```

Backend runs on `http://localhost:3000`

### 3. Run Flutter App

```bash
flutter run
```

## Project Structure

```
hush/
├── lib/
│   ├── config/           # App configuration
│   ├── models/           # Data models
│   ├── navigation/       # GoRouter setup
│   ├── providers/        # State management
│   ├── screens/          # UI screens
│   ├── services/         # Connectivity, etc.
│   ├── theme/            # Custom Material theme
│   └── main.dart         # App entry point
├── backend/
│   ├── handlers/         # Socket event handlers
│   ├── server.js         # Main server file
│   └── package.json      # Node dependencies
├── android/              # Android native code
├── test/                 # Unit tests
└── DEPLOYMENT.md         # Build & deploy guide
```

## Android Support

- **Minimum SDK**: 21 (Android 5.0)
- **Target SDK**: 35 (Android 15)
- **Compile SDK**: 35

Supports all Android devices from 2015-2026.

## Building

### Debug APK
```bash
flutter build apk --debug
```
Output: `build/app/outputs/flutter-apk/hush-debug.apk`

### Release APK
```bash
flutter build apk --release
```
Output: `build/app/outputs/flutter-apk/hush.apk`

### App Bundle (Play Store)
```bash
flutter build appbundle --release
```
Output: `build/app/outputs/bundle/release/hush.aab`

See [DEPLOYMENT.md](DEPLOYMENT.md) for complete build instructions.

## Configuration

### Backend URL

Update `lib/config/app_config.dart`:

```dart
// Development
static const String backendUrl = 'http://localhost:3000';

// Production
static const String backendUrl = 'https://your-backend.com';
```

### Environment Variables (Backend)

Create `backend/.env`:

```env
PORT=3000
NODE_ENV=production
CORS_ORIGIN=*
MAX_MESSAGE_LENGTH=500
```

## Branding

- **App Name**: HUSH
- **Package**: com.hush.app
- **Colors**:
  - Background: `#0B0B0C`
  - Surface: `#121214`
  - Accent: `#6E6E73`
  - Text: `#EDEDED`

All Flutter defaults removed. No visible framework traces.

## Testing

```bash
# Run unit tests
flutter test

# Analyze code
flutter analyze

# Check for issues
flutter doctor
```

## Deployment

### Frontend (Android)
1. Build release APK or AAB
2. Test on multiple devices
3. Submit to Play Store

### Backend
Deploy to:
- **Render**: Auto-deploy from Git
- **Railway**: One-click deploy
- **Heroku**: Git push deploy
- **AWS EC2**: Docker or direct
- **Google Cloud Run**: Container

See [DEPLOYMENT.md](DEPLOYMENT.md) for detailed instructions.

## Features in Detail

### Anonymous Entry
- Generate random alias or create custom
- No email, password, or personal data
- Session-only identity

### Live Lobby
- Real-time online user count
- Quick access to features
- Clean navigation

### Random Matching
- Instant pairing with available users
- One-to-one anonymous chat
- Disconnect anytime

### Public Rooms
- **Quiet**: Minimal conversation
- **Tech**: Technology discussions
- **Music**: Share discoveries
- **Night**: Late-night thoughts

### Real-time Messaging
- Socket.IO powered
- Instant delivery
- Typing indicators
- Graceful disconnection

## Security & Privacy

- No data persistence
- No user tracking
- Input validation
- Rate limiting (backend)
- No analytics by default
- Ephemeral sessions

## Performance

- 60 FPS target
- Optimized for low-end devices
- Adaptive layouts
- Network-aware
- Memory efficient

## Compatibility

### Devices
- Phones (all sizes)
- Tablets (7" and 10")
- Foldables
- Android 5.0+ (API 21+)

### Orientations
- Portrait
- Landscape
- Adaptive layouts

## Development

### Add a Feature
1. Create models in `lib/models/`
2. Add provider in `lib/providers/`
3. Build UI in `lib/screens/`
4. Update backend handlers
5. Test thoroughly

### Debugging
```bash
# Run in debug mode
flutter run --debug

# Profile mode for performance
flutter run --profile

# Release mode testing
flutter run --release
```

## Contributing

This is a complete, production-ready application. To extend:

1. Fork the repository
2. Create a feature branch
3. Test thoroughly
4. Submit pull request

## License

MIT License - See LICENSE file

## Credits

Built with:
- Flutter & Dart
- Socket.IO
- Express.js
- Material Design 3

## Support

For issues or questions:
- Check [DEPLOYMENT.md](DEPLOYMENT.md)
- Review backend logs
- Test with `flutter doctor`
- Verify backend health: `http://localhost:3000/health`

---

**HUSH** - No noise. Just presence. 🕊️

