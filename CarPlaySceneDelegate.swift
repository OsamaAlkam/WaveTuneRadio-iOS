import CarPlay
import Combine
import UIKit

final class CarPlaySceneDelegate: UIResponder, CPTemplateApplicationSceneDelegate, CPNowPlayingTemplateObserver {
    private var interfaceController: CPInterfaceController?
    private let player = RadioPlayerManager.shared
    private var cancellables = Set<AnyCancellable>()

    private var exclusiveTemplate: CPListTemplate?
    private var countriesTemplate: CPListTemplate?
    private var languagesTemplate: CPListTemplate?
    private var favoritesTemplate: CPListTemplate?
    private var tabBarTemplate: CPTabBarTemplate?

    // MARK: - CPTemplateApplicationSceneDelegate

    func templateApplicationScene(
        _ templateApplicationScene: CPTemplateApplicationScene,
        didConnect interfaceController: CPInterfaceController
    ) {
        print("[WaveTune CarPlay] Scene connected")
        self.interfaceController = interfaceController

        let nowPlaying = CPNowPlayingTemplate.shared
        nowPlaying.isUpNextButtonEnabled = true
        nowPlaying.upNextTitle = "Stations"
        nowPlaying.isAlbumArtistButtonEnabled = false
        nowPlaying.add(self)

        let exclusive = makeExclusiveTemplate()
        let countries = makeCountriesTemplate()
        let languages = makeLanguagesTemplate()
        let favorites = makeFavoritesTemplate()

        self.exclusiveTemplate = exclusive
        self.countriesTemplate = countries
        self.languagesTemplate = languages
        self.favoritesTemplate = favorites

        let tabBar = CPTabBarTemplate(templates: [exclusive, countries, languages, favorites])
        self.tabBarTemplate = tabBar

        interfaceController.setRootTemplate(tabBar, animated: false) { success, error in
            if let error = error {
                print("[WaveTune CarPlay] Failed to set root template: \(error.localizedDescription)")
            } else {
                print("[WaveTune CarPlay] Root template set: \(success)")
            }
        }

        updateNowPlayingButtons()
        observePlayerState()
    }

    func templateApplicationScene(
        _ templateApplicationScene: CPTemplateApplicationScene,
        didDisconnectInterfaceController interfaceController: CPInterfaceController
    ) {
        print("[WaveTune CarPlay] Scene disconnected")
        CPNowPlayingTemplate.shared.remove(self)
        cancellables.removeAll()
        self.interfaceController = nil
        self.tabBarTemplate = nil
        self.exclusiveTemplate = nil
        self.countriesTemplate = nil
        self.languagesTemplate = nil
        self.favoritesTemplate = nil
    }

    // MARK: - CPNowPlayingTemplateObserver

    func nowPlayingTemplateUpNextButtonTapped(_ nowPlayingTemplate: CPNowPlayingTemplate) {
        let queue = player.activeQueue
        guard !queue.isEmpty else { return }
        pushStationList(title: "Station Queue", stations: queue)
    }

    // MARK: - Reactive State Updates

    private func observePlayerState() {
        cancellables.removeAll()

        let triggers: [AnyPublisher<Void, Never>] = [
            player.$currentStation.map { _ in () }.eraseToAnyPublisher(),
            player.$isPlaying.map { _ in () }.eraseToAnyPublisher(),
            player.$favoriteIDs.map { _ in () }.eraseToAnyPublisher(),
            player.$customStations.map { _ in () }.eraseToAnyPublisher(),
            player.$savedStations.map { _ in () }.eraseToAnyPublisher()
        ]

        Publishers.MergeMany(triggers)
            .debounce(for: .milliseconds(80), scheduler: DispatchQueue.main)
            .sink { [weak self] in
                self?.refreshTemplates()
                self?.updateNowPlayingButtons()
            }
            .store(in: &cancellables)
    }

