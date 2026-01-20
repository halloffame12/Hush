# HUSH Backend Deployment Guide

## Introduction

This document explains how to deploy the HUSH backend to production using Render and connect it to the Flutter application.

### Purpose

HUSH requires a publicly accessible backend server for real-time messaging. This guide covers:

- Deploying the Node.js backend to Render
- Configuring the public URL
- Connecting the Flutter app to production
- Verifying the deployment

### What is Render

Render is a cloud platform that hosts web services. For HUSH:

- Provides automatic HTTPS endpoints
- Handles WebSocket connections for Socket.IO
- Offers a free tier for development and small-scale production

### The Backend URL

Once deployed, your backend will be accessible at:

```
https://your-backend.onrender.com
```

This URL replaces `http://localhost:3000` in the Flutter app configuration.

---

## Prerequisites

Before deploying, ensure you have:

- **GitHub account** with backend code pushed to a repository
- **Render account** (sign up at render.com, free tier available)
- **Backend repository** containing the `/backend` directory from HUSH
- **Node.js 16+** specified in backend configuration
- **Environment variables** documented (see below)

---

## Backend Deployment on Render

### Step 1: Connect GitHub to Render

1. Log in to Render (render.com)
2. Click "New +" in the dashboard
3. Select "Web Service"
4. Click "Connect GitHub" or "Connect GitLab"
5. Authorize Render to access your repositories
6. Select the repository containing your HUSH backend

### Step 2: Create Web Service

Configure the service with these settings:

**Name**
- Enter: `hush-backend` or `hush`
- This becomes part of your URL: `https://your-backend.onrender.com`

**Region**
- Select the region closest to your users
- Common choices: Oregon (US West), Frankfurt (Europe), Singapore (Asia)

**Branch**
- Select: `main` or `master` (whichever contains your latest code)

**Root Directory**
- Enter: `backend`
- This tells Render where your Node.js application lives

**Runtime**
- Select: `Node`
- Version: Render auto-detects from `package.json` (Node 16+)

**Build Command**
- Enter: `npm install`
- This installs dependencies before starting the server

**Start Command**
- Enter: `node server.js` or `npm start`
- Ensure this matches the script in your `backend/package.json`

**Instance Type**
- Select: `Free` for development
- Note: Free tier may experience cold starts (15-30 second delay on first request after inactivity)

### Step 3: Deploy

1. Click "Create Web Service"
2. Render begins building and deploying
3. Wait for "Live" status in the dashboard (typically 2-5 minutes)
4. Your backend URL will appear at the top of the service page

---

## Environment Variables Setup

Environment variables configure your backend without hardcoding sensitive values.

### Required Variables

Add these in the Render dashboard under "Environment":

**PORT**
- Value: `3000` (Render overrides this automatically, but set for consistency)
- Purpose: Defines the port your Node.js server listens on

**NODE_ENV**
- Value: `production`
- Purpose: Signals production mode (disables verbose logging, enables optimizations)

**CORS_ORIGIN**
- Value: `*` (allows all origins) or specific domain if needed
- Purpose: Controls which domains can connect to your backend

**MAX_MESSAGE_LENGTH**
- Value: `500`
- Purpose: Limits message size to prevent abuse

**MAX_USERNAME_LENGTH**
- Value: `30`
- Purpose: Limits alias length

### Optional Variables (if added to backend later)

**DATABASE_URL**
- Only if you add a database (PostgreSQL, MongoDB, etc.)
- Format depends on database provider

**JWT_SECRET**
- Only if you add authentication
- Use a strong, random string (never commit this to Git)

### How to Add Variables in Render

1. Open your service in Render dashboard
2. Navigate to "Environment" tab
3. Click "Add Environment Variable"
4. Enter key and value
5. Click "Save Changes"
6. Render automatically redeploys with new variables

### Why Not Hardcode

Hardcoding values in backend code creates security risks:

- Secrets exposed in Git history
- Cannot change values without redeploying code
- Different values for dev/staging/production become difficult

Environment variables separate configuration from code.

---

## Making the Backend Public

Render automatically makes your backend publicly accessible once deployed.

### Automatic HTTPS

- Render provides free SSL certificates
- All traffic uses HTTPS by default
- No manual certificate setup required
- Certificates renew automatically

### Finding Your Public URL

1. Open your service in Render dashboard
2. Look for the URL at the top: `https://your-backend.onrender.com`
3. Copy this URL - you will use it in the Flutter app

