import Foundation

enum RadioSearchScope: String, CaseIterable, Identifiable {
    case all
    case name
    case country
    case language

    var id: String { rawValue }

    var label: String {
        switch self {
        case .all: return "All"
        case .name: return "Name"
        case .country: return "Country"
        case .language: return "Language"
        }
    }
}

private struct RadioBrowserDTO: Decodable {
    let stationuuid: String
    let name: String
    let country: String?
    let countrycode: String?
    let state: String?
    let language: String?
    let tags: String?
    let url_resolved: String?
    let url: String?
    let homepage: String?
    let bitrate: Int?
    let codec: String?
}

@MainActor
final class RadioSearchService: ObservableObject {
    @Published var results: [RadioStation] = []
    @Published var isSearching: Bool = false
    @Published var errorMessage: String?
    @Published var hasSearched: Bool = false

    private let mirrors = [
        "https://all.api.radio-browser.info",
        "https://de1.api.radio-browser.info",
        "https://at1.api.radio-browser.info"
    ]

    private var activeTask: Task<Void, Never>?

    func clear() {
        activeTask?.cancel()
        results = []
        isSearching = false
        errorMessage = nil
        hasSearched = false
    }

    func search(query: String, scope: RadioSearchScope) {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        activeTask?.cancel()

        guard !trimmed.isEmpty else {
            clear()
            return
        }

        isSearching = true
        errorMessage = nil
        hasSearched = true

        activeTask = Task {
            do {
                let fetched = try await performSearch(query: trimmed, scope: scope)
                guard !Task.isCancelled else { return }
                self.results = fetched
                self.isSearching = false
            } catch is CancellationError {
                return
            } catch let urlError as URLError where urlError.code == .cancelled {
                return
            } catch {
                guard !Task.isCancelled else { return }
                self.results = []
                self.isSearching = false
                self.errorMessage = "Unable to search right now. Check your internet connection and try again."
            }
        }
    }

    private func performSearch(query: String, scope: RadioSearchScope) async throws -> [RadioStation] {
        var combined: [RadioBrowserDTO] = []

        switch scope {
        case .name:
            combined = try await fetch(params: ["name": query])
        case .country:
            combined = try await fetch(params: ["country": query])
        case .language:
            combined = try await fetch(params: ["language": query])
        case .all:
            async let byName = fetch(params: ["name": query])
            async let byTag = fetch(params: ["tag": query])
            let nameResults = (try? await byName) ?? []
            let tagResults = (try? await byTag) ?? []
            combined = nameResults + tagResults

            if combined.count < 5 {
                let countryResults = (try? await fetch(params: ["country": query])) ?? []
                combined += countryResults
            }

            if combined.isEmpty {
                // Surface real error if every mirror failed
                combined = try await fetch(params: ["name": query])
            }
        }

        var seenURLs = Set<String>()
        var stations: [RadioStation] = []

        for dto in combined {
            let rawStream = (dto.url_resolved?.isEmpty == false ? dto.url_resolved : dto.url) ?? ""
            let streamURL = rawStream.trimmingCharacters(in: .whitespacesAndNewlines)
            guard streamURL.lowercased().hasPrefix("https://") || streamURL.lowercased().hasPrefix("http://"),
                  URL(string: streamURL) != nil else {
                continue
            }

            let dedupeKey = streamURL.lowercased()
            guard !seenURLs.contains(dedupeKey) else { continue }
            seenURLs.insert(dedupeKey)

            let station = convert(dto, streamURL: streamURL)
            stations.append(station)

            if stations.count >= 40 {
                break
            }
        }

        return stations
    }

