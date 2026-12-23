import SwiftUI
import UIKit

struct AddStationSheet: View {
    var onGoHome: (() -> Void)? = nil
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var player = RadioPlayerManager.shared

    @State private var streamURL = ""
    @State private var stationName = ""
    @State private var country = "Jordan"
    @State private var language = "Arabic"
    @State private var genre = "Custom Stream"
    @State private var webcamURL = ""
    @State private var addToFavorites = true
    @State private var playImmediately = true
    @State private var errorMessage: String?

    private let countryPresets: [(name: String, flag: String)] = [
        ("Jordan", "🇯🇴"),
        ("United States", "🇺🇸"),
        ("Turkey", "🇹🇷"),
        ("UAE", "🇦🇪"),
        ("Saudi Arabia", "🇸🇦"),
        ("Lebanon", "🇱🇧"),
        ("Egypt", "🇪🇬"),
        ("United Kingdom", "🇬🇧"),
        ("France", "🇫🇷"),
        ("Germany", "🇩🇪"),
        ("Custom", "📻")
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    // Stream URL (Required)
                    formCard(title: "Stream URL (Required)") {
                        HStack(spacing: 8) {
                            TextField("https://example.com/stream.mp3", text: $streamURL)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .keyboardType(.URL)

                            Button {
                                if let pasted = UIPasteboard.general.string {
                                    streamURL = pasted.trimmingCharacters(in: .whitespacesAndNewlines)
                                    errorMessage = nil
                                }
                            } label: {
                                Text("Paste")
                                    .font(.caption.weight(.semibold))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(Color.accentColor.opacity(0.15))
                                    .foregroundStyle(Color.accentColor)
                                    .clipShape(Capsule())
                            }
                        }

                        Divider()

                        Text("Supports MP3, AAC, HLS (.m3u8), Icecast, and Shoutcast HTTP/HTTPS links.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    // Station Details
                    formCard(title: "Station Details") {
                        TextField("Station Name (optional)", text: $stationName)
                        Divider()
                        TextField("Genre (e.g. Pop, News, Quran)", text: $genre)
                        Divider()
                        TextField("Language (e.g. Arabic, English)", text: $language)
                        Divider()

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Country")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(countryPresets, id: \.name) { preset in
                                        let selected = country == preset.name
                                        Button {
                                            country = preset.name
                                        } label: {
                                            Text("\(preset.flag) \(preset.name)")
                                                .font(.caption.weight(.medium))
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 7)
                                                .background(selected ? Color.accentColor : Color(.tertiarySystemFill))
                                                .foregroundStyle(selected ? .white : .primary)
                                                .clipShape(Capsule())
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Optional Web Camera URL
                    formCard(title: "Live Camera / Studio URL (Optional)") {
                        TextField("https://example.com/live.m3u8", text: $webcamURL)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .keyboardType(.URL)
                    }

                    // Options
                    formCard(title: "Options") {
                        Toggle("Add to Favorites (Car Mode & CarPlay)", isOn: $addToFavorites)
                        Divider()
                        Toggle("Play immediately after adding", isOn: $playImmediately)
                    }

                    if let errorMessage = errorMessage {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                            Text(errorMessage)
                                .font(.footnote.weight(.medium))
                        }
                        .foregroundStyle(.red)
                        .padding(.horizontal, 6)
                    }

                    Button {
                        saveStation()
                    } label: {
                        Text(playImmediately ? "Add & Play Station" : "Add Station")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.accentColor)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .padding(.top, 4)
                }
                .padding(16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Add Station by URL")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        onGoHome?()
                        dismiss()
                    } label: {
                        Image(systemName: "house.fill")
                    }
                    .accessibilityLabel("Home")
                }
            }
        }
        .environment(\.layoutDirection, .leftToRight)
    }

    private func formCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 12)

            VStack(alignment: .leading, spacing: 12) {
                content()
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private func saveStation() {
        let trimmedURL = streamURL.trimmingCharacters(in: .whitespacesAndNewlines)
        let lowerURL = trimmedURL.lowercased()

        guard lowerURL.hasPrefix("https://") || lowerURL.hasPrefix("http://"),
              let parsedURL = URL(string: trimmedURL),
              parsedURL.host != nil else {
            errorMessage = "Please enter a valid http:// or https:// radio stream URL."
            return
        }

        if player.allAvailableStations.contains(where: { $0.streamURL.lowercased() == lowerURL }) {
            errorMessage = "This stream URL is already in your station list."
            return
        }

        let trimmedName = stationName.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalName = trimmedName.isEmpty ? (parsedURL.host ?? "Custom Radio") : trimmedName

        let trimmedGenre = genre.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalGenre = trimmedGenre.isEmpty ? "Custom Stream" : trimmedGenre

        let trimmedLanguage = language.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalLanguage = trimmedLanguage.isEmpty ? "Global" : trimmedLanguage

        let trimmedCountry = country.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalCountry = trimmedCountry.isEmpty ? "Custom" : trimmedCountry
        let flag = countryPresets.first(where: { $0.name == finalCountry })?.flag ?? "📻"

        let trimmedCam = webcamURL.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalCam: String?
        if !trimmedCam.isEmpty {
            let lowerCam = trimmedCam.lowercased()
            guard (lowerCam.hasPrefix("https://") || lowerCam.hasPrefix("http://")),
                  URL(string: trimmedCam)?.host != nil else {
                errorMessage = "The optional camera URL must start with http:// or https://."
                return
            }
            finalCam = trimmedCam
        } else {
            finalCam = nil
        }

        let station = RadioStation(
            id: "custom-\(UUID().uuidString)",
            name: finalName,
            nameAr: finalName,
            country: finalCountry,
            countryAr: finalCountry,
            flag: flag,
            language: finalLanguage,
            languageAr: finalLanguage,
            genre: finalGenre,
            city: finalCountry,
            exclusive: false,
            streamURL: trimmedURL,
            webcamURL: finalCam
        )

        errorMessage = nil
        player.addCustomStation(station, addToFavorites: addToFavorites)

        if playImmediately {
            player.play(station, in: player.customStations + player.favoriteStations)
        }

        dismiss()
    }
}
