import Foundation
import AVFoundation
import MediaPlayer
import Combine
import UIKit

final class RadioPlayerManager: ObservableObject {
    static let shared = RadioPlayerManager()

    @Published var currentStation: RadioStation?
    @Published var isPlaying: Bool = false
    @Published var isBuffering: Bool = false
    @Published var statusMessage: String = ""
    @Published var favoriteIDs: Set<String> = []
    @Published var savedStations: [RadioStation] = []
    @Published var customStations: [RadioStation] = []
    @Published var sleepTimerMinutes: Int = 0
    @Published var audioDiagnosticMessage: String?

    var allAvailableStations: [RadioStation] {
        customStations + StationCatalog.all
    }

    var backgroundAudioModeEnabled: Bool {
        let modes = Bundle.main.object(forInfoDictionaryKey: "UIBackgroundModes") as? [String] ?? []
        return modes.contains("audio")
    }

    var currentAudioCategory: String {
        AVAudioSession.sharedInstance().category.rawValue
    }

    var backgroundAudioWarning: String? {
        if !backgroundAudioModeEnabled {
            return "Background Mode 'audio' missing in Info.plist — enable in Xcode → Signing & Capabilities → Background Modes."
        }
        if AVAudioSession.sharedInstance().category != .playback {
            return "Audio category is \(currentAudioCategory) instead of playback."
        }
        return audioDiagnosticMessage
    }

    var favoriteStations: [RadioStation] {
        var result: [RadioStation] = []
        var seen = Set<String>()
        for station in customStations + StationCatalog.all + savedStations where favoriteIDs.contains(station.id) {
            if seen.insert(station.id).inserted {
                result.append(station)
            }
        }
        return result
    }

    var activeQueue: [RadioStation] {
        currentQueue.isEmpty ? allAvailableStations : currentQueue
    }

    private lazy var defaultArtwork: MPMediaItemArtwork = {
        let iconImage: UIImage
        if let icons = Bundle.main.infoDictionary?["CFBundleIcons"] as? [String: Any],
           let primary = icons["CFBundlePrimaryIcon"] as? [String: Any],
           let iconFiles = primary["CFBundleIconFiles"] as? [String],
           let lastIcon = iconFiles.last,
           let loaded = UIImage(named: lastIcon) {
            iconImage = loaded
        } else {
            let size = CGSize(width: 512, height: 512)
            let renderer = UIGraphicsImageRenderer(size: size)
            iconImage = renderer.image { ctx in
                let colors = [
                    UIColor(red: 0.24, green: 0.14, blue: 0.08, alpha: 1.0).cgColor,
                    UIColor(red: 0.10, green: 0.06, blue: 0.04, alpha: 1.0).cgColor
                ]
                if let gradient = CGGradient(
                    colorsSpace: CGColorSpaceCreateDeviceRGB(),
                    colors: colors as CFArray,
                    locations: [0.0, 1.0]
                ) {
                    ctx.cgContext.drawLinearGradient(
                        gradient,
                        start: .zero,
                        end: CGPoint(x: size.width, y: size.height),
                        options: []
                    )
                }
                let config = UIImage.SymbolConfiguration(pointSize: 220, weight: .semibold)
                if let symbol = UIImage(systemName: "radio.fill", withConfiguration: config)?
                    .withTintColor(UIColor(red: 0.96, green: 0.78, blue: 0.42, alpha: 1.0), renderingMode: .alwaysOriginal) {
                    let symSize = symbol.size
                    let origin = CGPoint(
                        x: (size.width - symSize.width) / 2,
                        y: (size.height - symSize.height) / 2
                    )
                    symbol.draw(at: origin)
                }
            }
        }
        return MPMediaItemArtwork(boundsSize: iconImage.size) { _ in iconImage }
    }()

    private var player: AVPlayer?
    private var playerCancellables = Set<AnyCancellable>()
    private var sessionCancellables = Set<AnyCancellable>()
    private var sleepWorkItem: DispatchWorkItem?
    private var currentQueue: [RadioStation] = StationCatalog.all
    private var shouldBePlaying = false
    private var wasPlayingBeforeInterruption = false
    private var wasPlayingBeforeVideo = false
    private let favoritesKey = "wavetune_ios_favorites"
    private let savedStationsKey = "wavetune_ios_saved_stations"
    private let customStationsKey = "wavetune_ios_custom_stations"

