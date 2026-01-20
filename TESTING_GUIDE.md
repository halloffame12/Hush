# 🕊️ HUSH - Testing Guide

## Current Status: App Launched on Emulator! ✅

The app is now running on your Android emulator. Here's how to test it properly.

---

## 🎯 Phase 1: UI Testing (Without Backend) - DO THIS FIRST

### What You Can Test Right Now:

#### 1. Splash Screen ✅
- [ ] HUSH logo displays (dove emoji + text)
- [ ] Tagline visible: "Silent presence, real conversation"
- [ ] Dark theme (background: near-black)
- [ ] Auto-navigates to entry screen after 1.5 seconds
- [ ] No Flutter branding visible

#### 2. Anonymous Entry Screen ✅
- [ ] Clean, minimal design
- [ ] Alias input field present
- [ ] "Generate Random" button works
- [ ] Random alias format: `User_xxxxxxxx`
- [ ] "Enter HUSH" button enabled when alias present
- [ ] Info text explains temporary nature
- [ ] Character counter shows (max 30)
- [ ] Navigation to lobby works

#### 3. Lobby Screen ✅
- [ ] Displays "HUSH Lobby" title
- [ ] Online count card visible (will show 0 without backend)
- [ ] "Find Random User" button present
- [ ] 4 public rooms listed:
  - Quiet (volume_off icon)
  - Tech (terminal icon)
  - Music (music_note icon)
  - Night (nights_stay icon)
- [ ] Room descriptions visible
- [ ] Tapping rooms navigates to chat

#### 4. Chat Room Screen ✅
- [ ] Title shows "HUSH"
- [ ] Back button works (returns to lobby)
- [ ] Message input at bottom
- [ ] Empty state shows "Start the conversation" message
- [ ] Message input accepts text
- [ ] Send button appears when typing
- [ ] Clean, minimal chat UI

#### 5. Navigation ✅
- [ ] Splash → Entry → Lobby → Chat flows work
- [ ] Back button navigation works
- [ ] No crashes or errors
- [ ] Smooth transitions

#### 6. Responsive Design ✅
- [ ] Rotate device - layout adapts
- [ ] Keyboard appears when typing
- [ ] SafeArea respected (no cutoff)
- [ ] Scrolling works where needed

#### 7. Theme/Branding ✅
- [ ] Custom dark colors (no default blue/purple)
- [ ] Consistent color scheme throughout
- [ ] Custom typography (no Roboto look)
- [ ] Clean spacing and padding
- [ ] Professional appearance

### Expected Limitations (Without Backend):
- ⚠️ Socket connection fails (check logs for errors - this is OK)
- ⚠️ Online count stays at 0
- ⚠️ Messages don't actually send
- ⚠️ Random matching won't work
- ⚠️ Rooms appear empty

**All of the above is EXPECTED and CORRECT** without the backend running.

---

## 🚀 Phase 2: Full Testing (With Backend) - DO THIS NEXT

### Step 1: Start Backend

Open a **NEW PowerShell terminal** (keep Flutter running):

```powershell
cd C:\flutter_project\hush\backend
npm install
npm start
```

You should see:
```
🚀 HUSH Backend Server running on port 3000
📡 Socket.IO ready for connections
```

### Step 2: Reload App

In your Flutter terminal, press `r` (hot reload) or `R` (hot restart)

### What Should Now Work:

#### Backend Connection ✅
- [ ] Check Flutter logs - should see: "Socket connected"
- [ ] No connection errors
- [ ] Socket status changes from disconnected → connected

