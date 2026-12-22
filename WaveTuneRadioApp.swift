import SwiftUI
import AVFoundation

@main
struct WaveTuneRadioApp: App {
    @ObservedObject private var player = RadioPlayerManager.shared

    init() {
        RadioPlayerManager.shared.activateAudioSession()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(player)
        }
    }
}