    init() {
        loadFavorites()
        configureAudioCategory()
        setupRemoteCommandCenter()
        setupSessionObservers()
        DispatchQueue.main.async {
            UIApplication.shared.beginReceivingRemoteControlEvents()
        }
        print("[WaveTune Audio] init — UIBackgroundModes contains audio: \(backgroundAudioModeEnabled), category: \(currentAudioCategory)")
    }

    func play(_ station: RadioStation, in queue: [RadioStation]? = nil) {
        if let queue = queue, !queue.isEmpty {
            currentQueue = queue
        }

        if currentStation == station {
            togglePlayPause()
            return
        }

        guard let url = URL(string: station.streamURL) else {
            statusMessage = "Invalid stream URL"
            return
        }

        shouldBePlaying = true
        activateAudioSession()

        playerCancellables.removeAll()
        player?.pause()

        currentStation = station
        isBuffering = true
        isPlaying = false
        statusMessage = "Connecting..."

        let asset = AVURLAsset(url: url, options: [
            "AVURLAssetHTTPHeaderFieldsKey": ["User-Agent": "WaveTuneRadioOsa/1.0"]
        ])
        let item = AVPlayerItem(asset: asset)
        item.canUseNetworkResourcesForLiveStreamingWhilePaused = true

        let newPlayer = AVPlayer(playerItem: item)
        newPlayer.automaticallyWaitsToMinimizeStalling = true
        newPlayer.audiovisualBackgroundPlaybackPolicy = .continuesIfPossible
        newPlayer.preventsDisplaySleepDuringVideoPlayback = false
        self.player = newPlayer

        item.publisher(for: \.status)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] status in
                guard let self = self else { return }
                switch status {
                case .readyToPlay:
                    self.isBuffering = false
                    if self.shouldBePlaying {
                        self.statusMessage = "LIVE"
                        if newPlayer.timeControlStatus == .paused {
                            self.activateAudioSession()
                            newPlayer.play()
                        }
                    }
                case .failed:
                    self.shouldBePlaying = false
                    self.isBuffering = false
                    self.isPlaying = false
                    self.statusMessage = item.error?.localizedDescription ?? "Stream unavailable"
                    print("[WaveTune Audio] item failed: \(self.statusMessage)")
                    if let st = self.currentStation {
                        self.updateNowPlayingInfo(for: st)
                    }
                default:
                    break
                }
            }
            .store(in: &playerCancellables)

        newPlayer.publisher(for: \.timeControlStatus)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] controlStatus in
                guard let self = self else { return }
                switch controlStatus {
                case .playing:
                    self.isPlaying = true
                    self.isBuffering = false
                    self.statusMessage = "LIVE"
                case .waitingToPlayAtSpecifiedRate:
                    self.isBuffering = true
                    self.statusMessage = "Connecting..."
                case .paused:
                    self.isPlaying = false
                    self.isBuffering = false
                    if self.statusMessage == "LIVE" || self.statusMessage == "Connecting..." {
                        self.statusMessage = "Paused"
                    }
                    print("[WaveTune Audio] timeControlStatus -> paused (appState=\(UIApplication.shared.applicationState.rawValue), shouldBePlaying=\(self.shouldBePlaying))")
                @unknown default:
                    break
                }
                if let st = self.currentStation {
                    self.updateNowPlayingInfo(for: st)
                }
            }
            .store(in: &playerCancellables)

        NotificationCenter.default.publisher(for: .AVPlayerItemPlaybackStalled, object: item)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self = self, self.shouldBePlaying else { return }
                print("[WaveTune Audio] playback stalled, attempting reconnect")
                self.statusMessage = "Reconnecting..."
                self.isBuffering = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
                    guard let self = self, self.shouldBePlaying else { return }
                    self.activateAudioSession()
                    self.player?.play()
                }
            }
            .store(in: &playerCancellables)

        newPlayer.play()
        updateNowPlayingInfo(for: station)
    }

    func togglePlayPause() {
        guard let player = player else { return }
        if isPlaying || isBuffering {
            shouldBePlaying = false
            player.pause()
            isPlaying = false
            isBuffering = false
            statusMessage = "Paused"
        } else {
            shouldBePlaying = true
            activateAudioSession()
            isBuffering = true
            statusMessage = "Connecting..."
            player.play()
        }
        if let station = currentStation {
            updateNowPlayingInfo(for: station)
        }
    }

    func toggleFavorite(_ station: RadioStation) {
        if favoriteIDs.contains(station.id) {
            favoriteIDs.remove(station.id)
            savedStations.removeAll { $0.id == station.id }
        } else {
            favoriteIDs.insert(station.id)
            let isInBuiltInOrCustom = StationCatalog.all.contains { $0.id == station.id }
                || customStations.contains { $0.id == station.id }
            if !isInBuiltInOrCustom && !savedStations.contains(where: { $0.id == station.id }) {
                savedStations.append(station)
            }
        }
        persistFavorites()
    }

    func addCustomStation(_ station: RadioStation, addToFavorites: Bool = true) {
        let lowerURL = station.streamURL.lowercased()
        guard !customStations.contains(where: { $0.id == station.id || $0.streamURL.lowercased() == lowerURL }) else {
            return
        }
        customStations.insert(station, at: 0)
        persistCustomStations()
        if addToFavorites {
            favoriteIDs.insert(station.id)
            persistFavorites()
        }
    }

    func removeCustomStation(_ station: RadioStation) {
        customStations.removeAll { $0.id == station.id }
        favoriteIDs.remove(station.id)
        savedStations.removeAll { $0.id == station.id }
        persistCustomStations()
        persistFavorites()
        if currentStation?.id == station.id {
            shouldBePlaying = false
            player?.pause()
            isPlaying = false
            isBuffering = false
            statusMessage = "Removed"
        }
    }

    private func persistFavorites() {
        UserDefaults.standard.set(Array(favoriteIDs), forKey: favoritesKey)
        if let encoded = try? JSONEncoder().encode(savedStations) {
            UserDefaults.standard.set(encoded, forKey: savedStationsKey)
        }
    }

    private func persistCustomStations() {
        if let encoded = try? JSONEncoder().encode(customStations) {
            UserDefaults.standard.set(encoded, forKey: customStationsKey)
        }
    }

    func makeBackupDocument() -> FavoritesBackupDocument {
        let payload = FavoritesBackupPayload(
            favoriteIDs: Array(favoriteIDs).sorted(),
            favoriteStations: favoriteStations,
            customStations: customStations
        )
        return FavoritesBackupDocument(payload: payload)
    }

    func importBackup(from url: URL) -> Result<(favoritesAdded: Int, customAdded: Int), Error> {
        let didStartAccessing = url.startAccessingSecurityScopedResource()
        defer {
            if didStartAccessing {
                url.stopAccessingSecurityScopedResource()
            }
        }

        do {
            let data = try Data(contentsOf: url)
            let payload = try FavoritesBackupDocument.parseBackup(from: data)

            var customAdded = 0
            for station in payload.customStations {
                let lowerURL = station.streamURL.lowercased()
                if !customStations.contains(where: { $0.id == station.id || $0.streamURL.lowercased() == lowerURL }) {
                    customStations.append(station)
                    customAdded += 1
                }
            }

            var favoritesAdded = 0
            let catalogIDs = Set(StationCatalog.all.map { $0.id })
            let customIDs = Set(customStations.map { $0.id })

            for station in payload.favoriteStations {
                let isBuiltInOrCustom = catalogIDs.contains(station.id) || customIDs.contains(station.id)
                if !isBuiltInOrCustom && !savedStations.contains(where: { $0.id == station.id }) {
                    savedStations.append(station)
                }
                if favoriteIDs.insert(station.id).inserted {
                    favoritesAdded += 1
                }
            }

            for id in payload.favoriteIDs {
                if favoriteIDs.insert(id).inserted {
                    favoritesAdded += 1
                }
            }

            persistCustomStations()
            persistFavorites()

            return .success((favoritesAdded: favoritesAdded, customAdded: customAdded))
        } catch {
            return .failure(error)
        }
    }

    func pauseForVideo() {
        wasPlayingBeforeVideo = shouldBePlaying
        if isPlaying || isBuffering {
            player?.pause()
            isPlaying = false
            isBuffering = false
            statusMessage = "Paused (Cam Active)"
            if let st = currentStation {
                updateNowPlayingInfo(for: st)
            }
        }
    }

    func resumeAfterVideo() {
        if wasPlayingBeforeVideo && shouldBePlaying {
            wasPlayingBeforeVideo = false
            activateAudioSession()
            isBuffering = true
            statusMessage = "Connecting..."
            player?.play()
            if let st = currentStation {
                updateNowPlayingInfo(for: st)
            }
        }
    }

    func isFavorite(_ station: RadioStation) -> Bool {
        favoriteIDs.contains(station.id)
    }

    func setSleepTimer(minutes: Int) {
        sleepWorkItem?.cancel()
        sleepTimerMinutes = minutes
        guard minutes > 0 else { return }

        let work = DispatchWorkItem { [weak self] in
            DispatchQueue.main.async {
                self?.shouldBePlaying = false
                self?.player?.pause()
                self?.isPlaying = false
                self?.sleepTimerMinutes = 0
                self?.statusMessage = "Paused (Sleep Timer)"
                if let st = self?.currentStation {
                    self?.updateNowPlayingInfo(for: st)
                }
            }
        }
        sleepWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(minutes * 60), execute: work)
    }

    /// Sets the audio session category to `.playback` without interrupting an already-configured session.
    func configureAudioCategory() {
        let session = AVAudioSession.sharedInstance()
        guard session.category != .playback || session.mode != .default else {
            return
        }
        do {
            try session.setCategory(.playback, mode: .default, options: [])
            audioDiagnosticMessage = nil
        } catch {
            audioDiagnosticMessage = "setCategory error: \(error.localizedDescription)"
            print("[WaveTune Audio] setCategory error: \(error.localizedDescription)")
        }
    }

    /// Ensures `.playback` category is set and activates the session for playback.
    func activateAudioSession() {
        configureAudioCategory()
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setActive(true)
            audioDiagnosticMessage = nil
        } catch {
            audioDiagnosticMessage = "setActive error: \(error.localizedDescription)"
            print("[WaveTune Audio] setActive error: \(error.localizedDescription)")
        }
    }

    private func setupSessionObservers() {
        // Keep playback running if iOS pauses transiently during lock/background transition
        NotificationCenter.default.publisher(for: UIApplication.didEnterBackgroundNotification)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self = self else { return }
                print("[WaveTune Audio] didEnterBackground — shouldBePlaying=\(self.shouldBePlaying), isPlaying=\(self.isPlaying), bgMode=\(self.backgroundAudioModeEnabled)")
                guard self.shouldBePlaying else { return }
                if let player = self.player, player.timeControlStatus == .paused {
                    player.play()
                }
                if let st = self.currentStation {
                    self.updateNowPlayingInfo(for: st)
                }
            }
            .store(in: &sessionCancellables)

        // Handle phone calls, Siri, alarms, and other audio interruptions
        NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] notification in
                self?.handleInterruption(notification)
            }
            .store(in: &sessionCancellables)

        // Handle audio route changes (e.g., unplugging headphones / Bluetooth disconnect)
        NotificationCenter.default.publisher(for: AVAudioSession.routeChangeNotification)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] notification in
                self?.handleRouteChange(notification)
            }
            .store(in: &sessionCancellables)

        // Recover if iOS resets media services
        NotificationCenter.default.publisher(for: AVAudioSession.mediaServicesWereResetNotification)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self = self else { return }
                print("[WaveTune Audio] mediaServicesWereReset")
                self.activateAudioSession()
                if self.shouldBePlaying, let st = self.currentStation {
                    self.currentStation = nil
                    self.play(st)
                }
            }
            .store(in: &sessionCancellables)
    }

    private func handleInterruption(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let typeValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: typeValue) else {
            return
        }

        switch type {
        case .began:
            wasPlayingBeforeInterruption = shouldBePlaying
            player?.pause()
            isPlaying = false
            isBuffering = false
            print("[WaveTune Audio] interruption began (wasPlaying=\(wasPlayingBeforeInterruption))")
            if let st = currentStation {
                updateNowPlayingInfo(for: st)
            }
        case .ended:
            let optionsValue = userInfo[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0
            let options = AVAudioSession.InterruptionOptions(rawValue: optionsValue)
            print("[WaveTune Audio] interruption ended (shouldResume=\(options.contains(.shouldResume)))")
            if wasPlayingBeforeInterruption && (options.contains(.shouldResume) || shouldBePlaying) {
                activateAudioSession()
                player?.play()
                wasPlayingBeforeInterruption = false
            }
        @unknown default:
            break
        }
    }

    private func handleRouteChange(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let reasonValue = userInfo[AVAudioSessionRouteChangeReasonKey] as? UInt,
              let reason = AVAudioSession.RouteChangeReason(rawValue: reasonValue) else {
            return
        }

        if reason == .oldDeviceUnavailable {
            print("[WaveTune Audio] oldDeviceUnavailable — pausing")
            shouldBePlaying = false
            player?.pause()
            isPlaying = false
            isBuffering = false
            statusMessage = "Paused"
            if let st = currentStation {
                updateNowPlayingInfo(for: st)
            }
        }
    }

    private func loadFavorites() {
        if let saved = UserDefaults.standard.stringArray(forKey: favoritesKey) {
            favoriteIDs = Set(saved)
        }
        if let data = UserDefaults.standard.data(forKey: savedStationsKey),
           let decoded = try? JSONDecoder().decode([RadioStation].self, from: data) {
            savedStations = decoded
        }
        if let customData = UserDefaults.standard.data(forKey: customStationsKey),
           let decodedCustom = try? JSONDecoder().decode([RadioStation].self, from: customData) {
            customStations = decodedCustom
        }
    }

    private func updateNowPlayingInfo(for station: RadioStation) {
        let info: [String: Any] = [
            MPMediaItemPropertyTitle: station.name,
            MPMediaItemPropertyArtist: "\(station.flag) \(station.country) · \(station.genre)",
            MPMediaItemPropertyAlbumTitle: "WaveTune Radio Osa",
            MPMediaItemPropertyArtwork: defaultArtwork,
            MPNowPlayingInfoPropertyMediaType: MPNowPlayingInfoMediaType.audio.rawValue,
            MPNowPlayingInfoPropertyIsLiveStream: true,
            MPNowPlayingInfoPropertyDefaultPlaybackRate: 1.0,
            MPNowPlayingInfoPropertyPlaybackRate: (isPlaying || (shouldBePlaying && isBuffering)) ? 1.0 : 0.0
        ]
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }

    func skipStation(by delta: Int) {
        let list = activeQueue
        guard !list.isEmpty else { return }
        guard let current = currentStation, let idx = list.firstIndex(of: current) else {
            play(list[0], in: list)
            return
        }
        let nextIdx = (idx + delta + list.count) % list.count
        play(list[nextIdx], in: list)
    }

    private func setupRemoteCommandCenter() {
        let center = MPRemoteCommandCenter.shared()

        // Disable seek/scrub controls for live radio streams so CarPlay displays clean controls.
        center.seekForwardCommand.isEnabled = false
        center.seekBackwardCommand.isEnabled = false
        center.changePlaybackPositionCommand.isEnabled = false

        center.playCommand.isEnabled = true
        center.playCommand.addTarget { [weak self] _ in
            guard let self = self else { return .commandFailed }
            DispatchQueue.main.async {
                if !self.isPlaying {
                    self.shouldBePlaying = true
                    self.activateAudioSession()
                    self.player?.play()
                }
            }
            return .success
        }

        center.pauseCommand.isEnabled = true
        center.pauseCommand.addTarget { [weak self] _ in
            guard let self = self else { return .commandFailed }
            DispatchQueue.main.async {
                self.shouldBePlaying = false
                self.player?.pause()
                self.isPlaying = false
                self.isBuffering = false
                self.statusMessage = "Paused"
                if let st = self.currentStation {
                    self.updateNowPlayingInfo(for: st)
                }
            }
            return .success
        }

        center.stopCommand.isEnabled = true
        center.stopCommand.addTarget { [weak self] _ in
            guard let self = self else { return .commandFailed }
            DispatchQueue.main.async {
                self.shouldBePlaying = false
                self.player?.pause()
                self.isPlaying = false
                self.isBuffering = false
                self.statusMessage = "Stopped"
                if let st = self.currentStation {
                    self.updateNowPlayingInfo(for: st)
                }
            }
            return .success
        }

        center.togglePlayPauseCommand.isEnabled = true
        center.togglePlayPauseCommand.addTarget { [weak self] _ in
            guard let self = self else { return .commandFailed }
            DispatchQueue.main.async {
                self.togglePlayPause()
            }
            return .success
        }

        center.nextTrackCommand.isEnabled = true
        center.nextTrackCommand.addTarget { [weak self] _ in
            guard let self = self else { return .commandFailed }
            DispatchQueue.main.async {
                self.skipStation(by: 1)
            }
            return .success
        }

        center.previousTrackCommand.isEnabled = true
        center.previousTrackCommand.addTarget { [weak self] _ in
            guard let self = self else { return .commandFailed }
            DispatchQueue.main.async {
                self.skipStation(by: -1)
            }
            return .success
        }
    }
}
