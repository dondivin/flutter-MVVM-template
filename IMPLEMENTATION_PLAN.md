# File Share App — Full Implementation Plan (Google Play Compliant)

> All features in this plan have been audited against Google Play policies as of March 2026.
> See `GOOGLE_PLAY_COMPLIANCE.md` for the detailed policy reference.

---

## Existing Foundation (Reusable As-Is)

| Layer | What Exists | Reused By |
|-------|-------------|-----------|
| Architecture | Stacked MVVM, DI (locator), generated routing | Every new feature |
| Auth | Firebase Auth (email + Google), session management | User identity, cloud sync |
| UI System | Neumorphic components, skeletons, animations, tabs | All new screens |
| Services | Connectivity, Permissions, Notifications, HTTP, Firestore | Transfer alerts, cloud backup |
| File Infrastructure | FilePicker, mime, path, MediaUploadService (Cloudinary) | File selection, cloud sharing |
| Components | Buttons, inputs, chips, cards, tabs, nav bar, select, loaders | Every new screen |
| Models | AppUser, BaseViewModel with runSafe/runOnline | Transfer peers, safe operations |

---

## Phase 1: File System Browser (Week 1–2)

### New Packages
```yaml
path_provider: ^2.1.0        # App directories
open_file: ^3.5.0             # Open files with system apps
video_thumbnail: ^0.5.0       # Video file thumbnails
flutter_media_metadata: ^1.0.0 # Audio/video metadata extraction
```

### 1.1 — File Scanner Service (`lib/ui/services/file_scanner_service.dart`)
- Scan device via MediaStore API (Android) / Photos framework (iOS)
- Group files into categories: **Images, Videos, Audio, Documents, Archives**
- ⛔ **NO APK CATEGORY** — filtering out .apk/.xapk/.aab files is required by policy
- Return `FileItem` model with metadata
- Run scanning in a background isolate for performance
- Cache results with TTL, rescan on demand

### 1.2 — Models (`lib/ui/common/model/`)

**`file_item_model.dart`**
```dart
enum FileCategory { image, video, audio, document, archive, other }

class FileItem extends Equatable {
  final String path;
  final String name;
  final String extension;
  final int sizeBytes;
  final DateTime modified;
  final FileCategory category;
  final String? thumbnailPath;
  final Map<String, dynamic>? metadata; // artist, album, duration, etc.
  final bool isSelected;
}
```

**`file_group_model.dart`**
```dart
class FileGroup {
  final FileCategory category;
  final int fileCount;
  final int totalSizeBytes;
  final List<FileItem> files;
}
```

### 1.3 — Blocked File Types (Policy Compliance)
```dart
/// Files that MUST be filtered from scanning and sharing.
/// APK distribution violates Google Play Device and Network Abuse policy
/// and the Android Developer Verification requirement (Sept 2026).
static const blockedExtensions = {
  'apk', 'xapk', 'aab',  // Android packages
  'ipa',                    // iOS packages
};
```

### 1.4 — Views

**`FileBrowserView`** — Main file hub
- Storage usage bar (total/used/free) at top
- Category grid: Images, Videos, Music, Documents, Archives — each with icon, count, total size
- Recent files section (last 20 modified files)
- Search bar for filename search

**`FileCategoryView`** — Files within a category
- Grid (images/videos) or list (audio/docs) layout toggle
- Sort: name, date, size (ascending/descending)
- Multi-select mode with selection count bar
- Thumbnail previews for images/videos
- File size + date metadata per item
- "Share" FAB appears when files are selected

**`FileDetailView`** — Single file info
- Preview (image thumbnail / video frame / audio waveform / document icon)
- File name, path, size, type, modified date, permissions
- Actions: Open, Share, Delete, Info

### 1.5 — Permission Flow (Policy-Compliant)
1. Show a pre-permission rationale screen explaining WHY the app needs file access
2. On Android 13+: Request `READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO`, `READ_MEDIA_AUDIO`
3. For document/archive browsing: Request `MANAGE_EXTERNAL_STORAGE` with explanation
4. Handle partial grants gracefully (show only permitted categories)
5. On denial: Show disabled state with "Grant Permission" button, never force-close