### Testing Public Access

Open the URL in a browser:

```
https://your-backend.onrender.com/health
```

Expected response:

```json
{
  "status": "ok",
  "users": 0,
  "rooms": 4,
  "uptime": 123.456
}
```

If you see this, your backend is live and accessible.

### Free Tier Behavior

Important notes for free tier:

- **Cold starts**: After 15 minutes of inactivity, Render spins down the service
- **First request delay**: Next request takes 15-30 seconds as Render restarts the service
- **Subsequent requests**: Normal speed once service is running
- **Upgrade option**: Paid plans eliminate cold starts

This is acceptable for development and small-scale use. Users may experience initial delays.

---

## Connecting Render URL to Flutter App

You must update the Flutter app to use the production backend URL instead of localhost.

### Recommended Approach: Central Configuration File

This is the safest and most maintainable method.

**File Location**
```
lib/config/app_config.dart
```

**Current Configuration (Development)**
```dart
class AppConfig {
  static const String backendUrl = 'http://localhost:3000';
  // ... other config
}
```

**Updated Configuration (Production)**
```dart
class AppConfig {
  static const String backendUrl = 'https://your-backend.onrender.com';
  // ... other config
}
```

**Why This Works**
- Single source of truth for backend URL
- All providers and services import from this file
- Change once, applies everywhere
- Easy to switch between dev and production

### Alternative Approach 1: Environment Variables (Advanced)

Use Flutter's build configuration to switch URLs automatically.

Create separate config files:
- `lib/config/app_config_dev.dart` with localhost
- `lib/config/app_config_prod.dart` with Render URL

Use build flags to select the correct file. This requires more setup but allows building for both environments without code changes.

### Alternative Approach 2: Conditional Logic (Not Recommended)

```dart
static String get backendUrl {
  if (kDebugMode) {
    return 'http://localhost:3000';
  } else {
    return 'https://your-backend.onrender.com';
  }
}
```

This works but mixes concerns. Use only if central config is not feasible.

### After Updating the URL

1. Save `app_config.dart`
2. Rebuild the Flutter app:
   ```bash
   flutter build apk --release
   ```
3. Install the new APK on your device
4. Test that the app connects to the production backend

### Verifying the Connection

Check Flutter logs when app starts:

```
Socket connected to https://your-backend.onrender.com
```

If you see connection errors, verify:
- URL is correct (no trailing slash)
- Backend is running on Render
- Device has internet access

---

## Making the App Work for Public Users

HUSH does not require Play Store submission for users to access it.

### Distribution via APK

Users can install the app by:

1. Downloading the APK file (e.g., from Google Drive, Dropbox, or direct link)
2. Enabling "Install from Unknown Sources" in Android settings
3. Opening the APK file to install

This works for testing, internal distribution, or small-scale launches.

### Backend Accessibility

Once deployed to Render:

- Backend is accessible from any device with internet
- No VPN or special network configuration required
- Works on mobile data, WiFi, or any connection type
- No authentication required unless you add it intentionally

### Play Store (Optional)

Play Store submission is required only if you want:

- Wider distribution through official channels
- User trust from Play Store presence
- Automatic updates for users

For private use, testing, or small groups, APK distribution is sufficient.

---

## Testing the Deployment

Use this checklist to verify everything works correctly.

### Backend Health Check

1. Open browser
2. Navigate to: `https://your-backend.onrender.com/health`
3. Verify JSON response with `status: "ok"`

If health check fails:
- Check Render dashboard for service status
- Review logs for errors
- Verify environment variables are set

### App Connection Test

1. Build and install the updated APK on a device
2. Open HUSH app
3. Generate an alias and enter lobby
4. Check logs for: "Socket connected"
5. Verify online count updates

If connection fails:
- Verify URL in `app_config.dart` matches Render URL exactly
- Check device has internet access
- Review Flutter console for connection errors
- Ensure backend is not sleeping (make a health check request first)

### Socket Functionality Test

1. Join a public room (e.g., "Tech")
2. Send a message
3. Verify message appears in chat
4. Open second device with HUSH installed
5. Join same room from second device
6. Send message from second device
7. Verify first device receives it

If messages don't work:
- Check Render logs for Socket.IO connection events
- Verify CORS settings allow connections
- Ensure PORT environment variable is set

### Render Dashboard Logs

