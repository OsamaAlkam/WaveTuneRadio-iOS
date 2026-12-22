import Foundation
import AVFoundation
import MediaPlayer
import Combine

final class RadioPlayerManager: ObservableObject {
    static let shared = RadioPlayerManager()

    @Published var currentStation: RadioStation?
    @Published var isPlaying: Bool = false
    @Published var isBuffering: Bool = false
    @Published var statusMessage: String = ""
    @Published var favoriteIDs: Set<String> = []
    @Published var savedStations: [RadioStation] = []
    @Published var sleepTimerMinutes: Int = 0

    var favoriteStations: [RadioStation] {
        var result: [RadioStation] = []
        var seen = Set<String>()
        for station in StationCatalog.all + savedStations where favoriteIDs.contains(station.id) {
            if seen.insert(station.id).inserted {
                result.append(station)
            }
        }
        return result
    }

    private var player: AVPlayer?
    private var cancellables = Set<AnyCancellable>()
    private var sleepWorkItem: DispatchWorkItem?
    private var currentQueue: [RadioStation] = StationCatalog.all
    private let favoritesKey = "wavetune_ios_favorites"
    private let savedStationsKey = "wavetune_ios_saved_stations"

    init() {
        loadFavorites()
        setupRemoteCommandCenter()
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

        activateAudioSession()

        cancellables.removeAll()
        player?.pause()

        currentStation = station
        isBuffering = true
        isPlaying = false
        statusMessage = "Connecting..."

        let asset = AVURLAsset(url: url, options: [
            "AVURLAssetHTTPHeaderFieldsKey": ["User-Agent": "WaveTuneRadio/1.0"]
        ])
        let item = AVPlayerItem(asset: asset)
        let newPlayer = AVPlayer(playerItem: item)
        newPlayer.automaticallyWaitsToMinimizeStalling = true
        self.player = newPlayer

        item.publisher(for: \.status)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] status in
                guard let self = self else { return }
                switch status {
                case .readyToPlay:
                    self.isBuffering = false
                    self.statusMessage = "LIVE"
                case .failed:
                    self.isBuffering = false
                    self.isPlaying = false
                    self.statusMessage = item.error?.localizedDescription ?? "Stream unavailable"
                default:
                    break
                }
            }
            .store(in: &cancellables)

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
                @unknown default:
                    break
                }
                if let st = self.currentStation {
                    self.updateNowPlayingInfo(for: st)
                }
            }
            .store(in: &cancellables)

        newPlayer.play()
        updateNowPlayingInfo(for: station)
    }

    func togglePlayPause() {
        guard let player = player else { return }
        if isPlaying || isBuffering {
            player.pause()
            isPlaying = false
            isBuffering = false
            statusMessage = "Paused"
        } else {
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
            let isInCatalog = StationCatalog.all.contains { $0.id == station.id }
            if !isInCatalog && !savedStations.contains(where: { $0.id == station.id }) {
                savedStations.append(station)
            }
        }
        UserDefaults.standard.set(Array(favoriteIDs), forKey: favoritesKey)
        if let encoded = try? JSONEncoder().encode(savedStations) {
            UserDefaults.standard.set(encoded, forKey: savedStationsKey)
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
                self?.player?.pause()
                self?.isPlaying = false
                self?.sleepTimerMinutes = 0
                self?.statusMessage = "Paused (Sleep Timer)"
            }
        }
        sleepWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(minutes * 60), execute: work)
    }

    private func activateAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [])
            try session.setActive(true)
        } catch {
            print("AVAudioSession error: \(error.localizedDescription)")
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
    }

    private func updateNowPlayingInfo(for station: RadioStation) {
        let info: [String: Any] = [
            MPMediaItemPropertyTitle: station.name,
            MPMediaItemPropertyArtist: "\(station.country) · \(station.genre)",
            MPNowPlayingInfoPropertyIsLiveStream: true,
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? 1.0 : 0.0
        ]
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }

    func skipStation(by delta: Int) {
        let list = currentQueue.isEmpty ? StationCatalog.all : currentQueue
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
        center.playCommand.addTarget { [weak self] _ in
            if self?.isPlaying == false { self?.togglePlayPause() }
            return .success
        }
        center.pauseCommand.addTarget { [weak self] _ in
            if self?.isPlaying == true { self?.togglePlayPause() }
            return .success
        }
        center.togglePlayPauseCommand.addTarget { [weak self] _ in
            self?.togglePlayPause()
            return .success
        }
        center.nextTrackCommand.isEnabled = true
        center.nextTrackCommand.addTarget { [weak self] _ in
            self?.skipStation(by: 1)
            return .success
        }
        center.previousTrackCommand.isEnabled = true
        center.previousTrackCommand.addTarget { [weak self] _ in
            self?.skipStation(by: -1)
            return .success
        }
    }
}