---

## Phase 2: P2P File Transfer — WiFi Direct (Week 3–6)

### New Packages
```yaml
nearby_connections: ^4.0.0     # Google's official P2P API
network_info_plus: ^5.0.0      # Local IP address
qr_flutter: ^4.1.0             # QR code generation
mobile_scanner: ^5.0.0         # QR code scanning
```

### 2.1 — P2P Connection Service (`lib/ui/services/p2p_connection_service.dart`)

**Uses Google Nearby Connections API** (officially supported, policy-safe)

- **Strategies:** P2P_STAR (one-to-many) for group sharing
- **Discovery:** Advertise device name + type → discover peers
- **Connection:** Request → user accepts on both sides → encrypted channel
- **Payload types:** BYTES (small data), FILE (large files), STREAM (real-time)
- **State machine:** `idle → advertising/discovering → connecting → connected → transferring → idle`

**Device Model (`lib/ui/common/model/peer_device_model.dart`)**
```dart
class PeerDevice extends Equatable {
  final String endpointId;
  final String name;
  final String? deviceModel;
  final ConnectionState state;
}

enum ConnectionState { discovered, connecting, connected, transferring, disconnected }
```

### 2.2 — Transfer Service (`lib/ui/services/transfer_service.dart`)

- **Send:** Select files → chunk into Nearby payloads → stream → track progress
- **Receive:** Accept payload → write to temp dir → verify → move to Downloads
- **Progress:** Per-file bytes transferred/total, speed (MB/s), ETA
- ⛔ **APK filter:** Reject any .apk/.xapk/.aab files before sending with user-facing message
- **Foreground service:** Uses `dataSync` type for active transfers (Android 14+ compliant)
- **Notification:** Progress notification during transfer, completion notification when done
- **History:** Store all transfers locally (Hive/SQLite)

**Transfer Model (`lib/ui/common/model/transfer_task_model.dart`)**
```dart
enum TransferDirection { send, receive }
enum TransferStatus { queued, inProgress, completed, failed, cancelled }

class TransferTask extends Equatable {
  final String id;
  final List<FileItem> files;
  final PeerDevice peer;
  final TransferDirection direction;
  final TransferStatus status;
  final int bytesTransferred;
  final int totalBytes;
  final double speedBytesPerSec;
  final DateTime startedAt;
  final DateTime? completedAt;
}
```

### 2.3 — Views

**`DeviceDiscoveryView`** — Find nearby devices
- Animated radar/pulse animation (center = this device)
- Discovered devices appear as cards around the radar
- Each card: device name, model, tap to connect
- QR code button in corner for quick pairing
- Permission rationale shown before starting discovery

**`QRConnectView`** — Quick pairing
- Tab 1: "My QR Code" — generated with device endpoint info
- Tab 2: "Scan QR" — camera scanner using `mobile_scanner`
- Auto-connect on successful scan

**`FileSelectView`** — Pick files to send
- Tabs: Recent, Images, Videos, Music, Documents
- Multi-select with running total (count + size)
- Bottom bar: "X files selected (XX MB)" + "Send" button
- ⛔ APK files hidden/disabled with tooltip "App files cannot be shared"

**`TransferProgressView`** — Active transfer
- Overall progress bar with speed + ETA
- Per-file list: icon, name, size, individual progress
- Pause/Cancel buttons
- Auto-navigate to completion summary

**`TransferHistoryView`** — Past transfers
- Sent / Received tabs
- Grouped by date
- Each entry: peer name, file count, total size, timestamp
- Tap to see file list, long-press to re-send

### 2.4 — Permission Flow (Policy-Compliant)
1. Pre-permission screen: "To share files, we need to discover nearby devices"
2. Explain location permission: "Required by Android to find nearby WiFi devices. Your location is never stored."
3. Request: Location + Nearby WiFi Devices + Bluetooth permissions
4. If denied: graceful fallback with "Enable in Settings" option
5. Never auto-request on app launch — only when user taps "Send" or "Receive"

