# Google Play Policy Compliance Guide

> Last updated: March 2026
> App: File Share (com.example.fileshare)
> Target: Android 14+ (API 34+)

---

## 1. CRITICAL: No APK/App Sharing

**Policy:** Device and Network Abuse + Android Developer Verification (Sept 2026)

Google is enforcing developer verification for all sideloaded apps starting September 2026.
Apps that facilitate APK distribution outside the Play Store violate policy.

**Action:**
- Do NOT include APK/App file category in the file browser
- Do NOT allow sharing of .apk, .xapk, .aab files
- Filter out APK files from scan results
- This is the #1 reason file sharing apps get removed from Play Store

---

## 2. Storage & Media Permissions (Scoped Storage)

**Policy:** Permissions and APIs that Access Sensitive Information + Photo and Video Permissions

### Android Version Matrix

| Android Version | API | Required Permissions |
|----------------|-----|---------------------|
| 9 and below | ≤28 | `READ_EXTERNAL_STORAGE`, `WRITE_EXTERNAL_STORAGE` |
| 10-12 | 29-32 | `READ_EXTERNAL_STORAGE` (scoped by default) |
| 13 | 33 | `READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO`, `READ_MEDIA_AUDIO` |
| 14+ | 34+ | Above + `READ_MEDIA_VISUAL_USER_SELECTED` for partial access |

### MANAGE_EXTERNAL_STORAGE (All Files Access)

Our app qualifies as a **File Manager** category since file browsing/sharing is its core purpose.

**Requirements:**
- [ ] Submit Permissions Declaration Form in Play Console
- [ ] Document core file management functionality in app description
- [ ] Use MediaStore API as the primary access method
- [ ] Only fall back to All Files Access when MediaStore is insufficient
- [ ] Display clear rationale to user before requesting

### Photo & Video Permissions Declaration

Since our app requires broad photo/video access for file sharing:
- [ ] Submit Photo & Video Permissions declaration in Play Console
- [ ] Justify: "Core feature is sharing photos/videos between devices"
- [ ] Use system photo picker for one-off selections where appropriate

---

## 3. Foreground Service Types (Android 14+ Mandatory)

**Policy:** Foreground service types are required for targetSdk 34+

Every foreground service MUST declare a type in the manifest.

### Required Types for This App

| Service Type | Use Case | Required Permission |
|-------------|----------|-------------------|
| `mediaPlayback` | Audio player background playback | `FOREGROUND_SERVICE_MEDIA_PLAYBACK` |
| `dataSync` | User-initiated file transfers (send/receive) | `FOREGROUND_SERVICE_DATA_SYNC` |
| `connectedDevice` | WiFi Direct / Nearby Connections P2P | `FOREGROUND_SERVICE_CONNECTED_DEVICE` |

### Manifest Declaration

```xml
<uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE_DATA_SYNC" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE_CONNECTED_DEVICE" />

<service
    android:name=".AudioPlaybackService"
    android:foregroundServiceType="mediaPlayback" />
<service
    android:name=".FileTransferService"
    android:foregroundServiceType="dataSync" />
<service
    android:name=".P2PConnectionService"
    android:foregroundServiceType="connectedDevice" />
```

### Play Console Declaration

- [ ] Describe user impact if media playback is interrupted
- [ ] Describe user impact if file transfer is deferred
- [ ] Describe user impact if P2P connection is dropped

---

## 4. Nearby Connections / WiFi Direct Permissions

**Policy:** Permissions and APIs that Access Sensitive Information

Nearby Connections is an official Google API and is allowed for P2P file transfer.

### Required Permissions

```xml
<!-- WiFi Direct / Nearby -->
<uses-permission android:name="android.permission.ACCESS_WIFI_STATE" />
<uses-permission android:name="android.permission.CHANGE_WIFI_STATE" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.NEARBY_WIFI_DEVICES"
    android:usesPermissionFlags="neverForLocation" />  <!-- Android 13+ -->
<uses-permission android:name="android.permission.BLUETOOTH" android:maxSdkVersion="30" />
<uses-permission android:name="android.permission.BLUETOOTH_ADMIN" android:maxSdkVersion="30" />
<uses-permission android:name="android.permission.BLUETOOTH_ADVERTISE" />
<uses-permission android:name="android.permission.BLUETOOTH_CONNECT" />
<uses-permission android:name="android.permission.BLUETOOTH_SCAN"
    android:usesPermissionFlags="neverForLocation" />
```

### User-Facing Rationale

- [ ] Explain WHY location permission is needed ("to discover nearby devices")
- [ ] Show permission rationale dialog before system prompt
- [ ] Handle denial gracefully with re-ask option

---

