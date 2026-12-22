import SwiftUI

struct ContentView: View {
    @EnvironmentObject var player: RadioPlayerManager
    @State private var isArabic = false
    @State private var selectedTab = 0
    @State private var searchText = ""
    @State private var onlineQuery = ""
    @State private var onlineScope: RadioSearchScope = .all
    @StateObject private var searchService = RadioSearchService()
    @State private var selectedExclusiveCountry = "ALL"
    @State private var selectedCountry = "ALL"
    @State private var selectedLanguage = "ALL"
    @State private var showHelpSheet = false
    @State private var showCarMode = false

    private var countries: [String] {
        Array(Set(StationCatalog.all.map { $0.country })).sorted()
    }

    private var languages: [String] {
        Array(Set(StationCatalog.all.map { $0.language })).sorted()
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            VStack(spacing: 0) {
                if let warning = player.backgroundAudioWarning {
                    HStack(spacing: 8) {
                        Image(systemName: "exclamationmark.triangle.fill")
                        Text(warning)
                            .font(.caption.weight(.semibold))
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.red)
                }

                TabView(selection: $selectedTab) {
                // 1. Exclusive Tab (Jordan, US, Turkey)
                NavigationStack {
                    stationListView(
                        stations: filteredExclusive,
                        filterItems: ["ALL"] + StationCatalog.exclusiveCountries,
                        selectedFilter: $selectedExclusiveCountry,
                        filterLabel: { item in
                            if item == "ALL" { return isArabic ? "كل الحصري" : "All Exclusive" }
                            let st = StationCatalog.all.first { $0.country == item }
                            return "\(st?.flag ?? "") \(st?.displayCountry(isArabic: isArabic) ?? item)"
                        }
                    )
                    .navigationTitle(isArabic ? "حصري (الأردن · أمريكا · تركيا)" : "Exclusive")
                    .searchable(text: $searchText, prompt: isArabic ? "ابحث في القائمة..." : "Filter stations...")
                    .toolbar { topToolbar }
                }
                .tabItem {
                    Label(isArabic ? "حصري" : "Exclusive", systemImage: "star.fill")
                }
                .tag(0)

                // 2. By Country Tab
                NavigationStack {
                    stationListView(
                        stations: filteredByCountry,
                        filterItems: ["ALL"] + countries,
                        selectedFilter: $selectedCountry,
                        filterLabel: { item in
                            if item == "ALL" { return isArabic ? "كل الدول" : "All Countries" }
                            let st = StationCatalog.all.first { $0.country == item }
                            return "\(st?.flag ?? "") \(st?.displayCountry(isArabic: isArabic) ?? item)"
                        }
                    )
                    .navigationTitle(isArabic ? "حسب الدولة" : "Countries")
                    .searchable(text: $searchText, prompt: isArabic ? "ابحث في القائمة..." : "Filter stations...")
                    .toolbar { topToolbar }
                }
                .tabItem {
                    Label(isArabic ? "الدول" : "Countries", systemImage: "globe")
                }
                .tag(1)

                // 3. By Language Tab
                NavigationStack {
                    stationListView(
                        stations: filteredByLanguage,
                        filterItems: ["ALL"] + languages,
                        selectedFilter: $selectedLanguage,
                        filterLabel: { item in
                            if item == "ALL" { return isArabic ? "كل اللغات" : "All Languages" }
                            let st = StationCatalog.all.first { $0.language == item }
                            return st?.displayLanguage(isArabic: isArabic) ?? item
                        }
                    )
                    .navigationTitle(isArabic ? "حسب اللغة" : "Languages")
                    .searchable(text: $searchText, prompt: isArabic ? "ابحث في القائمة..." : "Filter stations...")
                    .toolbar { topToolbar }
                }
                .tabItem {
                    Label(isArabic ? "اللغات" : "Languages", systemImage: "character.bubble")
                }
                .tag(2)

                // 4. Favorites Tab
                NavigationStack {
                    Group {
                        if favoriteStations.isEmpty {
                            ContentUnavailableView(
                                isArabic ? "لا توجد مفضلة" : "No Favorites",
                                systemImage: "heart",
                                description: Text(isArabic ? "اضغط على القلب لحفظ أي محطة." : "Tap the heart on any station to save it.")
                            )
                        } else {
                            ScrollView {
                                LazyVStack(spacing: 0) {
                                    ForEach(Array(favoriteStations.enumerated()), id: \.element.id) { index, station in
                                        stationRow(station, in: favoriteStations)
                                            .padding(.horizontal, 14)
                                            .padding(.vertical, 10)
                                        if index < favoriteStations.count - 1 {
                                            Divider()
                                                .padding(.horizontal, 14)
                                        }
                                    }
                                }
                                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .padding(.horizontal, 16)
                                .padding(.top, 8)
                                .padding(.bottom, player.currentStation != nil ? 90 : 20)
                            }
                            .background(Color(.systemGroupedBackground))
                        }
                    }
                    .navigationTitle(isArabic ? "المفضلة" : "Favorites")
                    .searchable(text: $searchText, prompt: isArabic ? "ابحث في المفضلة..." : "Filter favorites...")
                    .toolbar { topToolbar }
                }
                .tabItem {
                    Label(isArabic ? "المفضلة" : "Favorites", systemImage: "heart.fill")
                }
                .tag(3)

                // 5. Online Internet Search Tab
                OnlineSearchView(
                    searchService: searchService,
                    query: $onlineQuery,
                    scope: $onlineScope,
                    isArabic: isArabic,
                    onOpenCarMode: { showCarMode = true },
                    onOpenHelp: { showHelpSheet = true },
                    onToggleLanguage: { isArabic.toggle() }
                )
                .tabItem {
                    Label(isArabic ? "بحث" : "Search", systemImage: "magnifyingglass")
                }
                .tag(4)
            }
            .environment(\.layoutDirection, .leftToRight)
            .sheet(isPresented: $showHelpSheet) {
                HelpAndCreditsSheet()
            }
            .fullScreenCover(isPresented: $showCarMode) {
                CarModeView(isArabic: isArabic)
                    .environmentObject(player)
            }
            }

            // Mini Player Bar above Tab Bar
            if let station = player.currentStation {
                miniPlayerBar(for: station)
                    .padding(.horizontal, 12)
                    .padding(.bottom, 56)
            }
        }
    }

    @ToolbarContentBuilder
    private var topToolbar: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button(isArabic ? "EN" : "عربي") {
                isArabic.toggle()
            }
            .fontWeight(.semibold)
        }
        ToolbarItemGroup(placement: .topBarTrailing) {
            Button {
                showCarMode = true
            } label: {
                Image(systemName: "car.fill")
            }
            .accessibilityLabel(isArabic ? "وضع القيادة" : "Car Mode")

            Button {
                showHelpSheet = true
            } label: {
                Image(systemName: "questionmark.circle")
            }
        }
    }

    private func stationListView(
        stations: [RadioStation],
        filterItems: [String],
        selectedFilter: Binding<String>,
        filterLabel: @escaping (String) -> String
    ) -> some View {
        VStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(filterItems, id: \.self) { item in
                        let isSelected = selectedFilter.wrappedValue == item
                        Button {
                            selectedFilter.wrappedValue = item
                        } label: {
                            Text(filterLabel(item))
                                .font(.subheadline.weight(.medium))
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(isSelected ? Color.accentColor : Color(.secondarySystemBackground))
                                .foregroundStyle(isSelected ? .white : .primary)
                                .clipShape(Capsule())
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 10)
            }

            ScrollView {
                VStack(spacing: 14) {
                    if !stations.isEmpty {
                        LazyVStack(spacing: 0) {
                            ForEach(Array(stations.enumerated()), id: \.element.id) { index, station in
                                stationRow(station, in: stations)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 10)
                                if index < stations.count - 1 {
                                    Divider()
                                        .padding(.horizontal, 14)
                                }
                            }
                        }
                        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    } else {
                        Text(isArabic ? "لا توجد محطات مطابقة." : "No matching stations found.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 32)
                    }

                    if !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Button {
                            onlineQuery = searchText
                            onlineScope = .all
                            selectedTab = 4
                            searchService.search(query: searchText, scope: .all, isArabic: isArabic)
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "magnifyingglass.circle.fill")
                                    .font(.title3)
                                    .foregroundStyle(Color.accentColor)
                                VStack(alignment: isArabic ? .trailing : .leading, spacing: 2) {
                                    Text(isArabic ? "ابحث عبر الإنترنت عن \"\(searchText)\"" : "Search online for \"\(searchText)\"")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(.primary)
                                        .multilineTextAlignment(isArabic ? .trailing : .leading)
                                    Text(isArabic ? "استكشف آلاف المحطات العالمية" : "Find more stations from the internet")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.secondary)
                            }
                            .padding(14)
                            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, player.currentStation != nil ? 90 : 20)
            }
            .background(Color(.systemGroupedBackground))
        }
    }

    private func stationRow(_ station: RadioStation, in queue: [RadioStation]? = nil) -> some View {
        let isCurrent = player.currentStation == station
        let flagBadge = Text(station.flag)
            .font(.title2)
            .frame(width: 42, height: 42)
            .background(Color(.secondarySystemFill))
            .clipShape(RoundedRectangle(cornerRadius: 10))

        let textBlock = VStack(alignment: isArabic ? .trailing : .leading, spacing: 3) {
            Text(station.displayName(isArabic: isArabic))
                .font(.headline)
                .foregroundStyle(isCurrent ? Color.accentColor : .primary)
                .multilineTextAlignment(isArabic ? .trailing : .leading)
            Text("\(station.displayCountry(isArabic: isArabic)) · \(station.displayLanguage(isArabic: isArabic)) · \(station.genre)")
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
            player.play(station, in: queue)
        }
    }

    private func miniPlayerBar(for station: RadioStation) -> some View {
        HStack(spacing: 12) {
            Text(station.flag)
                .font(.title3)

            VStack(alignment: .leading, spacing: 2) {
                Text(station.displayName(isArabic: isArabic))
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                Text(player.isPlaying ? (isArabic ? "بث مباشر" : "LIVE") : player.statusMessage)
                    .font(.caption2)
                    .foregroundStyle(player.isPlaying ? .red : .secondary)
            }

            Spacer()

            Menu {
                Button(isArabic ? "إيقاف المؤقت" : "Timer Off") { player.setSleepTimer(minutes: 0) }
                Button("15 min") { player.setSleepTimer(minutes: 15) }
                Button("30 min") { player.setSleepTimer(minutes: 30) }
                Button("60 min") { player.setSleepTimer(minutes: 60) }
            } label: {
                Image(systemName: player.sleepTimerMinutes > 0 ? "moon.zzz.fill" : "moon.zzz")
                    .foregroundStyle(player.sleepTimerMinutes > 0 ? Color.accentColor : .secondary)
            }

            Button {
                player.togglePlayPause()
            } label: {
                Image(systemName: player.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                    .font(.title)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: .black.opacity(0.12), radius: 8, y: 3)
    }

    private func matchesSearch(_ station: RadioStation) -> Bool {
        guard !searchText.isEmpty else { return true }
        let q = searchText.lowercased()
        return station.name.lowercased().contains(q)
            || station.nameAr.contains(q)
            || station.country.lowercased().contains(q)
            || station.genre.lowercased().contains(q)
    }

    private var filteredExclusive: [RadioStation] {
        StationCatalog.all.filter {
            $0.exclusive
                && (selectedExclusiveCountry == "ALL" || $0.country == selectedExclusiveCountry)
                && matchesSearch($0)
        }
    }

    private var filteredByCountry: [RadioStation] {
        StationCatalog.all.filter {
            (selectedCountry == "ALL" || $0.country == selectedCountry)
                && matchesSearch($0)
        }
    }

    private var filteredByLanguage: [RadioStation] {
        StationCatalog.all.filter {
            (selectedLanguage == "ALL" || $0.language == selectedLanguage)
                && matchesSearch($0)
        }
    }

    private var favoriteStations: [RadioStation] {
        player.favoriteStations.filter { matchesSearch($0) }
    }
}

struct HelpAndCreditsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var player = RadioPlayerManager.shared

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    helpCard(title: "English · Help", isRTL: false) {
                        Text("• Exclusive Lists: Tune in to curated stations from Jordan 🇯🇴, United States 🇺🇸, and Turkey 🇹🇷.")
                        Divider()
                        Text("• Browse: Switch tabs to explore by Country, Language, or your saved Favorites.")
                        Divider()
                        Text("• Online Search: Use the Search tab to find thousands of live stations from the internet by name, country, language, or genre, and save them to Favorites & CarPlay.")
                        Divider()
                        Text("• Background Audio: Keeps playing when you lock your iPhone, with Lock Screen controls and Sleep Timer.")
                    }

                    helpCard(title: "English · Credits", isRTL: false) {
                        Text("Created & curated for Osama Alkam.\nWaveTune Radio Osa for iPhone.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }

                    helpCard(title: "العربية · المساعدة", isRTL: true) {
                        Text("• القائمة الحصرية: استمع لمحطات مختارة من الأردن 🇯🇴 والولايات المتحدة 🇺🇸 وتركيا 🇹🇷.")
                        Divider()
                        Text("• التصفح: تنقّل بين التبويبات للتصفح حسب الدولة أو اللغة أو المفضلة.")
                        Divider()
                        Text("• البحث عبر الإنترنت: استخدم تبويب البحث للعثور على آلاف المحطات العالمية بالاسم أو الدولة أو اللغة أو النوع، وحفظها في المفضلة وCarPlay.")
                        Divider()
                        Text("• التشغيل في الخلفية: يستمر البث عند قفل شاشة الآيفون مع التحكم من شاشة القفل ومؤقت النوم.")
                    }

                    helpCard(title: "العربية · الحقوق والاعتمادات", isRTL: true) {
                        Text("تم التصميم والإعداد بواسطة أسامة علقم (Osama Alkam).\nتطبيق راديو ويف تيون Osa للآيفون.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }

                    helpCard(title: "Background Audio Status", isRTL: false) {
                        HStack {
                            Text("UIBackgroundModes: audio")
                            Spacer()
                            Text(player.backgroundAudioModeEnabled ? "Enabled ✅" : "MISSING ❌")
                                .foregroundStyle(player.backgroundAudioModeEnabled ? .green : .red)
                                .fontWeight(.semibold)
                        }
                        Divider()
                        HStack {
                            Text("Audio Category")
                            Spacer()
                            Text(player.currentAudioCategory)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        if let error = player.audioDiagnosticMessage {
                            Divider()
                            Text(error)
                                .font(.caption)
                                .foregroundStyle(.red)
                        }
                    }
                }
                .padding(16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Help & Credits")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func helpCard<Content: View>(title: String, isRTL: Bool, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: isRTL ? .trailing : .leading, spacing: 6) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 12)
                .frame(maxWidth: .infinity, alignment: isRTL ? .trailing : .leading)

            VStack(alignment: isRTL ? .trailing : .leading, spacing: 10) {
                content()
            }
            .font(.subheadline)
            .multilineTextAlignment(isRTL ? .trailing : .leading)
            .frame(maxWidth: .infinity, alignment: isRTL ? .trailing : .leading)
            .padding(14)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }
}