    private func fetch(params: [String: String]) async throws -> [RadioBrowserDTO] {
        var lastError: Error = URLError(.badServerResponse)

        for host in mirrors {
            var components = URLComponents(string: "\(host)/json/stations/search")
            var items = [
                URLQueryItem(name: "limit", value: "30"),
                URLQueryItem(name: "order", value: "clickcount"),
                URLQueryItem(name: "reverse", value: "true"),
                URLQueryItem(name: "hidebroken", value: "true")
            ]
            for (key, value) in params {
                items.append(URLQueryItem(name: key, value: value))
            }
            components?.queryItems = items

            guard let url = components?.url else { continue }

            var request = URLRequest(url: url, timeoutInterval: 10)
            request.setValue("WaveTuneRadioOsa/1.0", forHTTPHeaderField: "User-Agent")

            do {
                let (data, response) = try await URLSession.shared.data(for: request)
                guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
                    throw URLError(.badServerResponse)
                }
                return try JSONDecoder().decode([RadioBrowserDTO].self, from: data)
            } catch let urlError as URLError where urlError.code == .cancelled {
                throw urlError
            } catch {
                lastError = error
            }
        }

        throw lastError
    }

    private func convert(_ dto: RadioBrowserDTO, streamURL: String) -> RadioStation {
        let cleanName = dto.name
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let displayName = cleanName.isEmpty ? "Live Radio" : String(cleanName.prefix(64))

        let country = (dto.country?.trimmingCharacters(in: .whitespacesAndNewlines)).flatMap { $0.isEmpty ? nil : $0 } ?? "International"
        let countryCode = dto.countrycode?.trimmingCharacters(in: .whitespacesAndNewlines).uppercased() ?? ""
        let flag = Self.flagEmoji(from: countryCode)

        let rawLang = (dto.language?.split(separator: ",").first.map(String.init) ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let language = rawLang.isEmpty ? "Global" : rawLang.capitalized

        let tagParts = (dto.tags ?? "")
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines).capitalized }
            .filter { !$0.isEmpty }
            .prefix(2)
        var genre = tagParts.joined(separator: " · ")
        if let bitrate = dto.bitrate, bitrate > 0 {
            let quality = "\(bitrate)k"
            genre = genre.isEmpty ? quality : "\(genre) · \(quality)"
        }
        if genre.isEmpty {
            genre = "Online Radio"
        }

        let city = (dto.state?.trimmingCharacters(in: .whitespacesAndNewlines)).flatMap { $0.isEmpty ? nil : $0 } ?? country

        let rawHomepage = (dto.homepage ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let lowerHomepage = rawHomepage.lowercased()
        let lowerStream = streamURL.lowercased()
        var webcamURL: String? = nil
        if lowerStream.contains(".mp4") || lowerStream.contains(".mov") {
            webcamURL = streamURL
        } else if (lowerHomepage.hasPrefix("https://") || lowerHomepage.hasPrefix("http://")) &&
                    (lowerHomepage.contains("webcam")
                        || lowerHomepage.contains("studio")
                        || lowerHomepage.contains("youtube.com")
                        || lowerHomepage.contains("youtu.be")
                        || lowerHomepage.contains("twitch.tv")
                        || lowerHomepage.contains("live-tv")
                        || lowerHomepage.contains("diretta")) {
            webcamURL = rawHomepage
        }

        return RadioStation(
            id: "rb-\(dto.stationuuid)",
            name: displayName,
            nameAr: displayName,
            country: country,
            countryAr: country,
            flag: flag,
            language: language,
            languageAr: language,
            genre: genre,
            city: city,
            exclusive: false,
            streamURL: streamURL,
            webcamURL: webcamURL
        )
    }

    private static func flagEmoji(from countryCode: String) -> String {
        let code = countryCode.uppercased()
        guard code.count == 2 else { return "📻" }
        let base: UInt32 = 127397
        var scalars = String.UnicodeScalarView()
        for scalar in code.unicodeScalars {
            guard scalar.value >= 65 && scalar.value <= 90,
                  let regional = UnicodeScalar(base + scalar.value) else {
                return "📻"
            }
            scalars.append(regional)
        }
        return String(scalars)
    }
}