---

## Phase 3: Video Player (Week 7–9)

### New Packages
```yaml
media_kit: ^1.1.0              # Hardware-accelerated player
media_kit_video: ^1.1.0        # Video rendering widget
media_kit_libs_video: ^1.0.0   # Native video libraries
wakelock_plus: ^1.2.0          # Prevent screen sleep
screen_brightness: ^1.0.0      # Brightness gesture control
volume_controller: ^2.0.0      # Volume gesture control
```

### 3.1 — Video Player Service (`lib/ui/services/video_player_service.dart`)
- Initialize/dispose `media_kit` Player instances
- Playback: play, pause, stop, seek, skip 10s forward/back
- Speed: 0.25x, 0.5x, 0.75x, 1x, 1.25x, 1.5x, 2x
- Audio track selection (multi-audio files)
- Subtitle track: embedded + external SRT/VTT file loading
- Resume positions: persist last position per file path (local DB)
- Auto-play next video in same folder
- Aspect ratio: fit, fill, 16:9, 4:3, original

### 3.2 — Views

**`VideoListView`** — Video library
- Grid layout with thumbnails + duration badge overlay
- File name, size, date below each thumbnail
- Sort: name, date, size, duration
- Folder grouping mode
- Resume indicator (blue dot for partially watched)
- Search bar
- Long-press for quick actions (play, share, delete, info)

**`VideoPlayerView`** — Full-screen player
- **Top overlay (auto-hide):** Back arrow, video title, settings gear (speed, subtitle, audio track, aspect ratio)
- **Center gestures:**
  - Double-tap left half = rewind 10s (with ripple animation + "−10s" text)
  - Double-tap right half = forward 10s (with ripple animation + "+10s" text)
  - Long-press anywhere = 2x speed (release to resume normal)
- **Side gestures:**
  - Vertical drag left side = brightness (with brightness icon + level indicator)
  - Vertical drag right side = volume (with volume icon + level indicator)
- **Horizontal gesture:** Seek with position preview
- **Bottom overlay (auto-hide):**
  - Play/pause button
  - Seek bar with current time / total time
  - Buffering indicator on seek bar
  - Previous / Next buttons (folder context)
  - Fullscreen / rotation lock toggle
  - Subtitle toggle
- **Subtitle rendering:** Positioned text at bottom, customizable font size + background opacity

### 3.3 — Supported Formats
MP4, MKV, AVI, MOV, FLV, WebM, 3GP, WMV, M4V, TS, MPEG
(All decoded by `media_kit` via libmpv/FFmpeg — no policy issues with local file playback)

### 3.4 — Policy Notes
- ✅ Playing local files on device = no copyright concern
- ✅ No DRM circumvention features
- ✅ No streaming from unauthorized sources
- ✅ `WAKE_LOCK` permission declared for screen-on during playback
- ✅ `mediaPlayback` foreground service type for background audio-from-video

---

## Phase 4: Audio / Music Player (Week 10–13)

### New Packages
```yaml
just_audio: ^0.9.0             # Audio playback engine
audio_service: ^0.18.0         # Background playback + media session
on_audio_query: ^3.0.0         # Scan device music with metadata
```

### 4.1 — Music Library Service (`lib/ui/services/music_library_service.dart`)
- Scan all audio files via `on_audio_query` (uses MediaStore — policy-compliant)
- Organize by: Songs, Albums, Artists, Genres, Folders
- Album art extraction + thumbnail caching
- Search across title, artist, album
- Track stats: recently played, most played, favorites (stored in local DB)
- Playlist CRUD (local DB)

**Audio Track Model (`lib/ui/common/model/audio_track_model.dart`)**
```dart
class AudioTrack extends Equatable {
  final int id;
  final String title;
  final String artist;
  final String album;
  final String genre;
  final int durationMs;
  final String filePath;
  final int sizeBytes;
  final String? albumArtPath;
  final DateTime? dateAdded;
}
```