    private func refreshTemplates() {
        exclusiveTemplate?.updateSections(makeExclusiveSections())
        countriesTemplate?.updateSections(makeCountriesSections())
        languagesTemplate?.updateSections(makeLanguagesSections())
        favoritesTemplate?.updateSections(makeFavoritesSections())
    }

    private func updateNowPlayingButtons() {
        guard let station = player.currentStation else {
            CPNowPlayingTemplate.shared.updateNowPlayingButtons([])
            return
        }
        let isFav = player.isFavorite(station)
        let image = UIImage(systemName: isFav ? "heart.fill" : "heart") ?? UIImage()
        let favButton = CPNowPlayingImageButton(image: image) { [weak self] _ in
            guard let self = self, let current = self.player.currentStation else { return }
            self.player.toggleFavorite(current)
        }
        CPNowPlayingTemplate.shared.updateNowPlayingButtons([favButton])
    }

    private func pushNowPlaying() {
        guard let interfaceController = interfaceController else { return }
        if interfaceController.topTemplate === CPNowPlayingTemplate.shared {
            return
        }
        interfaceController.pushTemplate(CPNowPlayingTemplate.shared, animated: true, completion: nil)
    }

    // MARK: - Tab Builders

    private func makeExclusiveTemplate() -> CPListTemplate {
        let template = CPListTemplate(title: "Exclusive", sections: makeExclusiveSections())
        template.tabTitle = "Exclusive"
        template.tabImage = UIImage(systemName: "star.fill")
        return template
    }

    private func makeExclusiveSections() -> [CPListSection] {
        let countries = Array(StationCatalog.exclusiveCountries.prefix(max(1, CPListTemplate.maximumSectionCount)))
        let maxTotal = max(CPListTemplate.maximumItemCount, countries.count)
        let perCountryBudget = max(2, maxTotal / max(1, countries.count))
        var remainingBudget = maxTotal

        return countries.compactMap { country in
            guard remainingBudget > 0 else { return nil }
            let stations = StationCatalog.all.filter { $0.exclusive && $0.country == country }
            guard !stations.isEmpty else { return nil }

            let headerFlag = stations.first?.flag ?? ""
            let countryBudget = min(perCountryBudget, remainingBudget)
            var items: [CPListItem] = []

            if stations.count <= countryBudget {
                items = stations.map { makeStationItem(for: $0, queue: stations) }
            } else {
                let inlineCount = max(1, countryBudget - 1)
                items = stations.prefix(inlineCount).map { makeStationItem(for: $0, queue: stations) }
                let moreItem = CPListItem(
                    text: "All \(country) Stations",
                    detailText: "\(stations.count) stations",
                    image: UIImage(systemName: "list.bullet")
                )
                moreItem.accessoryType = .disclosureIndicator
                moreItem.handler = { [weak self] _, completion in
                    self?.pushStationList(title: "\(headerFlag) \(country)", stations: stations)
                    completion()
                }
                items.append(moreItem)
            }

            remainingBudget -= items.count
            return CPListSection(items: items, header: "\(headerFlag) \(country)", sectionIndexTitle: nil)
        }
    }

    private func makeCountriesTemplate() -> CPListTemplate {
        let template = CPListTemplate(title: "Countries", sections: makeCountriesSections())
        template.tabTitle = "Countries"
        template.tabImage = UIImage(systemName: "globe")
        return template
    }

    private func makeCountriesSections() -> [CPListSection] {
        let all = player.allAvailableStations
        let countries = Array(Set(all.map { $0.country })).sorted()
        let items = countries.prefix(CPListTemplate.maximumItemCount).map { country -> CPListItem in
            let stations = all.filter { $0.country == country }
            let flag = stations.first?.flag ?? "🌍"
            let item = CPListItem(
                text: "\(flag) \(country)",
                detailText: "\(stations.count) station\(stations.count == 1 ? "" : "s")"
            )
            item.accessoryType = .disclosureIndicator
            item.handler = { [weak self] _, completion in
                self?.pushStationList(title: "\(flag) \(country)", stations: stations)
                completion()
            }
            return item
        }
        return [CPListSection(items: Array(items))]
    }