## 5. Notification Permission (Android 13+)

**Policy:** POST_NOTIFICATIONS required at runtime on Android 13+

```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
```

- [ ] Request at appropriate time (not on first launch)
- [ ] Explain benefit: "Get notified about transfer progress and completion"

---

## 6. Privacy Policy (REQUIRED)

**Policy:** User Data policy — mandatory for apps that collect personal data

### Must Include:
- What data is collected (email, name, usage analytics, file metadata)
- How data is used (authentication, transfer history, analytics)
- How data is stored (Firebase, local storage)
- Third-party services (Firebase, Cloudinary, Google Sign-In)
- Data retention and deletion policy
- Contact information

### Implementation:
- [ ] Host privacy policy on a public URL
- [ ] Link in Play Store listing
- [ ] Link in app Settings screen
- [ ] Link on login/register screens

---

## 7. Data Safety Section (Play Console)

**Policy:** All apps must complete Data Safety form

### Data We Collect:

| Data Type | Collected | Shared | Purpose |
|-----------|-----------|--------|---------|
| Email | Yes | No | Authentication |
| Name | Yes | No | User profile |
| Device ID | Yes | No | P2P identification |
| File metadata | Yes (local) | No | File browsing |
| Transfer history | Yes (local) | No | History feature |
| Usage data | Optional | No | Analytics |

### Declarations:
- [ ] Data is encrypted in transit (HTTPS/TLS)
- [ ] Users can request data deletion
- [ ] App follows Google Play Families policy (if targeting all ages)

---

## 8. Content Rating (IARC)

- [ ] Complete IARC questionnaire in Play Console
- [ ] Likely rating: Everyone (no user-generated content sharing publicly)
- [ ] File sharing is device-to-device only, not public

---

## 9. Copyright / Intellectual Property

**Policy:** Intellectual Property, Deception, and Spam

### Safeguards:
- [ ] Add disclaimer: "Share only files you own or have permission to share"
- [ ] Do NOT include features that specifically target copyrighted media (no torrent, no stream ripping)
- [ ] Transfer is direct device-to-device only, no public hosting
- [ ] No built-in media downloading from the internet

---

## 10. Target SDK Requirements

**Policy:** Must target Android 14 (API 34) or higher for new apps/updates in 2025+

- [ ] Set `targetSdkVersion` to 34 or 35
- [ ] Ensure all behavior changes for API 34/35 are handled
- [ ] Test on Android 14 and 15 devices

---

## 11. App Bundle Requirement

**Policy:** New apps must use Android App Bundle (.aab) format

- [ ] Build with `flutter build appbundle`
- [ ] Do NOT upload APK to Play Console

---

## 12. Ads Policy (If Applicable)

If monetizing with ads:
- [ ] Use Google AdMob or approved ad network
- [ ] No ads in notification area
- [ ] No full-screen ads that can't be closed after 15 seconds
- [ ] Clearly distinguish ads from app content
- [ ] If targeting children: comply with Families policy

---

## Current Violations to Fix

### AndroidManifest.xml
1. ❌ Missing `maxSdkVersion="32"` on `READ_EXTERNAL_STORAGE` and `WRITE_EXTERNAL_STORAGE`
2. ❌ Missing `READ_MEDIA_VIDEO` and `READ_MEDIA_AUDIO` for Android 13+
3. ❌ Missing `READ_MEDIA_VISUAL_USER_SELECTED` for Android 14+
4. ❌ Missing `FOREGROUND_SERVICE` permission
5. ❌ Missing `POST_NOTIFICATIONS` permission
6. ❌ Missing `INTERNET` permission (implicit but best to declare)
7. ❌ No foreground service declarations

### iOS Info.plist
1. ❌ Missing `NSPhotoLibraryUsageDescription`
2. ❌ Missing `NSMicrophoneUsageDescription` (for video recording if needed)
3. ❌ Missing `NSLocalNetworkUsageDescription` (for P2P)
4. ❌ Missing `NSBluetoothAlwaysUsageDescription` (for Nearby)

### PermissionService
1. ❌ Using legacy `Permission.storage` instead of granular media permissions
2. ❌ No platform version checking for permission strategy
3. ❌ Missing Bluetooth/Location/Nearby permissions for P2P

---

## Play Console Checklist Before Submission

- [ ] Privacy policy URL set
- [ ] Data safety form completed
- [ ] Content rating questionnaire completed
- [ ] Target audience and content set
- [ ] Permissions Declaration Form submitted (All Files Access)
- [ ] Photo & Video Permissions declaration submitted
- [ ] App bundle (.aab) uploaded
- [ ] Store listing: screenshots, description, feature graphic
- [ ] Testing: internal/closed/open track before production