**Playlist Model (`lib/ui/common/model/playlist_model.dart`)**
```dart
class Playlist extends Equatable {
  final String id;
  final String name;
  final List<AudioTrack> tracks;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? coverArtPath;
}
```

### 4.2 — Audio Player Service (`lib/ui/services/audio_player_service.dart`)
- **Playback:** play, pause, stop, seek, skip next/previous
- **Queue:** Current queue, add/remove/reorder, shuffle queue, clear
- **Modes:** Repeat off / repeat one / repeat all; Shuffle on/off
- **Background playback:** `audio_service` provides lock screen controls + notification
  - Foreground service type: `mediaPlayback` (declared in manifest)
  - Media session: artwork + metadata on lock screen + notification
- **Audio focus:** Pause on phone call, duck for notification sounds
- **Sleep timer:** 15/30/45/60 min, end of current track, custom duration
- **Playback speed:** 0.5x–2.0x (useful for podcasts/audiobooks)
- **Crossfade:** Optional 1–5 second crossfade between tracks
- **Gapless playback:** Pre-buffer next track for seamless transitions

### 4.3 — Views

**`MusicHomeView`** — Music library hub
- Tab bar: Songs | Albums | Artists | Genres | Folders | Playlists
- **Songs tab:** Alpha-scroll list, each row = album art + title + artist + duration + 3-dot menu
- **Albums tab:** Grid of album covers with title + artist count
- **Artists tab:** List with artist art/initial, name, song/album count
- **Genres tab:** Chip cloud or colored card grid
- **Folders tab:** Directory tree, tap folder to see its audio files
- **Playlists tab:** User playlists + auto-generated (Recently Played, Most Played, Favorites)
- Search bar at top (searches across all tabs)
- Shuffle All FAB

**`AlbumDetailView`** — Album page
- Hero album art at top (parallax scroll)
- Album name, artist, year, track count, total duration
- Play All / Shuffle buttons
- Numbered track list

**`ArtistDetailView`** — Artist page
- Artist art/initial hero
- Albums by this artist (horizontal scroll)
- All songs by artist

**`PlaylistDetailView`** — Playlist page
- Cover art (collage of first 4 album arts)
- Playlist name (editable), track count, total duration
- Reorderable track list (drag handles)
- Add tracks button

**`NowPlayingView`** — Full-screen player
- **Background:** Blurred album art gradient
- **Album art:** Large, centered, swipeable (swipe left/right = next/prev in queue)
- **Song info:** Title (marquee if long) + Artist
- **Seek bar:** Elapsed time — slider — remaining time
- **Controls row:** Shuffle | Previous | Play/Pause (large) | Next | Repeat
- **Actions row:** Favorite ♥ | Add to Playlist | Equalizer | Sleep Timer | Speed | Queue
- Swipe down to minimize to mini player

**`MiniPlayerWidget`** — Persistent bottom bar (above nav bar, on all screens)
- Small album art | Title + Artist (scrolling) | Play/Pause | Next
- Tap to expand to NowPlayingView
- Swipe up gesture to expand
- Only visible when a track is loaded/playing

**`QueueView`** — Current playback queue
- Reorderable list with drag handles
- Currently playing track highlighted
- Swipe to remove
- Clear All button
- Add more tracks button

**`EqualizerView`** — Audio equalizer
- 5–10 band frequency sliders (60Hz–16kHz)
- Preset dropdown: Flat, Bass Boost, Rock, Pop, Jazz, Classical, Electronic, Custom
- Bass Boost slider
- Virtualizer slider
- On/Off toggle
- Save custom preset

### 4.4 — Supported Formats
MP3, AAC, FLAC, WAV, OGG, WMA, M4A, OPUS, AIFF, APE
(All handled by `just_audio` — local file playback is policy-compliant)

### 4.5 — Policy Notes
- ✅ `mediaPlayback` foreground service for background audio
- ✅ Media notification with controls = required for background audio policy
- ✅ Audio focus handling = required (pause on calls)
- ✅ No streaming from piracy sources
- ✅ `WAKE_LOCK` for preventing sleep during playback
- ✅ `FOREGROUND_SERVICE_MEDIA_PLAYBACK` declared in manifest

