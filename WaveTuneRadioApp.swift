import SwiftUI
import AVFoundation

@main
struct WaveTuneRadioApp: App {
    @ObservedObject private var player = RadioPlayerManager.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(player)
        }
    }
}
