import CarPlay
import Combine
import UIKit

final class CarPlaySceneDelegate: UIResponder, CPTemplateApplicationSceneDelegate {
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
        self.interfaceController = interfaceController

        let nowPlaying = CPNowPlayingTemplate.shared
        nowPlaying.isUpNextButtonEnabled = false
        nowPlaying.isAlbumArtistButtonEnabled = false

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

        interfaceController.setRootTemplate(tabBar, animated: false, completion: nil)
        updateNowPlayingButtons()
        observePlayerState()
    }

    func templateApplicationScene(
        _ templateApplicationScene: CPTemplateApplicationScene,
        didDisconnectInterfaceController interfaceController: CPInterfaceController
    ) {
        cancellables.removeAll()
        self.interfaceController = nil
        self.tabBarTemplate = nil
        self.exclusiveTemplate = nil
        self.countriesTemplate = nil
        self.languagesTemplate = nil
        self.favoritesTemplate = nil
    }

    // MARK: - Reactive State Updates

    private func observePlayerState() {
        cancellables.removeAll()

        Publishers.CombineLatest3(player.$currentStation, player.$isPlaying, player.$favoriteIDs)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _, _, _ in
                self?.refreshTemplates()
                self?.updateNowPlayingButtons()
            }
            .store(in: &cancellables)
    }

    private func refreshTemplates() {
        exclusiveTemplate?.updateSections(makeExclusiveSections())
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
        let maxTotal = max(CPListTemplate.maximumItemCount, 12)
        let perCountry = max(1, maxTotal / max(1, StationCatalog.exclusiveCountries.count))

        return StationCatalog.exclusiveCountries.compactMap { country in
            let stations = StationCatalog.all.filter { $0.exclusive && $0.country == country }
            guard !stations.isEmpty else { return nil }
            let headerFlag = stations.first?.flag ?? ""
            let items = stations.prefix(perCountry).map { makeStationItem(for: $0, queue: stations) }
            return CPListSection(items: Array(items), header: "\(headerFlag) \(country)", sectionIndexTitle: nil)
        }
    }

    private func makeCountriesTemplate() -> CPListTemplate {
        let all = player.allAvailableStations
        let countries = Array(Set(all.map { $0.country })).sorted()
        let items = countries.prefix(CPListTemplate.maximumItemCount).map { country -> CPListItem in
            let stations = all.filter { $0.country == country }
            let flag = stations.first?.flag ?? "🌍"
            let item = CPListItem(
                text: "\(flag) \(country)",
                detailText: "\(stations.count) stations"
            )
            item.accessoryType = .disclosureIndicator
            item.handler = { [weak self] _, completion in
                self?.pushStationList(title: "\(flag) \(country)", stations: stations)
                completion()
            }
            return item
        }

        let section = CPListSection(items: Array(items))
        let template = CPListTemplate(title: "Countries", sections: [section])
        template.tabTitle = "Countries"
        template.tabImage = UIImage(systemName: "globe")
        return template
    }

    private func makeLanguagesTemplate() -> CPListTemplate {
        let all = player.allAvailableStations
        let languages = Array(Set(all.map { $0.language })).sorted()
        let items = languages.prefix(CPListTemplate.maximumItemCount).map { language -> CPListItem in
            let stations = all.filter { $0.language == language }
            let item = CPListItem(
                text: language,
                detailText: "\(stations.count) stations"
            )
            item.accessoryType = .disclosureIndicator
            item.handler = { [weak self] _, completion in
                self?.pushStationList(title: language, stations: stations)
                completion()
            }
            return item
        }

        let section = CPListSection(items: Array(items))
        let template = CPListTemplate(title: "Languages", sections: [section])
        template.tabTitle = "Languages"
        template.tabImage = UIImage(systemName: "character.bubble")
        return template
    }

    private func makeFavoritesTemplate() -> CPListTemplate {
        let template = CPListTemplate(title: "Favorites", sections: makeFavoritesSections())
        template.tabTitle = "Favorites"
        template.tabImage = UIImage(systemName: "heart.fill")
        return template
    }

    private func makeFavoritesSections() -> [CPListSection] {
        let favorites = player.favoriteStations
        if favorites.isEmpty {
            let emptyItem = CPListItem(
                text: "No Favorites Yet",
                detailText: "Tap the heart on a station to save it here."
            )
            emptyItem.isEnabled = false
            return [CPListSection(items: [emptyItem])]
        }
        let items = favorites.prefix(CPListTemplate.maximumItemCount).map {
            makeStationItem(for: $0, queue: favorites)
        }
        return [CPListSection(items: Array(items))]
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
        let item = CPListItem(
            text: "\(station.flag) \(station.name)",
            detailText: "\(station.country) · \(station.genre)"
        )
        item.isPlaying = (player.currentStation == station && player.isPlaying)
        item.playingIndicatorLocation = .trailing
        item.handler = { [weak self] _, completion in
            self?.player.play(station, in: queue)
            self?.pushNowPlaying()
            completion()
        }
        return item
    }
}