---

## Phase 5: Redesigned Navigation & Home (Week 2, alongside Phase 1)

### 5.1 — New Bottom Navigation

```
┌──────────────────────────────────────┐
│          [App Content Area]          │
│                                      │
├──────────────────────────────────────┤
│  🏠 Home  📁 Files  📹 Video  🎵 Music  👤 Me │
└──────────────────────────────────────┘
```

Five tabs:
1. **Home** — Transfer hub (send/receive + recent transfers + nearby devices)
2. **Files** — File browser (Phase 1)
3. **Video** — Video library + player (Phase 3)
4. **Music** — Music library + player (Phase 4)
5. **Me** — Profile + Settings (existing, merged)

### 5.2 — New Home Screen

- **Header:** Device name + avatar + storage usage mini-bar
- **Transfer buttons:** Two large animated buttons — "Send" and "Receive"
- **Active transfers:** Live cards showing in-progress transfers with mini progress bars
- **Recent transfers:** Last 5 transfers with quick re-send option
- **Quick Connect:** Previously paired devices for one-tap reconnect
- Mini player anchored above bottom nav when music is playing

### 5.3 — Settings Updates

Add new sections to existing Settings:
- **Transfer Settings:** Default save location, auto-accept from known devices, file size limit warning
- **Video Settings:** Default subtitle language, resume playback on/off, default aspect ratio
- **Audio Settings:** Equalizer preset, crossfade, gapless playback, sleep timer default
- **Privacy:** Link to privacy policy, manage paired devices, clear transfer history
- **Storage:** Storage breakdown by category, clear cache, manage downloads

---

## Phase 6: Local Database (Week 2, foundation for all features)

### New Package
```yaml
hive: ^4.0.0
hive_flutter: ^2.0.0
```

### 6.1 — Local DB Service (`lib/ui/services/local_db_service.dart`)

Hive boxes:

| Box Name | Stores | Used By |
|----------|--------|---------|
| `transfer_history` | All sent/received transfer records | Phase 2 |
| `playlists` | User-created music playlists | Phase 4 |
| `video_positions` | Last playback position per video path | Phase 3 |
| `audio_stats` | Play count, last played, favorites | Phase 4 |
| `paired_devices` | Known peer devices for quick reconnect | Phase 2 |
| `file_scan_cache` | Cached file scan results with timestamps | Phase 1 |
| `app_preferences` | Player settings, transfer settings | Phase 5 |

---

## Phase 7: Cloud Features (Week 14–15, Optional)

Uses existing Firebase + Cloudinary infrastructure.

### 7.1 — Cloud Share (Link-Based Sharing)
- Upload file to Cloudinary via existing `MediaUploadService`
- Generate shareable link with configurable expiry (1hr, 24hr, 7 days)
- Store link metadata in Firestore
- Recipient opens link → downloads file
- Dashboard to manage active share links

### 7.2 — Cross-Device Sync
- Sync playlists and favorites via Firestore (using existing `FirestoreService`)
- Sync transfer history across user's devices
- Device registry per user account

### 7.3 — Policy Notes
- ✅ Cloud uploads use Cloudinary with authenticated API (existing)
- ✅ Share links are private (not publicly indexed)
- ✅ File expiry prevents indefinite hosting
- ⛔ APK files blocked from cloud upload too

---

## Phase 8: Polish & Platform Integration (Week 16–17)

### 8.1 — Receive Intent (Share Target)
Already declared in AndroidManifest.xml (SEND + SEND_MULTIPLE intent filters).

**Package:** `receive_sharing_intent: ^1.8.0`

When user shares files TO our app from another app:
- Detect incoming shared files
- Navigate to DeviceDiscoveryView with files pre-selected
- Or offer to add audio/video to library

### 8.2 — Animations
- Radar pulse for device discovery (build on existing `TweenAnimationWrapper`)
- File transfer progress particles
- Hero transitions: mini player ↔ now playing view
- Skeleton loading (existing `SkeletonLoader`) for all lists
- Pull-to-refresh for file lists