#### Live Features ✅
- [ ] Online count updates (shows 1 when you're connected)
- [ ] Can enter lobby successfully
- [ ] Rooms are accessible

#### Messaging ✅
- [ ] Type message in chat input
- [ ] Press send button
- [ ] Message appears in chat
- [ ] Message shows your alias
- [ ] Timestamp correct
- [ ] Layout proper (own messages on right)

#### Random Matching ✅
- [ ] Click "Find Random User"
- [ ] Shows "Matching..." state
- [ ] (Need 2+ users to actually match)
- [ ] Queue adds user (check backend logs)

#### Public Rooms ✅
- [ ] Click on "Quiet" room
- [ ] Successfully joins room
- [ ] Can send messages
- [ ] Messages broadcast (visible immediately)
- [ ] Room user count updates

#### Multiple Users Testing 🔥

**Open 2 instances** (2 emulators or 1 emulator + 1 real device):

1. **Device 1**:
   - Enter with alias "Alice"
   - Click "Find Random User"
   - Wait in queue

2. **Device 2**:
   - Enter with alias "Bob"
   - Click "Find Random User"
   - Should match with Alice!

3. **Test Chat**:
   - Alice sends: "Hey!"
   - Bob should see message instantly
   - Bob replies: "Hi Alice!"
   - Alice should see reply instantly

4. **Test Room Chat**:
   - Both users join "Tech" room
   - Online count shows 2
   - Messages visible to both
   - One user leaves - count updates to 1

#### Network Resilience ✅
- [ ] Turn off WiFi → app shows disconnected
- [ ] Turn on WiFi → app reconnects automatically
- [ ] Send message while offline → graceful failure
- [ ] No crashes during network changes

#### Lifecycle Testing ✅
- [ ] Press Home button (app to background)
- [ ] Return to app - socket reconnects
- [ ] Kill app - restart - no errors
- [ ] Screen rotation - no data loss

---

## 🐛 Common Issues & Solutions

### Issue 1: "Socket Connection Failed"
**Cause**: Backend not running or wrong URL  
**Fix**:
```bash
# Check backend is running
curl http://localhost:3000/health

# Should return: {"status":"ok", "users":0, ...}
```

### Issue 2: Messages Don't Send
**Cause**: Socket not connected  
**Fix**: 
- Check Flutter logs for connection errors
- Restart backend
- Hot reload app (press 'r')

### Issue 3: Online Count Always 0
**Cause**: Backend not receiving join events  
**Fix**:
- Check backend logs for "User joined" message
- Verify socket emit in Flutter logs
- Restart both backend and app

### Issue 4: App Crashes on Launch
**Cause**: Build issue  
**Fix**:
```bash
flutter clean
flutter pub get
flutter run
```

### Issue 5: Keyboard Covers Input
**Cause**: Layout issue  
**Fix**: Should already be handled with `windowSoftInputMode="adjustResize"` in AndroidManifest

---

## 📊 Testing Checklist Summary

### UI Only (No Backend) - 15 Tests
- [ ] Splash screen displays correctly
- [ ] Entry screen functional
- [ ] Alias generation works
- [ ] Navigation to lobby works
- [ ] Lobby displays correctly
- [ ] 4 rooms listed
- [ ] Room navigation works
- [ ] Chat UI displays
- [ ] Message input works
- [ ] Back navigation works
- [ ] Rotation works
- [ ] Theme consistent
- [ ] No Flutter defaults
- [ ] No crashes
- [ ] Professional appearance

### Full Stack (With Backend) - 20 Tests
- [ ] Socket connects successfully
- [ ] Online count updates
- [ ] Join events received
- [ ] Messages send successfully
- [ ] Messages display correctly
- [ ] Own vs other message styling
- [ ] Random matching queues user
- [ ] Room joining works
- [ ] Room messages broadcast
- [ ] Multiple users can chat
- [ ] Random matching pairs users
- [ ] User disconnect handled
- [ ] Network loss handled
- [ ] Network recovery works
- [ ] Background/foreground lifecycle
- [ ] App restart clean
- [ ] No memory leaks
- [ ] Smooth performance (60fps)
- [ ] No errors in logs
- [ ] Backend logs show activity

### Total: 35 Tests ✅

---

## 🎬 Quick Demo Script

Follow this to demo all features in 5 minutes:

### Minute 1: Launch & Branding
1. Launch app → Splash screen (HUSH branding)
2. Entry screen → Generate alias
3. Enter lobby

### Minute 2: Lobby & Navigation
1. Show online count
2. Browse public rooms (Quiet, Tech, Music, Night)
3. Show "Find Random User" button

### Minute 3: Chat Basics
1. Enter "Tech" room
2. Send message: "Testing HUSH!"
3. Show message appears instantly
4. Show clean UI

### Minute 4: Real-time Features
1. Open second device/emulator
2. Both join same room
3. Send messages back and forth
4. Show instant delivery
5. Show online count updates

### Minute 5: Edge Cases
1. Background app → Resume (reconnects)
2. Rotate screen (adapts)
3. Type long message (counter)
4. Leave room → return (clean state)

**Demo complete!** 🎉

---

## 📱 Device Testing Matrix

| Device Type | Android Version | RAM | Screen Size | Status |
|-------------|----------------|-----|-------------|---------|
| Emulator (x86_64) | 11+ | 2GB | 1080x1920 | ✅ Tested |
| Low-end Phone | 9 (API 28) | 2GB | 720x1280 | 🔲 TODO |
| Mid-range Phone | 12 (API 31) | 4GB | 1080x2400 | 🔲 TODO |
| High-end Phone | 14 (API 34) | 8GB | 1440x3120 | 🔲 TODO |
| Tablet | 12 (API 31) | 4GB | 1200x1920 | 🔲 TODO |
| Foldable | 13 (API 33) | 8GB | Various | 🔲 TODO |

---

## 🚀 Next Steps After Testing

### If All Tests Pass ✅
1. Deploy backend to production (Render/Railway)
2. Update `lib/config/app_config.dart` with production URL
3. Build release APK: `.\build_apk.ps1 -BuildType release`
4. Test release build on real device
5. Create app icon assets (512x512)
6. Take screenshots for Play Store
7. Build AAB: `.\build_aab.ps1`
8. Submit to Play Store! 🎉

### If Tests Fail ❌
1. Note which tests failed
2. Check Flutter logs: Look for errors
3. Check backend logs: Look for connection issues
4. Review code for the failing feature
5. Fix and re-test
6. Document issues in GitHub Issues

---

## 📝 Test Report Template

Copy this and fill it out:

```markdown
# HUSH Test Report

**Tester**: [Your Name]
**Date**: [Date]
**Build**: v1.0.0+1
**Device**: [Device/Emulator]
**Android**: [Version]

## UI Tests (No Backend)
- Splash: ✅/❌
- Entry: ✅/❌
- Lobby: ✅/❌
- Chat UI: ✅/❌
- Navigation: ✅/❌
- Theme: ✅/❌

## Full Stack Tests (With Backend)
- Socket Connection: ✅/❌
- Messaging: ✅/❌
- Rooms: ✅/❌
- Random Matching: ✅/❌
- Multi-user: ✅/❌
- Network: ✅/❌

## Issues Found
1. [Issue description]
2. [Issue description]

## Overall Status
✅ PASS / ❌ FAIL

## Notes
[Any additional observations]
```

---

## 🎯 Success Criteria

HUSH is ready for production when:

- ✅ All 35 tests pass
- ✅ No crashes or errors
- ✅ Smooth performance (60fps)
- ✅ Backend deployed and stable
- ✅ Tested on 3+ devices
- ✅ Network resilience verified
- ✅ UI/UX polished
- ✅ Documentation complete

---

**Current Status**: 🎉 App launched successfully on emulator!

**Next Action**: Complete Phase 1 UI testing, then start backend for Phase 2.

**Need Help?** Check QUICKSTART.md or DEPLOYMENT.md for more info.

🕊️ **Happy testing!**
