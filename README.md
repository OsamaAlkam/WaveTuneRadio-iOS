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
