import Foundation

struct RadioStation: Identifiable, Codable, Equatable, Hashable {
    let id: String
    let name: String
    let nameAr: String
    let country: String
    let countryAr: String
    let flag: String
    let language: String
    let languageAr: String
    let genre: String
    let city: String
    let exclusive: Bool
    let streamURL: String

    func displayName(isArabic: Bool) -> String {
        isArabic ? nameAr : name
    }

    func displayCountry(isArabic: Bool) -> String {
        isArabic ? countryAr : country
    }

    func displayLanguage(isArabic: Bool) -> String {
        isArabic ? languageAr : language
    }
}

enum StationCatalog {
    static let exclusiveCountries = ["Jordan", "United States", "Turkey"]

    static let all: [RadioStation] = [
        // MARK: - Exclusive: Jordan
        RadioStation(
            id: "jo-rotana",
            name: "Rotana Radio Jordan",
            nameAr: "راديو روتانا الأردن",
            country: "Jordan",
            countryAr: "الأردن",
            flag: "🇯🇴",
            language: "Arabic",
            languageAr: "العربية",
            genre: "Arabic Hits · Pop",
            city: "Amman",
            exclusive: true,
            streamURL: "https://stream.zeno.fm/4d6b5r8c9k0uv"
        ),
        RadioStation(
            id: "jo-hala",
            name: "Radio Hala 102.1 FM",
            nameAr: "إذاعة هلا 102.1",
            country: "Jordan",
            countryAr: "الأردن",
            flag: "🇯🇴",
            language: "Arabic",
            languageAr: "العربية",
            genre: "News · Arabic Music",
            city: "Amman",
            exclusive: true,
            streamURL: "https://us10a.serverse.com/proxy/radiohala?mp=/stream"
        ),
        RadioStation(
            id: "jo-play",
            name: "Play 99.5 FM",
            nameAr: "بلاي 99.5 إف إم",
            country: "Jordan",
            countryAr: "الأردن",
            flag: "🇯🇴",
            language: "English",
            languageAr: "الإنجليزية",
            genre: "Top 40 · Pop",
            city: "Amman",
            exclusive: true,
            streamURL: "https://play995.radioca.st/stream"
        ),
        RadioStation(
            id: "jo-mazaj",
            name: "Mazaj FM 95.3",
            nameAr: "مزاج إف إم 95.3",
            country: "Jordan",
            countryAr: "الأردن",
            flag: "🇯🇴",
            language: "Arabic",
            languageAr: "العربية",
            genre: "Arabic Variety · Classics",
            city: "Amman",
            exclusive: true,
            streamURL: "https://mazajfm.ice.infomaniak.ch/mazajfm-192.mp3"
        ),
        RadioStation(
            id: "jo-husna",
            name: "Husna FM 93.4",
            nameAr: "إذاعة حسنى 93.4",
            country: "Jordan",
            countryAr: "الأردن",
            flag: "🇯🇴",
            language: "Arabic",
            languageAr: "العربية",
            genre: "Talk · Community",
            city: "Amman",
            exclusive: true,
            streamURL: "https://stream.zeno.fm/0r0xa792kwzuv"
        ),

        // MARK: - Exclusive: United States
        RadioStation(
            id: "us-npr",
            name: "NPR 24 Hour Program Stream",
            nameAr: "إذاعة NPR الإخبارية",
            country: "United States",
            countryAr: "الولايات المتحدة",
            flag: "🇺🇸",
            language: "English",
            languageAr: "الإنجليزية",
            genre: "News · Talk",
            city: "Washington, D.C.",
            exclusive: true,
            streamURL: "https://npr-ice.streamguys1.com/live.mp3"
        ),
        RadioStation(
            id: "us-somafm-groove",
            name: "SomaFM Groove Salad",
            nameAr: "سوما إف إم - جروف سالاد",
            country: "United States",
            countryAr: "الولايات المتحدة",
            flag: "🇺🇸",
            language: "English",
            languageAr: "الإنجليزية",
            genre: "Ambient · Chill",
            city: "San Francisco",
            exclusive: true,
            streamURL: "https://ice1.somafm.com/groovesalad-128-mp3"
        ),
        RadioStation(
            id: "us-kexp",
            name: "KEXP 90.3 FM Seattle",
            nameAr: "راديو KEXP 90.3 سياتل",
            country: "United States",
            countryAr: "الولايات المتحدة",
            flag: "🇺🇸",
            language: "English",
            languageAr: "الإنجليزية",
            genre: "Indie · Alternative",
            city: "Seattle",
            exclusive: true,
            streamURL: "https://kexp-mp3-128.streamguys1.com/kexp128.mp3"
        ),
        RadioStation(
            id: "us-jazz24",
            name: "Jazz24 (KNKX)",
            nameAr: "جاز 24 الأمريكي",
            country: "United States",
            countryAr: "الولايات المتحدة",
            flag: "🇺🇸",
            language: "English",
            languageAr: "الإنجليزية",
            genre: "Jazz · Classic Jazz",
            city: "Seattle",
            exclusive: true,
            streamURL: "https://live.wostreaming.net/direct/ppm-jazz24mp3-ibc1"
        ),

        // MARK: - Exclusive: Turkey
        RadioStation(
            id: "tr-powerfm",
            name: "Power FM Turkey",
            nameAr: "باور إف إم تركيا",
            country: "Turkey",
            countryAr: "تركيا",
            flag: "🇹🇷",
            language: "Turkish",
            languageAr: "التركية",
            genre: "Pop · Dance · Hits",
            city: "Istanbul",
            exclusive: true,
            streamURL: "https://live.powerapp.com.tr/powerfm/mpeg/icecast.audio"
        ),
        RadioStation(
            id: "tr-powerturk",
            name: "PowerTürk FM",
            nameAr: "باور ترك إف إم",
            country: "Turkey",
            countryAr: "تركيا",
            flag: "🇹🇷",
            language: "Turkish",
            languageAr: "التركية",
            genre: "Turkish Pop",
            city: "Istanbul",
            exclusive: true,
            streamURL: "https://live.powerapp.com.tr/powerturk/mpeg/icecast.audio"
        ),
        RadioStation(
            id: "tr-powerlove",
            name: "Power Love FM",
            nameAr: "باور لوف إف إم",
            country: "Turkey",
            countryAr: "تركيا",
            flag: "🇹🇷",
            language: "Turkish",
            languageAr: "التركية",
            genre: "Slow · Acoustic",
            city: "Istanbul",
            exclusive: true,
            streamURL: "https://live.powerapp.com.tr/powerlove/mpeg/icecast.audio"
        ),
        RadioStation(
            id: "tr-powerakustik",
            name: "Power Türk Akustik",
            nameAr: "باور ترك أكوستيك",
            country: "Turkey",
            countryAr: "تركيا",
            flag: "🇹🇷",
            language: "Turkish",
            languageAr: "التركية",
            genre: "Turkish Acoustic",
            city: "Istanbul",
            exclusive: true,
            streamURL: "https://live.powerapp.com.tr/powerturkakustik/mpeg/icecast.audio"
        ),

        // MARK: - International
        RadioStation(
            id: "uk-bbc-ws",
            name: "BBC World Service",
            nameAr: "بي بي سي العالمية",
            country: "United Kingdom",
            countryAr: "المملكة المتحدة",
            flag: "🇬🇧",
            language: "English",
            languageAr: "الإنجليزية",
            genre: "World News",
            city: "London",
            exclusive: false,
            streamURL: "https://stream.live.vc.bbcmedia.co.uk/bbc_world_service"
        ),
        RadioStation(
            id: "eg-nogoum",
            name: "Nogoum FM 100.6",
            nameAr: "نجوم إف إم 100.6",
            country: "Egypt",
            countryAr: "مصر",
            flag: "🇪🇬",
            language: "Arabic",
            languageAr: "العربية",
            genre: "Arabic Pop",
            city: "Cairo",
            exclusive: false,
            streamURL: "https://audio.nrpstream.com/listen/nogoumfm/radio.mp3"
        ),
        RadioStation(
            id: "fr-fip",
            name: "FIP Radio France",
            nameAr: "إذاعة FIP فرنسا",
            country: "France",
            countryAr: "فرنسا",
            flag: "🇫🇷",
            language: "French",
            languageAr: "الفرنسية",
            genre: "Eclectic · Jazz",
            city: "Paris",
            exclusive: false,
            streamURL: "https://icecast.radiofrance.fr/fip-midfi.mp3"
        ),
        RadioStation(
            id: "de-klassik",
            name: "Klassik Radio Germany",
            nameAr: "كلاسيك راديو ألمانيا",
            country: "Germany",
            countryAr: "ألمانيا",
            flag: "🇩🇪",
            language: "German",
            languageAr: "الألمانية",
            genre: "Classical",
            city: "Hamburg",
            exclusive: false,
            streamURL: "https://stream.klassikradio.de/live/mp3-192/stream.klassikradio.de/"
        )
    ]
}
