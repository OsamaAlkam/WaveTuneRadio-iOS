import SwiftUI
import UIKit

struct CarModeView: View {
    @EnvironmentObject var player: RadioPlayerManager
    @Environment(\.dismiss) private var dismiss
    let isArabic: Bool

    @State private var selectedRegion: String = "ALL"

    private var activeList: [RadioStation] {
        if selectedRegion == "FAVORITES" {
            return StationCatalog.all.filter { player.isFavorite($0) }
        }
        let base = StationCatalog.all.filter { $0.exclusive }
        if selectedRegion == "ALL" {
            return StationCatalog.all
        }
        return base.filter { $0.country == selectedRegion }
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 24) {
                // Top Bar: Car Mode Title + Large Exit Button
                HStack {
                    Label(isArabic ? "وضع القيادة" : "Car Mode", systemImage: "car.fill")
                        .font(.title2.bold())
                        .foregroundStyle(.white)

                    Spacer()

                    Button {
                        dismiss()
                    } label: {
                        Text(isArabic ? "خروج" : "Exit")
                            .font(.headline.bold())
                            .foregroundStyle(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                            .background(Color.white.opacity(0.18), in: Capsule())
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)

                // Quick Switcher (Favorites / Jordan / US / Turkey)
                HStack(spacing: 10) {
                    regionButton(code: "FAVORITES", flag: "❤️", title: isArabic ? "المفضلة" : "Favs")
                    regionButton(code: "Jordan", flag: "🇯🇴", title: isArabic ? "الأردن" : "Jordan")
                    regionButton(code: "United States", flag: "🇺🇸", title: isArabic ? "أمريكا" : "US")
                    regionButton(code: "Turkey", flag: "🇹🇷", title: isArabic ? "تركيا" : "Turkey")
                }
                .padding(.horizontal, 16)

                Spacer()

                // Now Playing Display (Large, Glanceable)
                VStack(spacing: 12) {
                    Text(player.currentStation?.flag ?? "📻")
                        .font(.system(size: 72))

                    Text(player.currentStation?.displayName(isArabic: isArabic) ?? (isArabic ? "اختر محطة" : "Tap Play to Start"))
                        .font(.system(size: 32, weight: .bold))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .padding(.horizontal, 16)

                    if let station = player.currentStation {
                        Text("\(station.displayCountry(isArabic: isArabic)) · \(station.genre)")
                            .font(.title3)
                            .foregroundStyle(.white.opacity(0.75))
                            .lineLimit(1)
                    }

                    HStack(spacing: 8) {
                        Circle()
                            .fill(player.isPlaying ? Color.red : Color.gray)
                            .frame(width: 10, height: 10)
                        Text(player.isPlaying ? (isArabic ? "بث مباشر" : "LIVE") : (player.statusMessage.isEmpty ? (isArabic ? "جاهز" : "Ready") : player.statusMessage))
                            .font(.headline)
                            .foregroundStyle(player.isPlaying ? .red : .white.opacity(0.7))
                    }
                    .padding(.top, 4)
                }

                Spacer()

                // Oversized Driver Controls (Previous / Play-Pause / Next)
                HStack(spacing: 28) {
                    Button {
                        skipStation(by: -1)
                    } label: {
                        Image(systemName: "backward.fill")
                            .font(.system(size: 34, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 80, height: 80)
                            .background(Color.white.opacity(0.16), in: Circle())
                    }

                    Button {
                        if player.currentStation == nil, let first = activeList.first {
                            player.play(first)
                        } else {
                            player.togglePlayPause()
                        }
                    } label: {
                        Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 46, weight: .bold))
                            .foregroundStyle(.black)
                            .frame(width: 112, height: 112)
                            .background(Color.white, in: Circle())
                    }

                    Button {
                        skipStation(by: 1)
                    } label: {
                        Image(systemName: "forward.fill")
                            .font(.system(size: 34, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 80, height: 80)
                            .background(Color.white.opacity(0.16), in: Circle())
                    }
                }
                .environment(\.layoutDirection, .leftToRight)

                // Bottom Favorite Button
                if let station = player.currentStation {
                    Button {
                        player.toggleFavorite(station)
                    } label: {
                        Label(
                            player.isFavorite(station)
                                ? (isArabic ? "في المفضلة" : "Saved to Favorites")
                                : (isArabic ? "إضافة للمفضلة" : "Add to Favorites"),
                            systemImage: player.isFavorite(station) ? "heart.fill" : "heart"
                        )
                        .font(.headline)
                        .foregroundStyle(player.isFavorite(station) ? .red : .white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .padding(.horizontal, 24)
                }

                Spacer(minLength: 12)
            }
        }
        .environment(\.layoutDirection, isArabic ? .rightToLeft : .leftToRight)
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
        }
    }

    private func regionButton(code: String, flag: String, title: String) -> some View {
        let isSelected = selectedRegion == code
        return Button {
            selectedRegion = isSelected ? "ALL" : code
            if let first = activeList.first {
                player.play(first)
            }
        } label: {
            VStack(spacing: 4) {
                Text(flag)
                    .font(.title2)
                Text(title)
                    .font(.subheadline.bold())
            }
            .foregroundStyle(isSelected ? .black : .white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(isSelected ? Color.white : Color.white.opacity(0.15), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }

    private func skipStation(by delta: Int) {
        let list = activeList
        guard !list.isEmpty else { return }
        guard let current = player.currentStation,
              let idx = list.firstIndex(of: current) else {
            player.play(list[0])
            return
        }
        let nextIndex = (idx + delta + list.count) % list.count
        player.play(list[nextIndex])
    }
}