### 8.3 — Performance
- Isolate-based file scanning (Dart `compute()`)
- Thumbnail caching (local disk cache)
- Lazy loading with pagination for large file lists
- Debounced search

### 8.4 — Security & Privacy
- All P2P connections encrypted (Nearby Connections handles this)
- No file content sent to any server without explicit user action
- Transfer history stored locally only (unless cloud sync enabled)
- Clear data option in settings (existing `clearAppData`)

---

## Updated Dependency List

### Production Dependencies (New)

```yaml
# File System (Phase 1)
path_provider: ^2.1.0
open_file: ^3.5.0
video_thumbnail: ^0.5.0
flutter_media_metadata: ^1.0.0

# P2P Transfer (Phase 2)
nearby_connections: ^4.0.0
network_info_plus: ^5.0.0
qr_flutter: ^4.1.0
mobile_scanner: ^5.0.0

# Video Player (Phase 3)
media_kit: ^1.1.0
media_kit_video: ^1.1.0
media_kit_libs_video: ^1.0.0
wakelock_plus: ^1.2.0
screen_brightness: ^1.0.0
volume_controller: ^2.0.0

# Audio Player (Phase 4)
just_audio: ^0.9.0
audio_service: ^0.18.0
on_audio_query: ^3.0.0

# Local Database (Phase 6)
hive: ^4.0.0
hive_flutter: ^2.0.0

# Polish (Phase 8)
receive_sharing_intent: ^1.8.0

# Charts (Phase 1, storage visualization)
fl_chart: ^0.68.0
```

### Removed / Not Used
- ❌ `archive` — Not needed, Nearby Connections handles chunking
- ❌ `flutter_p2p_connection` — Using official `nearby_connections` instead (better policy standing)
- ❌ `flutter_equalizer` — System equalizer access varies; build custom UI with `just_audio` effects
- ❌ Any APK extraction/sharing library

---

## New File Structure

```
lib/
├── app/
│   ├── app.dart              (add new routes)
│   ├── app.router.dart       (regenerated)
│   ├── app.locator.dart      (regenerated)
│   ├── app.dialogs.dart
│   └── app.bottomsheets.dart
├── ui/
│   ├── common/
│   │   ├── components/
│   │   │   ├── (existing 15 components)
│   │   │   ├── mini_player.dart              ← persistent audio mini player
│   │   │   ├── transfer_progress_card.dart   ← inline transfer progress
│   │   │   ├── file_tile.dart                ← reusable file list item
│   │   │   ├── storage_usage_bar.dart        ← storage visualization
│   │   │   └── peer_device_card.dart         ← nearby device card
│   │   ├── model/
│   │   │   ├── (existing: user, browser_tab, app_settings)
│   │   │   ├── file_item_model.dart
│   │   │   ├── peer_device_model.dart
│   │   │   ├── transfer_task_model.dart
│   │   │   ├── audio_track_model.dart
│   │   │   ├── playlist_model.dart
│   │   │   └── video_item_model.dart
│   │   ├── repo/
│   │   │   ├── (existing: user_repo)
│   │   │   ├── transfer_history_repo.dart
│   │   │   ├── playlist_repo.dart
│   │   │   └── favorites_repo.dart
│   │   ├── constants/
│   │   │   └── blocked_file_types.dart       ← APK filter list (policy)
│   │   └── utils/
│   │       └── (existing: validators, snackbar_helper, app_enums)
│   ├── services/
│   │   ├── (existing 18 services)
│   │   ├── file_scanner_service.dart         ← device file scanning
│   │   ├── p2p_connection_service.dart       ← Nearby Connections wrapper
│   │   ├── transfer_service.dart             ← file transfer engine
│   │   ├── video_player_service.dart         ← media_kit wrapper
│   │   ├── audio_player_service.dart         ← just_audio + audio_service
│   │   ├── music_library_service.dart        ← on_audio_query wrapper
│   │   └── local_db_service.dart             ← Hive box management
│   └── views/
│       ├── (existing: startup, login, register, browser)
│       ├── home/                             ← REDESIGNED transfer hub
│       │   ├── home_view.dart
│       │   └── home_viewmodel.dart
│       ├── files/
│       │   ├── file_browser_view.dart
│       │   ├── file_browser_viewmodel.dart
│       │   ├── file_category_view.dart
│       │   ├── file_category_viewmodel.dart
│       │   ├── file_detail_view.dart
│       │   └── file_detail_viewmodel.dart
│       ├── transfer/
│       │   ├── device_discovery_view.dart
│       │   ├── device_discovery_viewmodel.dart
│       │   ├── qr_connect_view.dart
│       │   ├── qr_connect_viewmodel.dart
│       │   ├── file_select_view.dart
│       │   ├── file_select_viewmodel.dart
│       │   ├── transfer_progress_view.dart
│       │   ├── transfer_progress_viewmodel.dart
│       │   ├── transfer_history_view.dart
│       │   └── transfer_history_viewmodel.dart
│       ├── video/
│       │   ├── video_list_view.dart
│       │   ├── video_list_viewmodel.dart
│       │   ├── video_player_view.dart
│       │   └── video_player_viewmodel.dart
│       ├── audio/
│       │   ├── music_home_view.dart
│       │   ├── music_home_viewmodel.dart
│       │   ├── album_detail_view.dart
│       │   ├── album_detail_viewmodel.dart
│       │   ├── artist_detail_view.dart
│       │   ├── artist_detail_viewmodel.dart
│       │   ├── playlist_detail_view.dart
│       │   ├── playlist_detail_viewmodel.dart
│       │   ├── now_playing_view.dart
│       │   ├── now_playing_viewmodel.dart
│       │   ├── queue_view.dart
│       │   ├── queue_viewmodel.dart
│       │   ├── equalizer_view.dart
│       │   └── equalizer_viewmodel.dart
│       ├── profile/                          ← existing (merged into "Me" tab)
│       └── settings/                         ← existing (expanded)
```

