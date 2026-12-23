import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @EnvironmentObject var player: RadioPlayerManager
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
    @State private var showAddStation = false
    @State private var webcamStation: RadioStation?
    @State private var showExporter = false
    @State private var showImporter = false
    @State private var backupDocument: FavoritesBackupDocument?
    @State private var backupAlertTitle = ""
    @State private var backupAlertMessage = ""
    @State private var showBackupAlert = false

    private var countries: [String] {
        Array(Set(player.allAvailableStations.map { $0.country })).sorted()
    }

    private var languages: [String] {
        Array(Set(player.allAvailableStations.map { $0.language })).sorted()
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
                                if item == "ALL" { return "All Exclusive" }
                                let st = StationCatalog.all.first { $0.country == item }
                                return "\(st?.flag ?? "") \(item)"
                            }
                        )
                        .navigationTitle("Exclusive")
                        .searchable(text: $searchText, prompt: "Filter stations...")
                        .toolbar { topToolbar }
                    }
                    .tabItem {
                        Label("Exclusive", systemImage: "star.fill")
                    }
                    .tag(0)

                    // 2. By Country Tab
                    NavigationStack {
                        stationListView(
                            stations: filteredByCountry,
                            filterItems: ["ALL"] + countries,
                            selectedFilter: $selectedCountry,
                            filterLabel: { item in
                                if item == "ALL" { return "All Countries" }
                                let st = StationCatalog.all.first { $0.country == item }
                                return "\(st?.flag ?? "") \(item)"
                            }
                        )
                        .navigationTitle("Countries")
                        .searchable(text: $searchText, prompt: "Filter stations...")
                        .toolbar { topToolbar }
                    }
                    .tabItem {
                        Label("Countries", systemImage: "globe")
                    }
                    .tag(1)

                    // 3. By Language Tab
                    NavigationStack {
                        stationListView(
                            stations: filteredByLanguage,
                            filterItems: ["ALL"] + languages,
                            selectedFilter: $selectedLanguage,
                            filterLabel: { item in
                                item == "ALL" ? "All Languages" : item
                            }
                        )
                        .navigationTitle("Languages")
                        .searchable(text: $searchText, prompt: "Filter stations...")
                        .toolbar { topToolbar }
                    }
                    .tabItem {
                        Label("Languages", systemImage: "character.bubble")
                    }
                    .tag(2)

                    // 4. Favorites Tab
                    NavigationStack {
                        Group {
                            if favoriteStations.isEmpty && customStationsFiltered.isEmpty {
                                ContentUnavailableView {
                                    Label("No Favorites", systemImage: "heart")
                                } description: {
                                    Text("Tap the heart on any station or add your own radio stream URL.")
                                } actions: {
                                    Button {
                                        showAddStation = true
                                    } label: {
                                        Label("Add Station by URL", systemImage: "plus.circle.fill")
                                    }
                                    .buttonStyle(.borderedProminent)

                                    Button {
                                        showImporter = true
                                    } label: {
                                        Label("Import from Google Drive", systemImage: "icloud.and.arrow.down")
                                    }
                                    .buttonStyle(.bordered)
                                }
                            } else {
                                ScrollView {
                                    VStack(alignment: .leading, spacing: 16) {
                                        if !customStationsFiltered.isEmpty {
                                            VStack(alignment: .leading, spacing: 6) {
                                                Text("My Custom Stations")
                                                    .font(.caption.weight(.semibold))
                                                    .foregroundStyle(.secondary)
                                                    .padding(.horizontal, 12)

                                                LazyVStack(spacing: 0) {
                                                    ForEach(Array(customStationsFiltered.enumerated()), id: \.element.id) { index, station in
                                                        stationRow(station, in: customStationsFiltered, allowDelete: true)
                                                            .padding(.horizontal, 14)
                                                            .padding(.vertical, 10)
                                                        if index < customStationsFiltered.count - 1 {
                                                            Divider()
                                                                .padding(.horizontal, 14)
                                                        }
                                                    }
                                                }
                                                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                            }
                                        }

                                        if !favoriteStations.isEmpty {
                                            VStack(alignment: .leading, spacing: 6) {
                                                if !customStationsFiltered.isEmpty {
                                                    Text("Favorites")
                                                        .font(.caption.weight(.semibold))
                                                        .foregroundStyle(.secondary)
                                                        .padding(.horizontal, 12)
                                                }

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
                                            }
                                        }

                                        Button {
                                            showAddStation = true
                                        } label: {
                                            HStack(spacing: 10) {
                                                Image(systemName: "plus.circle.fill")
                                                    .font(.title3)
                                                    .foregroundStyle(Color.accentColor)
                                                Text("Add Station by URL")
                                                    .font(.subheadline.weight(.semibold))
                                                    .foregroundStyle(.primary)
                                                Spacer()
                                                Image(systemName: "chevron.right")
                                                    .font(.caption.weight(.semibold))
                                                    .foregroundStyle(.secondary)
                                            }
                                            .padding(14)
                                            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                        }

                                        googleDriveBackupCard
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.top, 8)
                                    .padding(.bottom, player.currentStation != nil ? 90 : 20)
                                }
                                .background(Color(.systemGroupedBackground))
                            }
                        }
                        .navigationTitle("Favorites")
                        .searchable(text: $searchText, prompt: "Filter favorites...")
                        .toolbar { topToolbar }
                    }
                    .tabItem {
                        Label("Favorites", systemImage: "heart.fill")
                    }
                    .tag(3)

                    // 5. Online Internet Search Tab
                    OnlineSearchView(
                        searchService: searchService,
                        query: $onlineQuery,
                        scope: $onlineScope,
                        onGoHome: goHome,
                        onOpenCarMode: { showCarMode = true },
                        onOpenHelp: { showHelpSheet = true },
                        onOpenWebcam: { station in webcamStation = station },
                        onAddStation: { showAddStation = true }
                    )
                    .tabItem {
                        Label("Search", systemImage: "magnifyingglass")
                    }
                    .tag(4)
                }
                .environment(\.layoutDirection, .leftToRight)
                .sheet(isPresented: $showHelpSheet) {
                    HelpAndCreditsSheet(onGoHome: goHome)
                }
                .sheet(isPresented: $showAddStation) {
                    AddStationSheet(onGoHome: goHome)
                }
                .sheet(item: $webcamStation) { station in
                    StudioCamSheet(station: station, onGoHome: goHome)
                }
                .fullScreenCover(isPresented: $showCarMode) {
                    CarModeView(onGoHome: goHome)
                        .environmentObject(player)
                }
                .fileExporter(
                    isPresented: $showExporter,
                    document: backupDocument,
                    contentType: .json,
                    defaultFilename: "WaveTuneRadioOsa_Favorites"
                ) { result in
                    switch result {
                    case .success:
                        backupAlertTitle = "Export Complete"
                        backupAlertMessage = "Your favorites and custom stations were saved. Select Google Drive in the Files picker to store them in the cloud."
                    case .failure(let error):
                        backupAlertTitle = "Export Failed"
                        backupAlertMessage = error.localizedDescription
                    }
                    showBackupAlert = true
                }
                .fileImporter(
                    isPresented: $showImporter,
                    allowedContentTypes: [.json],
                    allowsMultipleSelection: false
                ) { result in
                    switch result {
                    case .success(let urls):
                        guard let url = urls.first else { return }
                        switch player.importBackup(from: url) {
                        case .success(let stats):
                            backupAlertTitle = "Import Complete"
                            backupAlertMessage = "Added \(stats.favoritesAdded) favorite(s) and \(stats.customAdded) custom station(s)."
                        case .failure(let error):
                            backupAlertTitle = "Import Failed"
                            backupAlertMessage = error.localizedDescription
                        }
                    case .failure(let error):
                        backupAlertTitle = "Import Failed"
                        backupAlertMessage = error.localizedDescription
                    }
                    showBackupAlert = true
                }
                .alert(backupAlertTitle, isPresented: $showBackupAlert) {
                    Button("OK", role: .cancel) {}
                } message: {
                    Text(backupAlertMessage)
                }
            }

            // Mini Player Bar above Tab Bar
            if let station = player.currentStation {
                miniPlayerBar(for: station)
                    .padding(.horizontal, 12)
                    .padding(.bottom, 56)
            }
        }
        .environment(\.layoutDirection, .leftToRight)
    }

    private func goHome() {
        selectedTab = 0
        selectedExclusiveCountry = "ALL"
        searchText = ""
    }

    @ToolbarContentBuilder
    private var topToolbar: some ToolbarContent {
        ToolbarItemGroup(placement: .topBarLeading) {
            Button(action: goHome) {
                Image(systemName: "house.fill")
            }
            .accessibilityLabel("Home")

            Button {
                showAddStation = true
            } label: {
                Image(systemName: "plus")
            }
            .accessibilityLabel("Add Station by URL")
        }
        ToolbarItemGroup(placement: .topBarTrailing) {
            Button {
                showCarMode = true
            } label: {
                Image(systemName: "car.fill")
            }
            .accessibilityLabel("Car Mode")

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
                        Text("No matching stations found.")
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
                            searchService.search(query: searchText, scope: .all)
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "magnifyingglass.circle.fill")
                                    .font(.title3)
                                    .foregroundStyle(Color.accentColor)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Search online for \"\(searchText)\"")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(.primary)
                                    Text("Find more stations from the internet")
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

    private func stationRow(_ station: RadioStation, in queue: [RadioStation]? = nil, allowDelete: Bool = false) -> some View {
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

            if allowDelete {
                Button {
                    player.removeCustomStation(station)
                } label: {
                    Image(systemName: "trash")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Delete Custom Station")
            }

            if station.hasWebcam {
                Button {
                    webcamStation = station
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
            player.play(station, in: queue)
        }
    }

    private func miniPlayerBar(for station: RadioStation) -> some View {
        HStack(spacing: 12) {
            Text(station.flag)
                .font(.title3)

            VStack(alignment: .leading, spacing: 2) {
                Text(station.name)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                Text(player.isPlaying ? "LIVE" : player.statusMessage)
                    .font(.caption2)
                    .foregroundStyle(player.isPlaying ? .red : .secondary)
            }

            Spacer()

            if station.hasWebcam {
                Button {
                    webcamStation = station
                } label: {
                    Image(systemName: station.isDirectVideoWebcam ? "video.fill" : "video")
                        .foregroundStyle(Color.accentColor)
                }
                .accessibilityLabel("Watch Live Camera")
            }

            Menu {
                Button("Timer Off") { player.setSleepTimer(minutes: 0) }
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

    private var googleDriveBackupCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Google Drive Backup & Restore")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 12)

            VStack(spacing: 10) {
                HStack(spacing: 10) {
                    Button {
                        backupDocument = player.makeBackupDocument()
                        showExporter = true
                    } label: {
                        Label("Export", systemImage: "arrow.up.doc.fill")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(Color.accentColor)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }

                    Button {
                        showImporter = true
                    } label: {
                        Label("Import", systemImage: "arrow.down.doc.fill")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(Color(.tertiarySystemFill))
                            .foregroundStyle(.primary)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                }

                Text("Choose Google Drive in the Files picker to save or load WaveTuneRadioOsa_Favorites.json (enable Google Drive under Browse → ••• → Edit if needed).")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(14)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private func matchesSearch(_ station: RadioStation) -> Bool {
        guard !searchText.isEmpty else { return true }
        let q = searchText.lowercased()
        return station.name.lowercased().contains(q)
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
        player.allAvailableStations.filter {
            (selectedCountry == "ALL" || $0.country == selectedCountry)
                && matchesSearch($0)
        }
    }

    private var filteredByLanguage: [RadioStation] {
        player.allAvailableStations.filter {
            (selectedLanguage == "ALL" || $0.language == selectedLanguage)
                && matchesSearch($0)
        }
    }

    private var customStationsFiltered: [RadioStation] {
        player.customStations.filter { matchesSearch($0) }
    }

    private var favoriteStations: [RadioStation] {
        player.favoriteStations.filter { matchesSearch($0) }
    }
}

struct HelpAndCreditsSheet: View {
    var onGoHome: (() -> Void)? = nil
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var player = RadioPlayerManager.shared

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    helpCard(title: "Help", isRTL: false) {
                        Text("• Exclusive Lists: Tune in to curated stations from Jordan 🇯🇴, United States 🇺🇸, and Turkey 🇹🇷.")
                        Divider()
                        Text("• Browse: Switch tabs to explore by Country, Language, or your saved Favorites.")
                        Divider()
                        Text("• Add by URL: Tap the + button at the top to add your own MP3, AAC, HLS (.m3u8), Icecast, or Shoutcast stream URL (with optional studio camera URL).")
                        Divider()
                        Text("• Google Drive Backup: In Favorites, use Export / Import to save or restore your favorites and custom stations as JSON via Google Drive (in the Files picker).")
                        Divider()
                        Text("• Online Search: Use the Search tab to find thousands of live stations from the internet by name, country, language, or genre, and save them to Favorites & CarPlay.")
                        Divider()
                        Text("• Live Web Camera: Stations with a live video/studio cam show a camera icon. Tap it to watch in the Studio Cam view (disabled in Car Mode & CarPlay for safety).")
                        Divider()
                        Text("• Background Audio: Keeps playing when you lock your iPhone, with Lock Screen controls and Sleep Timer.")
                    }

                    helpCard(title: "Google Drive Backup Steps", isRTL: false) {
                        Text("1. Install the Google Drive app on your iPhone and sign in.")
                        Divider()
                        Text("2. In the Files picker (when exporting or importing), tap Browse → ••• → Edit and toggle Google Drive on (one-time setup).")
                        Divider()
                        Text("3. In WaveTune Radio Osa → Favorites:")
                        Text("• Tap Export to save WaveTuneRadioOsa_Favorites.json to Google Drive.")
                            .padding(.leading, 12)
                        Text("• Tap Import to select the file from Google Drive and merge it into your favorites and custom stations.")
                            .padding(.leading, 12)
                    }

                    helpCard(title: "Credits", isRTL: false) {
                        Text("Created & curated for Osama Alkam.\nWaveTune Radio Osa for iPhone.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }

                    helpCard(title: "العربية · المساعدة", isRTL: true) {
                        Text("• القائمة الحصرية: استمع لمحطات مختارة من الأردن 🇯🇴 والولايات المتحدة 🇺🇸 وتركيا 🇹🇷.")
                        Divider()
                        Text("• التصفح: تنقّل بين التبويبات للتصفح حسب الدولة أو اللغة أو المفضلة.")
                        Divider()
                        Text("• إضافة محطة عبر الرابط: اضغط على زر + في الأعلى لإضافة أي رابط بث مباشر (MP3 / AAC / HLS .m3u8) مع خيار رابط كاميرا الاستوديو.")
                        Divider()
                        Text("• النسخ الاحتياطي عبر Google Drive: من تبويب المفضلة، استخدم تصدير / استيراد لحفظ قائمة المفضلة والمحطات المخصصة أو استرجاعها عبر Google Drive من تطبيق الملفات.")
                        Divider()
                        Text("• البحث عبر الإنترنت: استخدم تبويب البحث للعثور على آلاف المحطات العالمية بالاسم أو الدولة أو اللغة أو النوع، وحفظها في المفضلة وCarPlay.")
                        Divider()
                        Text("• كاميرا الاستوديو المباشرة: المحطات التي يتوفر لها بث مرئي أو صفحة استوديو مباشرة يظهر بجانبها رمز الكاميرا للمشاهدة مباشرة (غير مفعّلة في وضع القيادة وCarPlay للسلامة).")
                        Divider()
                        Text("• التشغيل في الخلفية: يستمر البث عند قفل شاشة الآيفون مع التحكم من شاشة القفل ومؤقت النوم.")
                    }

                    helpCard(title: "العربية · خطوات النسخ الاحتياطي عبر Google Drive", isRTL: true) {
                        Text("١. ثبّت تطبيق Google Drive على الآيفون وسجّل الدخول.")
                        Divider()
                        Text("٢. في نافذة الملفات (عند التصدير أو الاستيراد)، اضغط تصفح ← ••• ← تحرير وفعّل Google Drive (خطوة لمرة واحدة).")
                        Divider()
                        Text("٣. داخل تطبيق راديو ويف تيون Osa ← المفضلة:")
                        Text("• اضغط Export (تصدير) لحفظ ملف WaveTuneRadioOsa_Favorites.json في Google Drive.")
                            .padding(.trailing, 12)
                        Text("• اضغط Import (استيراد) لاختيار الملف من Google Drive ودمجه مع المفضلة والمحطات المخصصة.")
                            .padding(.trailing, 12)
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
                    Button("Done") { dismiss() }
                }
            }
        }
        .environment(\.layoutDirection, .leftToRight)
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
