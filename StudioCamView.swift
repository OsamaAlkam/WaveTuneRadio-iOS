import SwiftUI
import AVKit
import Combine
import SafariServices

struct StudioCamSheet: View {
    let station: RadioStation
    var onGoHome: (() -> Void)? = nil
    @Environment(\.dismiss) private var dismiss
    @State private var videoPlayer: AVPlayer?
    @State private var hasError = false
    @State private var cancellable: AnyCancellable?

    var body: some View {
        NavigationStack {
            Group {
                if let urlString = station.webcamURL, let url = URL(string: urlString) {
                    if station.isDirectVideoWebcam {
                        liveVideoView(url: url)
                    } else {
                        SafariWebView(url: url)
                            .ignoresSafeArea(edges: .bottom)
                    }
                } else {
                    ContentUnavailableView(
                        "Camera Unavailable",
                        systemImage: "video.slash",
                        description: Text("No live camera stream is available for this station right now.")
                    )
                }
            }
            .navigationTitle("\(station.flag) \(station.name)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        onGoHome?()
                        dismiss()
                    } label: {
                        Image(systemName: "house.fill")
                    }
                    .accessibilityLabel("Home")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .onAppear {
            if station.isDirectVideoWebcam {
                RadioPlayerManager.shared.pauseForVideo()
            }
        }
        .onDisappear {
            cancellable?.cancel()
            cancellable = nil
            videoPlayer?.pause()
            videoPlayer = nil
            if station.isDirectVideoWebcam {
                RadioPlayerManager.shared.resumeAfterVideo()
            }
        }
    }

    @ViewBuilder
    private func liveVideoView(url: URL) -> some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 16) {
                HStack(spacing: 8) {
                    Circle()
                        .fill(Color.red)
                        .frame(width: 9, height: 9)
                    Text("LIVE STUDIO CAM")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.white)
                    Spacer()
                    Text("\(station.country) · \(station.genre)")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.75))
                        .lineLimit(1)
                }
                .padding(.horizontal)
                .padding(.top, 12)

                if hasError {
                    Spacer()
                    VStack(spacing: 10) {
                        Image(systemName: "video.slash.fill")
                            .font(.system(size: 40))
                            .foregroundStyle(.white.opacity(0.7))
                        Text("Camera stream is temporarily offline.")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.8))
                        Button("Retry") {
                            hasError = false
                            startVideo(url: url)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    Spacer()
                } else if let player = videoPlayer {
                    VideoPlayer(player: player)
                        .aspectRatio(16 / 9, contentMode: .fit)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .padding(.horizontal, 12)
                } else {
                    Spacer()
                    ProgressView()
                        .tint(.white)
                        .controlSize(.large)
                    Text("Connecting to live camera...")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.75))
                    Spacer()
                }

                Spacer()
            }
        }
        .onAppear {
            startVideo(url: url)
        }
    }

    private func startVideo(url: URL) {
        cancellable?.cancel()
        let asset = AVURLAsset(url: url, options: [
            "AVURLAssetHTTPHeaderFieldsKey": ["User-Agent": "WaveTuneRadioOsa/1.0"]
        ])
        let item = AVPlayerItem(asset: asset)
        cancellable = item.publisher(for: \.status)
            .receive(on: DispatchQueue.main)
            .sink { status in
                if status == .failed {
                    hasError = true
                }
            }
        let player = AVPlayer(playerItem: item)
        player.audiovisualBackgroundPlaybackPolicy = .continuesIfPossible
        self.videoPlayer = player
        player.play()
    }
}

struct SafariWebView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        let config = SFSafariViewController.Configuration()
        config.entersReaderIfAvailable = false
        let vc = SFSafariViewController(url: url, configuration: config)
        return vc
    }

    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}
