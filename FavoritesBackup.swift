import Foundation
import SwiftUI
import UniformTypeIdentifiers

struct FavoritesBackupPayload: Codable {
    let appName: String
    let version: Int
    let exportedAt: Date
    let favoriteIDs: [String]
    let favoriteStations: [RadioStation]
    let customStations: [RadioStation]

    init(
        appName: String = "WaveTune Radio Osa",
        version: Int = 1,
        exportedAt: Date = Date(),
        favoriteIDs: [String],
        favoriteStations: [RadioStation],
        customStations: [RadioStation]
    ) {
        self.appName = appName
        self.version = version
        self.exportedAt = exportedAt
        self.favoriteIDs = favoriteIDs
        self.favoriteStations = favoriteStations
        self.customStations = customStations
    }
}

struct FavoritesBackupDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }

    var payload: FavoritesBackupPayload

    init(payload: FavoritesBackupPayload) {
        self.payload = payload
    }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else {
            throw CocoaError(.fileReadCorruptFile)
        }
        self.payload = try Self.parseBackup(from: data)
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(payload)
        return FileWrapper(regularFileWithContents: data)
    }

    static func parseBackup(from data: Data) throws -> FavoritesBackupPayload {
        let isoDecoder = JSONDecoder()
        isoDecoder.dateDecodingStrategy = .iso8601
        if let decoded = try? isoDecoder.decode(FavoritesBackupPayload.self, from: data) {
            return decoded
        }

        let plainDecoder = JSONDecoder()
        if let decoded = try? plainDecoder.decode(FavoritesBackupPayload.self, from: data) {
            return decoded
        }

        // Fallback: allow importing a plain JSON array of RadioStation objects
        if let stations = try? plainDecoder.decode([RadioStation].self, from: data) {
            return FavoritesBackupPayload(
                favoriteIDs: stations.map { $0.id },
                favoriteStations: stations,
                customStations: stations.filter { $0.id.hasPrefix("custom-") }
            )
        }

        throw NSError(
            domain: "WaveTuneBackup",
            code: 1,
            userInfo: [NSLocalizedDescriptionKey: "The selected file is not a valid WaveTune Radio Osa favorites backup."]
        )
    }
}
