import SwiftUI

struct OnlineSearchView: View {
    @EnvironmentObject var player: RadioPlayerManager
    @ObservedObject var searchService: RadioSearchService
    @Binding var query: String
    @Binding var scope: RadioSearchScope
    let isArabic: Bool
    var onOpenCarMode: () -> Void
    var onOpenHelp: () -> Void
    var onToggleLanguage: () -> Void

    private let suggestions = [
        ("Quran", "قرآن"),
        ("Arabic", "عربي"),
        ("Jordan", "الأردن"),
        ("Turkish", "تركي"),
        ("Jazz", "جاز"),
        ("News", "أخبار"),
        ("BBC", "BBC"),
        ("Rock", "روك")
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Search Bar
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)

                    TextField(
                        isArabic ? "ابحث في آلاف المحطات العالمية..." : "Search thousands of stations online...",
                        text: $query
                    )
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
                        Text(isArabic ? "بحث" : "Go")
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
                                Text(item.label(isArabic: isArabic))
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
            .navigationTitle(isArabic ? "بحث عبر الإنترنت" : "Online Search")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(isArabic ? "EN" : "عربي") {
                        onToggleLanguage()
                    }
                    .fontWeight(.semibold)
                }
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button(action: onOpenCarMode) {
                        Image(systemName: "car.fill")
                    }
                    .accessibilityLabel(isArabic ? "وضع القيادة" : "Car Mode")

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
                Text(isArabic ? "جارٍ البحث عبر الإنترنت..." : "Searching online stations...")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        } else if let errorMessage = searchService.errorMessage {
            ContentUnavailableView {
                Label(isArabic ? "خطأ في البحث" : "Search Failed", systemImage: "wifi.exclamationmark")
            } description: {
                Text(errorMessage)
            } actions: {
                Button(isArabic ? "إعادة المحاولة" : "Retry") {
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
                        Text(isArabic ? "اكتشف محطات من جميع أنحاء العالم" : "Discover Stations Worldwide")
                            .font(.headline)
                        Text(isArabic ? "ابحث بالاسم أو الدولة أو اللغة أو النوع، واحفظ المفضلة للوصول السريع في وضع القيادة وCarPlay." : "Search by name, country, language, or genre. Tap the heart to save any station to Favorites & CarPlay.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)

                    Text(isArabic ? "عمليات بحث مقترحة" : "Quick Searches")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 10)], spacing: 10) {
                        ForEach(suggestions, id: \.0) { en, ar in
                            Button {
                                query = en
                                scope = .all
                                runSearch()
                            } label: {
                                Text(isArabic ? ar : en)
                                    .font(.subheadline.weight(.medium))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    .foregroundStyle(.primary)
                            }
                        }
                    }
                }
                .padding()
                .padding(.bottom, player.currentStation != nil ? 76 : 16)
            }
        } else if searchService.results.isEmpty {
            ContentUnavailableView(
                isArabic ? "لا توجد نتائج" : "No Stations Found",
                systemImage: "radio",
                description: Text(isArabic ? "جرّب كلمة بحث أخرى أو غيّر نوع البحث." : "Try a different keyword or switch the search filter.")
            )
        } else {
            ScrollView {
                VStack(alignment: isArabic ? .trailing : .leading, spacing: 8) {
                    Text(isArabic ? "\(searchService.results.count) محطة" : "\(searchService.results.count) stations found")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 12)
                        .frame(maxWidth: .infinity, alignment: isArabic ? .trailing : .leading)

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
        let flagBadge = Text(station.flag)
            .font(.title2)
            .frame(width: 42, height: 42)
            .background(Color(.secondarySystemFill))
            .clipShape(RoundedRectangle(cornerRadius: 10))

        let textBlock = VStack(alignment: isArabic ? .trailing : .leading, spacing: 3) {
            Text(station.name)
                .font(.headline)
                .foregroundStyle(isCurrent ? Color.accentColor : .primary)
                .lineLimit(1)
                .multilineTextAlignment(isArabic ? .trailing : .leading)
            Text("\(station.country) · \(station.language) · \(station.genre)")
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .multilineTextAlignment(isArabic ? .trailing : .leading)
        }

        let favButton = Button {
            player.toggleFavorite(station)
        } label: {
            Image(systemName: player.isFavorite(station) ? "heart.fill" : "heart")
                .foregroundStyle(player.isFavorite(station) ? .red : .secondary)
        }
        .buttonStyle(.plain)

        let playIcon = Image(systemName: isCurrent && player.isPlaying ? "waveform" : "play.circle.fill")
            .font(.title2)
            .foregroundStyle(Color.accentColor)

        return HStack(spacing: 12) {
            if isArabic {
                playIcon
                favButton
                Spacer()
                textBlock
                flagBadge
            } else {
                flagBadge
                textBlock
                Spacer()
                favButton
                playIcon
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            player.play(station, in: searchService.results)
        }
    }

    private func runSearch() {
        searchService.search(query: query, scope: scope, isArabic: isArabic)
    }
}
