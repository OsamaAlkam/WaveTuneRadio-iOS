# WaveTune Radio Osa — Standalone iPhone App (SwiftUI)

A standalone native iOS (SwiftUI) internet radio app inspired by TuneIn Radio, featuring Exclusive lists for **Jordan 🇯🇴**, **United States 🇺🇸**, and **Turkey 🇹🇷**, browsing by **Country** and **Language**, background audio with iPhone Lock Screen controls, Sleep Timer, Favorites, and bilingual **Arabic & English** UI, Help, and Credits (**Osama Alkam / أسامة علقم**).

## Build & Install on iPhone (macOS + Xcode)

> Note: Compiling a standalone `.ipa` for iPhone requires macOS with Xcode.

### Option A: One-command with XcodeGen
```bash
brew install xcodegen
cd WaveTuneRadio-iOS
xcodegen generate
open WaveTuneRadio.xcodeproj
```

### Option B: Manual in Xcode
1. Open **Xcode** → **File → New → Project → iOS App (SwiftUI)** named `WaveTuneRadio`.
2. Drag all `.swift` files, `Info.plist`, and `Assets.xcassets` into the project.
3. Under **Signing & Capabilities**, select your Apple Developer Team and add **Background Modes → Audio, AirPlay, and Picture in Picture**.
4. Connect your iPhone and press **Run (`⌘R`)**.

## Apple CarPlay

WaveTune Radio Osa includes full native **CarPlay** support via [`CarPlaySceneDelegate.swift`](CarPlaySceneDelegate.swift):

- **4 CarPlay Tabs:** Exclusive (**Jordan 🇯🇴, US 🇺🇸, Turkey 🇹🇷** with **All Stations** drill-down), **Countries**, **Languages**, and **Favorites** (plus **My Custom Stations**)
- **Now Playing Screen:** Live radio artwork, **Up Next / Station Queue** list, **Favorite (Heart)** toggle, steering-wheel **Previous / Next / Play / Pause / Stop** controls, and clean non-seekable live-stream controls
- **Synced State:** Playing, favoriting, adding custom URLs, or importing Google Drive backups on iPhone updates all 4 CarPlay tabs live

### Testing in the CarPlay Simulator
1. Open the project in Xcode and run on an **iPhone Simulator** (`⌘R`).
2. In the Simulator menu bar, choose **I/O → External Displays → CarPlay**.
3. Open **WaveTune Radio Osa** on the CarPlay display.

### Running in a Real Car
Apple requires approving the `com.apple.developer.carplay-audio` entitlement on your Apple Developer account before installing onto a physical iPhone/car:
1. Request the **CarPlay Audio** entitlement at [developer.apple.com/contact/carplay](https://developer.apple.com/contact/carplay/).
2. Once approved, regenerate your provisioning profile in Xcode and run on your iPhone.
3. *(If building to a physical iPhone without Apple CarPlay approval yet, temporarily remove the `entitlements` section and `CODE_SIGN_ENTITLEMENTS` line in `project.yml`.)*

## Online Station Search

WaveTune Radio Osa includes live internet radio search powered by the public [Radio Browser API](https://www.radio-browser.info/):

- **Search Tab:** Find thousands of live stations worldwide by **Name**, **Country**, **Language**, or **Genre** (`All`, `Name`, `Country`, `Language` filters).
- **Quick Searches:** One-tap suggestions (`Quran`, `Arabic`, `Jordan`, `Turkish`, `Jazz`, `News`, `BBC`, `Rock`).
- **One-Tap Escalation:** Filtering locally in Exclusive/Countries/Languages shows a shortcut to search online for the same keyword.
- **Persistent Online Favorites:** Hearting any online station saves it to `UserDefaults` so it appears in **Favorites**, **Car Mode**, and **Apple CarPlay**.

## Live Radio Web Camera

Stations with a live video/broadcast feed or studio live page display a **camera icon (`video.fill` / `video`)** in station rows, search results, and the mini-player bar:

- **Native HLS Live Video (`StudioCamView.swift`):** Plays verified live broadcast video streams (`CBS News Live`, `TRT World Live`, `TRT Türkü`, `Power FM`, `Al Arabiya FM`, `Sky News Live`) in `AVKit.VideoPlayer` with automatic radio audio pause/resume handoff.
- **In-App Studio Web Pages:** Opens official studio live pages (e.g., `Hayat FM`, `Radio Hala`, and webcam/YouTube Live links found via Online Search) inside `SFSafariViewController`.
- **Driver Safety:** Cameras are intentionally disabled in **Car Mode** and **Apple CarPlay**.

## Add Custom Station by URL

Tap the **`+`** button in the top navigation bar (or inside the **Favorites** tab) to add any custom live radio stream (`MP3`, `AAC`, `HLS .m3u8`, Icecast, or Shoutcast HTTP/HTTPS URL):

- Includes a one-tap **Paste** button, optional station name, country presets, language, genre, and optional **Live Camera / Studio URL**.
- Persisted locally in `UserDefaults`, automatically available across **Favorites**, **Countries**, **Languages**, **Car Mode**, and **Apple CarPlay**, and removable anytime via the trash icon in **My Custom Stations**.

## Google Drive Export & Import (Favorites Backup)

In the **Favorites** tab, use **Export** and **Import** to back up or restore your favorites and custom stations as `WaveTuneRadioOsa_Favorites.json` via the native iOS Files picker — **no extra SDK or Google OAuth setup required**:

1. Install the **Google Drive** app on your iPhone.
2. In the **Files** picker, tap **Browse → ••• → Edit** and enable **Google Drive** (one-time step).
3. Tap **Export** to save your list into Google Drive, or **Import** to merge a saved backup onto any iPhone.

## Permanent iPhone Web App (PWA) — No 7-Day Expiry

The `docs/` folder contains a 100% feature-parity installable web copy of **WaveTune Radio Osa** (all 65 curated stations, Exclusive/Countries/Languages/Favorites/Online Search tabs, Car Mode with Wake Lock, Add Station by URL, Studio Webcams, Sleep Timer, Lock Screen/CarPlay Now Playing controls, and cross-compatible Google Drive JSON backup/restore):

- **Live URL (GitHub Pages):** `https://osamaalkam.github.io/WaveTuneRadio-iOS/`
- **Install Permanently on iPhone:** Open the link in **Safari** → tap **Share** → **Add to Home Screen → Add**. It never expires and needs no Xcode or paid Apple Developer account.