    private func makeLanguagesTemplate() -> CPListTemplate {
        let template = CPListTemplate(title: "Languages", sections: makeLanguagesSections())
        template.tabTitle = "Languages"
        template.tabImage = UIImage(systemName: "character.bubble")
        return template
    }

    private func makeLanguagesSections() -> [CPListSection] {
        let all = player.allAvailableStations
        let languages = Array(Set(all.map { $0.language })).sorted()
        let items = languages.prefix(CPListTemplate.maximumItemCount).map { language -> CPListItem in
            let stations = all.filter { $0.language == language }
            let item = CPListItem(
                text: language,
                detailText: "\(stations.count) station\(stations.count == 1 ? "" : "s")"
            )
            item.accessoryType = .disclosureIndicator
            item.handler = { [weak self] _, completion in
                self?.pushStationList(title: language, stations: stations)
                completion()
            }
            return item
        }
        return [CPListSection(items: Array(items))]
    }

    private func makeFavoritesTemplate() -> CPListTemplate {
        let template = CPListTemplate(title: "Favorites", sections: makeFavoritesSections())
        template.tabTitle = "Favorites"
        template.tabImage = UIImage(systemName: "heart.fill")
        template.emptyViewTitleVariants = ["No Favorites Yet"]
        template.emptyViewSubtitleVariants = ["Tap the heart on a station or add a URL on iPhone."]
        return template
    }

    private func makeFavoritesSections() -> [CPListSection] {
        let favorites = player.favoriteStations
        let customs = player.customStations
        let maxItems = max(CPListTemplate.maximumItemCount, 1)
        var sections: [CPListSection] = []
        var remaining = maxItems

        if !favorites.isEmpty && remaining > 0 {
            let slice = Array(favorites.prefix(remaining))
            let items = slice.map { makeStationItem(for: $0, queue: favorites) }
            sections.append(CPListSection(items: items, header: "Saved Favorites", sectionIndexTitle: nil))
            remaining -= items.count
        }

        if !customs.isEmpty && remaining > 0 && sections.count < max(1, CPListTemplate.maximumSectionCount) {
            let favIDs = Set(favorites.map { $0.id })
            let extraCustoms = customs.filter { !favIDs.contains($0.id) }
            if !extraCustoms.isEmpty {
                let slice = Array(extraCustoms.prefix(remaining))
                let items = slice.map { makeStationItem(for: $0, queue: customs) }
                sections.append(CPListSection(items: items, header: "My Custom Stations", sectionIndexTitle: nil))
            }
        }

        return sections
    }

    // MARK: - Drill-down Helpers

    private func pushStationList(title: String, stations: [RadioStation]) {
        guard let interfaceController = interfaceController else { return }
        let items = stations.prefix(CPListTemplate.maximumItemCount).map {
            makeStationItem(for: $0, queue: stations)
        }
        let template = CPListTemplate(title: title, sections: [CPListSection(items: Array(items))])
        interfaceController.pushTemplate(template, animated: true, completion: nil)
    }

    private func makeStationItem(for station: RadioStation, queue: [RadioStation]) -> CPListItem {
        let isActive = (player.currentStation == station && player.isPlaying)
        let iconName = isActive ? "waveform" : "dot.radiowaves.left.and.right"
        let item = CPListItem(
            text: "\(station.flag) \(station.name)",
            detailText: "\(station.country) · \(station.genre)",
            image: UIImage(systemName: iconName)
        )
        item.isPlaying = isActive
        item.playingIndicatorLocation = .trailing
        item.handler = { [weak self] _, completion in
            DispatchQueue.main.async {
                self?.player.play(station, in: queue)
                self?.pushNowPlaying()
                completion()
            }
        }
        return item
    }
}
