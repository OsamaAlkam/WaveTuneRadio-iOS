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
        // MARK: - Exclusive: Jordan (All Verified Live HTTPS)
        RadioStation(
            id: "jo-hayat",
            name: "Hayat FM 104.7",
            nameAr: "حياة إف إم 104.7",
            country: "Jordan",
            countryAr: "الأردن",
            flag: "🇯🇴",
            language: "Arabic",
            languageAr: "العربية",
            genre: "Talk · Community · News",
            city: "Amman",
            exclusive: true,
            streamURL: "https://dc1.serverse.com/proxy/kjxwtpdt/stream"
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
            streamURL: "https://hala-alrayamedia.radioca.st/;"
        ),
        RadioStation(
            id: "jo-ain",
            name: "Ain FM Jordan",
            nameAr: "عين إف إم الأردن",
            country: "Jordan",
            countryAr: "الأردن",
            flag: "🇯🇴",
            language: "Arabic",
            languageAr: "العربية",
            genre: "Arabic Hits · Entertainment",
            city: "Amman",
            exclusive: true,
            streamURL: "https://radio.ainfm.site/ainfm"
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
            id: "jo-fairouz",
            name: "Fairouz Radio Jordan",
            nameAr: "راديو فيروز الأردن",
            country: "Jordan",
            countryAr: "الأردن",
            flag: "🇯🇴",
            language: "Arabic",
            languageAr: "العربية",
            genre: "Arabic Classics · Fairouz",
            city: "Amman",
            exclusive: true,
            streamURL: "https://stream.zeno.fm/k1o5gpvancntv"
        ),

        // MARK: - Exclusive: United States (All Verified Live HTTPS)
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
            streamURL: "https://ice4.somafm.com/groovesalad-128-mp3"
        ),
        RadioStation(
            id: "us-classic-vinyl",
            name: "Classic Vinyl HD",
            nameAr: "كلاسيك فينيل HD",
            country: "United States",
            countryAr: "الولايات المتحدة",
            flag: "🇺🇸",
            language: "English",
            languageAr: "الإنجليزية",
            genre: "Oldies · Classic Hits",
            city: "New York",
            exclusive: true,
            streamURL: "https://icecast.walmradio.com:8443/classic"
        ),
        RadioStation(
            id: "us-foxnews",
            name: "Fox News Radio",
            nameAr: "فوكس نيوز راديو",
            country: "United States",
            countryAr: "الولايات المتحدة",
            flag: "🇺🇸",
            language: "English",
            languageAr: "الإنجليزية",
            genre: "News · Talk",
            city: "New York",
            exclusive: true,
            streamURL: "https://live.amperwave.net/direct/foxnewsradio-foxnewsradioaac-imc?source=fnr.web"
        ),

        // MARK: - Exclusive: Turkey (All Verified Live HTTPS)
        RadioStation(
            id: "tr-powerpop",
            name: "Power POP Turkey",
            nameAr: "باور بوب تركيا",
            country: "Turkey",
            countryAr: "تركيا",
            flag: "🇹🇷",
            language: "Turkish",
            languageAr: "التركية",
            genre: "Pop · Dance · Hits",
            city: "Istanbul",
            exclusive: true,
            streamURL: "https://listen.powerapp.com.tr/powerpop/128/chunks.m3u8"
        ),
        RadioStation(
            id: "tr-kralfm",
            name: "KRAL FM",
            nameAr: "كرال إف إم",
            country: "Turkey",
            countryAr: "تركيا",
            flag: "🇹🇷",
            language: "Turkish",
            languageAr: "التركية",
            genre: "Turkish Arabesk · Classics",
            city: "Istanbul",
            exclusive: true,
            streamURL: "https://dygedge2.radyotvonline.net/kralfm/playlist.m3u8"
        ),
        RadioStation(
            id: "tr-joyturk",
            name: "JoyTürk FM",
            nameAr: "جوي ترك إف إم",
            country: "Turkey",
            countryAr: "تركيا",
            flag: "🇹🇷",
            language: "Turkish",
            languageAr: "التركية",
            genre: "Turkish Slow · Acoustic",
            city: "Istanbul",
            exclusive: true,
            streamURL: "https://playerservices.streamtheworld.com/api/livestream-redirect/JOY_TURK_SC"
        ),
        RadioStation(
            id: "tr-damarturk",
            name: "DamarTürk FM",
            nameAr: "دامار ترك إف إم",
            country: "Turkey",
            countryAr: "تركيا",
            flag: "🇹🇷",
            language: "Turkish",
            languageAr: "التركية",
            genre: "Turkish Pop · Folk",
            city: "Istanbul",
            exclusive: true,
            streamURL: "https://live.radyositesihazir.com:10997/stream?type=http&nocache=99881"
        ),

        // MARK: - International (All Verified Live HTTPS)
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
            id: "uk-heart80s",
            name: "Heart 80s",
            nameAr: "هارت 80s",
            country: "United Kingdom",
            countryAr: "المملكة المتحدة",
            flag: "🇬🇧",
            language: "English",
            languageAr: "الإنجليزية",
            genre: "80s Hits · Pop",
            city: "London",
            exclusive: false,
            streamURL: "https://media-ssl.musicradio.com/Heart80sMP3"
        ),
        RadioStation(
            id: "eg-omkalthom",
            name: "Om Kalthom Radio",
            nameAr: "إذاعة أم كلثوم",
            country: "Egypt",
            countryAr: "مصر",
            flag: "🇪🇬",
            language: "Arabic",
            languageAr: "العربية",
            genre: "Arabic Classics",
            city: "Cairo",
            exclusive: false,
            streamURL: "https://stream.zeno.fm/zsgrfxg71s8uv"
        ),
        RadioStation(
            id: "eg-alafasi",
            name: "Mishary Alafasi Quran",
            nameAr: "إذاعة مشاري العفاسي",
            country: "Egypt",
            countryAr: "مصر",
            flag: "🇪🇬",
            language: "Arabic",
            languageAr: "العربية",
            genre: "Quran · Recitation",
            city: "Cairo",
            exclusive: false,
            streamURL: "https://qurango.net/radio/mishary_alafasi"
        ),
        RadioStation(
            id: "fr-europe1",
            name: "Europe 1",
            nameAr: "إذاعة أوروبا 1",
            country: "France",
            countryAr: "فرنسا",
            flag: "🇫🇷",
            language: "French",
            languageAr: "الفرنسية",
            genre: "News · Talk",
            city: "Paris",
            exclusive: false,
            streamURL: "https://europe1.lmn.fm/europe1.mp3"
        ),
        RadioStation(
            id: "de-swr3",
            name: "SWR3 Germany",
            nameAr: "راديو SWR3 ألمانيا",
            country: "Germany",
            countryAr: "ألمانيا",
            flag: "🇩🇪",
            language: "German",
            languageAr: "الألمانية",
            genre: "Pop · Rock",
            city: "Baden-Baden",
            exclusive: false,
            streamURL: "https://liveradio.swr.de/sw282p3/swr3/play.mp3"
        )
    ]
}