---

## Implementation Order

| # | Phase | Duration | Dependencies |
|---|-------|----------|-------------|
| 1 | Phase 6: Local Database | 3–4 days | None — foundation for everything |
| 2 | Phase 5: Navigation Redesign | 3–4 days | None — restructure shell first |
| 3 | Phase 1: File Browser | 1.5 weeks | Phase 6 (cache), Phase 5 (nav tab) |
| 4 | Phase 2: P2P Transfer | 3 weeks | Phase 1 (file selection), Phase 6 (history) |
| 5 | Phase 3: Video Player | 2 weeks | Phase 1 (video list), Phase 6 (resume positions) |
| 6 | Phase 4: Music Player | 3 weeks | Phase 6 (playlists, stats), Phase 5 (mini player) |
| 7 | Phase 7: Cloud Features | 1.5 weeks | Existing Firebase/Cloudinary |
| 8 | Phase 8: Polish | 2 weeks | All phases |

**Total: ~15 weeks** (solo developer)

---

## Google Play Policy Compliance Summary

| Concern | Status | How |
|---------|--------|-----|
| APK sharing | ✅ Blocked | Filtered from scan, transfer, and cloud upload |
| Storage permissions | ✅ Compliant | Granular Android 13+ permissions + MANAGE_EXTERNAL_STORAGE with declaration |
| Photo/Video access | ✅ Compliant | Declaration form + core functionality justification |
| Foreground services | ✅ Typed | mediaPlayback, dataSync, connectedDevice declared |
| Notification permission | ✅ Runtime | POST_NOTIFICATIONS requested contextually |
| P2P / Nearby | ✅ Official API | Google Nearby Connections (not custom hacks) |
| Location rationale | ✅ Explained | Pre-permission rationale screen |
| Privacy policy | 🔲 TODO | Must create and host before submission |
| Data safety | 🔲 TODO | Must complete in Play Console |
| Content rating | 🔲 TODO | Must complete IARC questionnaire |
| Target SDK | ✅ Compliant | API 34+ |
| App bundle | ✅ | flutter build appbundle |
| Copyright | ✅ Safe | Local file playback only, no piracy features |
