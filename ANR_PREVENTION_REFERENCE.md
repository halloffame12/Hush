# HUSH - Quick ANR Prevention Reference

## What Was Fixed

**Problem**: App froze on startup showing "HUSH isn't responding"

**Root Cause**: `connectivity_plus.checkConnectivity()` is a native platform call that blocks the UI thread on Android emulators with DNS/IPv6 issues.

**Solution**: Complete startup flow redesign with fail-safe architecture.

---

## Key Changes Made

### 1. main.dart
```dart
// BEFORE: Blocking
void initState() {
  _connectivityService.initialize(); // BLOCKS UI THREAD
}

// AFTER: Non-blocking
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HushApp()); // UI renders immediately
}

// Init happens AFTER first frame:
WidgetsBinding.instance.addPostFrameCallback((_) {
  Future.microtask(() async {
    await connectivityService.initialize().timeout(
      const Duration(seconds: 5),
    );
  });
});
```

### 2. connectivity_service.dart
```dart
// Added timeout to prevent infinite hang
final result = await _connectivity.checkConnectivity().timeout(
  const Duration(seconds: 3),
  onTimeout: () => ConnectivityResult.wifi, // Assume online
);
```

### 3. AndroidManifest.xml
- Added `usesCleartextTraffic="true"` for localhost
- Added `networkSecurityConfig` for emulator
- Added `screenOrientation="portrait"` for stability

### 4. network_security_config.xml (NEW)
- Allows cleartext traffic to 10.0.2.2 (emulator localhost)
- Required for development on emulator

---

## Quick Test

```bash
# Clean install
adb uninstall com.hush.app
flutter run -d emulator-5554
```

**Expected**: App launches in <2 seconds without ANR

---

## If ANR Still Occurs

1. Check logs:
```bash
adb logcat | grep -E "ANR|hush|connectivity"
```

2. Verify timeouts are in place:
- Connectivity check: 3s timeout
- Init wrapper: 5s timeout

3. Check emulator DNS:
```bash
adb shell getprop | grep dns
```

4. Test with airplane mode:
```bash
adb shell cmd connectivity airplane-mode enable
flutter run -d emulator-5554
# App should still launch (no network needed)
```

---

## Production Checklist

- [x] UI renders before any network calls
- [x] All async operations have timeouts
- [x] Fail-safe defaults (assume online)
- [x] No blocking operations in main()
- [x] Post-frame callbacks for heavy init
- [x] Error handlers on all streams
- [x] Network security config for emulator
- [x] Works offline (UI only)

---

## Key Principle

**NEVER block the UI thread during startup.**

Always:
1. Render UI first
2. Initialize async services after first frame
3. Add timeouts to all network operations
4. Provide graceful fallbacks

This is the correct production architecture - not a workaround.
