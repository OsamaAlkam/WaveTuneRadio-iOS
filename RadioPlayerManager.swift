import Foundation
import AVFoundation
import MediaPlayer

final class RadioPlayerManager: ObservableObject {
    @Published var currentStation: RadioStation?
    @Published var isPlaying: Bool = false
    @Published var statusMessage: String = ""
    @Published var favoriteIDs: Set<String> = []
    @Published var sleepTimerMinutes: Int = 0

    private var player: AVPlayer?
    private var sleepWorkItem: DispatchWorkItem?
    private let favoritesKey = "wavetune_ios_favorites"

    init() {
        loadFavorites()
        setupRemoteCommandCenter()
    }

    func play(_ station: RadioStation) {
        if currentStation == station {
            togglePlayPause()
            return
        }

        guard let url = URL(string: station.streamURL) else {
            statusMessage = "Invalid stream URL"
            return
        }

        currentStation = station
        statusMessage = "Connecting..."

        let item = AVPlayerItem(url: url)
        player = AVPlayer(playerItem: item)
        player?.play()
        isPlaying = true
        statusMessage = "LIVE"
        updateNowPlayingInfo(for: station)
    }

    func togglePlayPause() {
        guard let player = player else { return }
        if isPlaying {
            player.pause()
            isPlaying = false
            statusMessage = "Paused"
        } else {
            player.play()
            isPlaying = true
            statusMessage = "LIVE"
        }
        if let station = currentStation {
            updateNowPlayingInfo(for: station)
        }
    }

    func toggleFavorite(_ station: RadioStation) {
        if favoriteIDs.contains(station.id) {
            favoriteIDs.remove(station.id)
        } else {
            favoriteIDs.insert(station.id)
        }
        UserDefaults.standard.set(Array(favoriteIDs), forKey: favoritesKey)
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

    private func loadFavorites() {
        if let saved = UserDefaults.standard.stringArray(forKey: favoritesKey) {
            favoriteIDs = Set(saved)
        }
    }

    private func updateNowPlayingInfo(for station: RadioStation) {
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: station.name,
            MPMediaItemPropertyArtist: "\(station.country) · \(station.genre)",
            MPNowPlayingInfoPropertyIsLiveStream: true,
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? 1.0 : 0.0
        ]
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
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
    }
}