1. Open Render dashboard
2. Select your service
3. Click "Logs" tab
4. Watch for real-time events:
   - "Client connected"
   - "User joined"
   - "Message in [room]"

Logs help debug issues when app behavior is unexpected.

---

## Common Mistakes and Fixes

### Mistake 1: App Cannot Connect

**Symptom**
- App shows "disconnected" status
- Online count stays at 0
- Messages don't send

**Causes**
- Wrong URL in app config (check for typos)
- Using HTTP instead of HTTPS
- Backend service is stopped

**Fix**
1. Verify URL in `app_config.dart` exactly matches Render URL
2. Ensure URL starts with `https://` not `http://`
3. Check Render dashboard shows service as "Live"
4. Make a health check request to wake service from cold start
5. Rebuild and reinstall app

### Mistake 2: Backend Sleeping

**Symptom**
- First connection takes 15-30 seconds
- App works after initial delay
- Happens after app hasn't been used for 15+ minutes

**Cause**
- Free tier spins down after inactivity

**Fix**
- This is expected behavior on free tier
- Inform users to wait on first connection
- Upgrade to paid tier to eliminate cold starts
- Add a loading indicator in app for better UX

### Mistake 3: CORS Issues

**Symptom**
- Browser console shows CORS errors
- Mobile app works but web version doesn't

**Cause**
- CORS_ORIGIN environment variable not set or too restrictive

**Fix**
1. Add CORS_ORIGIN environment variable in Render
2. Set value to `*` to allow all origins
3. Or set to specific domain if needed for security

### Mistake 4: Wrong Environment Variables

**Symptom**
- Backend crashes on startup
- "Missing required configuration" errors in logs

**Cause**
- Environment variables not set in Render dashboard

**Fix**
1. Review required variables in Prerequisites section
2. Add missing variables in Render Environment tab
3. Save changes (triggers automatic redeploy)

### Mistake 5: Port Mismatch

**Symptom**
- Backend starts but doesn't respond to requests

**Cause**
- Backend listening on wrong port
- Not using Render's PORT environment variable

**Fix**
Ensure your backend uses the PORT variable:

```javascript
const PORT = process.env.PORT || 3000;
server.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});
```

Render automatically sets PORT - your code must read it.

---

## Security Notes

### Secrets in Flutter

Do not store sensitive data in the Flutter app:

- API keys
- Database passwords
- JWT secrets
- Private encryption keys

The Flutter app is compiled but not fully secure. Anyone can decompile the APK.

### Backend as Security Boundary

All security logic must live in the backend:

- Input validation
- Rate limiting
- Authentication (if added)
- Authorization (if added)

Never trust client-side validation alone.

### HTTPS is Mandatory

Render provides HTTPS automatically. This means:

- All data encrypted in transit
- WebSocket connections secured
- No manual SSL certificate management

Never downgrade to HTTP in production.

### Environment Variables

Store sensitive values only in Render environment variables:

- Never commit secrets to Git
- Use `.env.example` for documentation only
- Production secrets stay in Render dashboard

---

## Final Verification Checklist

Before considering deployment complete, verify:

### Backend Status

- [ ] Service shows "Live" in Render dashboard
- [ ] Health endpoint responds correctly
- [ ] Logs show clean startup with no errors
- [ ] URL is accessible from browser

### App Configuration

- [ ] `app_config.dart` updated with Render URL
- [ ] Release APK built with production config
- [ ] APK tested on physical device (not just emulator)

### Functionality

- [ ] App connects to backend successfully
- [ ] Online count updates correctly
- [ ] Messages send and receive
- [ ] Multiple devices can communicate
- [ ] Network interruptions handled gracefully

### URL Stability

- [ ] Render URL noted and documented
- [ ] URL shared with team members or testers
- [ ] No plans to change service name (URL changes if name changes)

### Distribution

- [ ] APK file available for distribution
- [ ] Installation instructions provided to users
- [ ] Users can access backend from any network

When all items are checked, HUSH is ready for production use.

---

## Quick Reference

**Render Dashboard**: https://dashboard.render.com

**Health Check**: `https://your-backend.onrender.com/health`

**App Config File**: `lib/config/app_config.dart`

**Build Release APK**: `flutter build apk --release`

**View Logs**: Render Dashboard > Your Service > Logs

**Environment Variables**: Render Dashboard > Your Service > Environment

---

This deployment guide is current as of 2025-2026. Render's interface and features may evolve. Consult Render's official documentation for platform-specific updates.
