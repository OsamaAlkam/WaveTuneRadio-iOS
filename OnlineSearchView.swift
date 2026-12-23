import SwiftUI

struct OnlineSearchView: View {
    @EnvironmentObject var player: RadioPlayerManager
    @ObservedObject var searchService: RadioSearchService
    @Binding var query: String
    @Binding var scope: RadioSearchScope
    var onGoHome: () -> Void
    var onOpenCarMode: () -> Void
    var onOpenHelp: () -> Void
    var onOpenWebcam: (RadioStation) -> Void
    var onAddStation: () -> Void

    private let quickSearches: [(label: String, query: String)] = [
        ("Quran", "Quran"),
        ("Arabic", "Arabic"),
        ("Jordan", "Jordan"),
        ("Turkish", "Turkish"),
        ("News", "News"),
        ("Sports", "Sports"),
        ("Talk", "Talk"),
        ("BBC", "BBC")
    ]

    private let genres: [(label: String, query: String)] = [
        ("Pop", "pop"),
        ("Country", "country"),
        ("Rock", "rock"),
        ("Jazz", "jazz"),
        ("Classical", "classical"),
        ("Hip Hop", "hiphop"),
        ("R&B", "rnb"),
        ("Chill", "chill"),
        ("Dance", "dance"),
        ("Electronic", "electronic"),
        ("Oldies", "oldies"),
        ("80s", "80s"),
        ("90s", "90s"),
        ("Blues", "blues"),
        ("Reggae", "reggae"),
        ("Folk", "folk"),
        ("Ambient", "ambient"),
        ("Latin", "latin"),
        ("Acoustic", "acoustic"),
        ("Top 40", "top 40")
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Search Bar
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)

                    TextField("Search thousands of stations online...", text: $query)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .submitLabel(.search)
                        .onSubmit {
                            runSearch()
                        }

                    if !query.isEmpty {
                        Button {
                            query = ""
                            searchService.clear()
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(.secondary)
                        }
                    }

                    Button {
                        runSearch()
                    } label: {
                        Text("Go")
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.accentColor)
                            .foregroundStyle(.white)
                            .clipShape(Capsule())
                    }
                    .disabled(query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .padding(.horizontal)
                .padding(.top, 8)

                // Scope Filter Pills
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(RadioSearchScope.allCases) { item in
                            let selected = scope == item
                            Button {
                                scope = item
                                if !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                    runSearch()
                                }
                            } label: {
                                Text(item.label)
                                    .font(.subheadline.weight(.medium))
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 7)
                                    .background(selected ? Color.accentColor : Color(.secondarySystemBackground))
                                    .foregroundStyle(selected ? .white : .primary)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 10)
                }

                // Content Area
                contentArea
            }
            .navigationTitle("Online Search")
            .toolbar {
                ToolbarItemGroup(placement: .topBarLeading) {
                    Button(action: onGoHome) {
                        Image(systemName: "house.fill")
                    }
                    .accessibilityLabel("Home")

                    Button(action: onAddStation) {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Add Station by URL")
                }
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button(action: onOpenCarMode) {
                        Image(systemName: "car.fill")
                    }
                    .accessibilityLabel("Car Mode")

                    Button(action: onOpenHelp) {
                        Image(systemName: "questionmark.circle")
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var contentArea: some View {
        if searchService.isSearching {
            Spacer()
            VStack(spacing: 12) {
                ProgressView()
                    .controlSize(.large)
                Text("Searching online stations...")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        } else if let errorMessage = searchService.errorMessage {
            ContentUnavailableView {
                Label("Search Failed", systemImage: "wifi.exclamationmark")
            } description: {
                Text(errorMessage)
            } actions: {
                Button("Retry") {
                    runSearch()
                }
                .buttonStyle(.borderedProminent)
            }
        } else if !searchService.hasSearched {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    VStack(spacing: 6) {
                        Image(systemName: "antenna.radiowaves.left.and.right")
                            .font(.system(size: 40))
                            .foregroundStyle(Color.accentColor)
                        Text("Discover Stations Worldwide")
                            .font(.headline)
                        Text("Search by name, country, language, or genre. Tap the heart to save any station to Favorites & CarPlay.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)

                    Text("Quick Searches")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)

                    suggestionGrid(items: quickSearches)

                    Text("Genres")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .padding(.top, 6)

                    suggestionGrid(items: genres)
                }
                .padding()
                .padding(.bottom, player.currentStation != nil ? 76 : 16)
            }
        } else if searchService.results.isEmpty {
            ContentUnavailableView(
                "No Stations Found",
                systemImage: "radio",
                description: Text("Try a different keyword or switch the search filter.")
            )
        } else {
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    Text("\(searchService.results.count) stations found")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 12)

                    LazyVStack(spacing: 0) {
                        ForEach(Array(searchService.results.enumerated()), id: \.element.id) { index, station in
                            searchResultRow(station)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                            if index < searchService.results.count - 1 {
                                Divider()
                                    .padding(.horizontal, 14)
                            }
                        }
                    }
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, player.currentStation != nil ? 90 : 20)
            }
            .background(Color(.systemGroupedBackground))
        }
    }

    private func searchResultRow(_ station: RadioStation) -> some View {
        let isCurrent = player.currentStation == station
        return HStack(spacing: 12) {
            Text(station.flag)
                .font(.title2)
                .frame(width: 42, height: 42)
                .background(Color(.secondarySystemFill))
                .clipShape(RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 3) {
                Text(station.name)
                    .font(.headline)
                    .foregroundStyle(isCurrent ? Color.accentColor : .primary)
                    .lineLimit(1)
                Text("\(station.country) · \(station.language) · \(station.genre)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            if station.hasWebcam {
                Button {
                    onOpenWebcam(station)
                } label: {
                    Image(systemName: station.isDirectVideoWebcam ? "video.fill" : "video")
                        .foregroundStyle(Color.accentColor)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(station.isDirectVideoWebcam ? "Watch Live Camera" : "Open Studio Page")
            }

            Button {
                player.toggleFavorite(station)
            } label: {
                Image(systemName: player.isFavorite(station) ? "heart.fill" : "heart")
                    .foregroundStyle(player.isFavorite(station) ? .red : .secondary)
            }
            .buttonStyle(.plain)

            Image(systemName: isCurrent && player.isPlaying ? "waveform" : "play.circle.fill")
                .font(.title2)
                .foregroundStyle(Color.accentColor)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            player.play(station, in: searchService.results)
        }
    }

    private func suggestionGrid(items: [(label: String, query: String)]) -> some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 10)], spacing: 10) {
            ForEach(items, id: \.label) { item in
                Button {
                    query = item.query
                    scope = .all
                    runSearch()
                } label: {
                    Text(item.label)
                        .font(.subheadline.weight(.medium))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .foregroundStyle(.primary)
                }
            }
        }
    }

    private func runSearch() {
        searchService.search(query: query, scope: scope)
    }
}
