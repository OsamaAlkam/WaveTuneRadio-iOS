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
    let webcamURL: String?

    init(
        id: String,
        name: String,
        nameAr: String,
        country: String,
        countryAr: String,
        flag: String,
        language: String,
        languageAr: String,
        genre: String,
        city: String,
        exclusive: Bool,
        streamURL: String,
        webcamURL: String? = nil
    ) {
        self.id = id
        self.name = name
        self.nameAr = nameAr
        self.country = country
        self.countryAr = countryAr
        self.flag = flag
        self.language = language
        self.languageAr = languageAr
        self.genre = genre
        self.city = city
        self.exclusive = exclusive
        self.streamURL = streamURL
        self.webcamURL = webcamURL
    }

    var hasWebcam: Bool {
        guard let url = webcamURL?.trimmingCharacters(in: .whitespacesAndNewlines), !url.isEmpty else {
            return false
        }
        return URL(string: url) != nil
    }

    var isDirectVideoWebcam: Bool {
        guard let url = webcamURL?.lowercased() else { return false }
        return url.contains(".m3u8") || url.contains(".mp4") || url.contains(".mov")
    }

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
        // MARK: - Jordan
        RadioStation(
            id: "jo-1",
            name: "Hayat FM",
            nameAr: "Hayat FM",
            country: "Jordan",
            countryAr: "الأردن",
            flag: "🇯🇴",
            language: "Arabic",
            languageAr: "العربية",
            genre: "Civil · Hashemite",
            city: "Amman",
            exclusive: true,
            streamURL: "https://dc1.serverse.com/proxy/kjxwtpdt/stream",
            webcamURL: "https://hayat.fm/"
        ),
        RadioStation(
            id: "jo-2",
            name: "Radio Hala",
            nameAr: "Radio Hala",
            country: "Jordan",
            countryAr: "الأردن",
            flag: "🇯🇴",
            language: "Arabic",
            languageAr: "العربية",
            genre: "News · Pop",
            city: "Amman",
            exclusive: true,
            streamURL: "https://hala-alrayamedia.radioca.st/;",
            webcamURL: "https://www.hala.jo/"
        ),
        RadioStation(
            id: "jo-3",
            name: "Ain FM",
            nameAr: "Ain FM",
            country: "Jordan",
            countryAr: "الأردن",
            flag: "🇯🇴",
            language: "Arabic",
            languageAr: "العربية",
            genre: "Live Radio",
            city: "Amman",
            exclusive: true,
            streamURL: "https://radio.ainfm.site/ainfm"
        ),
        RadioStation(
            id: "jo-4",
            name: "Mazaj FM",
            nameAr: "Mazaj FM",
            country: "Jordan",
            countryAr: "الأردن",
            flag: "🇯🇴",
            language: "Arabic",
            languageAr: "العربية",
            genre: "Live Radio",
            city: "Amman",
            exclusive: true,
            streamURL: "https://mazajfm.ice.infomaniak.ch/mazajfm-192.mp3"
        ),
        RadioStation(
            id: "jo-5",
            name: "Fyrozzzz",
            nameAr: "Fyrozzzz",
            country: "Jordan",
            countryAr: "الأردن",
            flag: "🇯🇴",
            language: "Arabic",
            languageAr: "العربية",
            genre: "Arabic · Fairuz",
            city: "Amman",
            exclusive: true,
            streamURL: "https://stream.zeno.fm/k1o5gpvancntv"
        ),
        RadioStation(
            id: "jo-6",
            name: "Fusha FM 102.9 - Jordan Academy of Arabic",
            nameAr: "Fusha FM 102.9 - Jordan Academy of Arabic",
            country: "Jordan",
            countryAr: "الأردن",
            flag: "🇯🇴",
            language: "Arabic",
            languageAr: "العربية",
            genre: "Culture · Education",
            city: "Amman",
            exclusive: true,
            streamURL: "https://eu9.fastcast4u.com/proxy/arabicla?mp=/1"
        ),
        RadioStation(
            id: "jo-7",
            name: "Quran Radio (JO)",
            nameAr: "Quran Radio (JO)",
            country: "Jordan",
            countryAr: "الأردن",
            flag: "🇯🇴",
            language: "Arabic",
            languageAr: "العربية",
            genre: "Quran · Religious",
            city: "Amman",
            exclusive: true,
            streamURL: "https://jrtv-live.ercdn.net/jrradio/quranradio.m3u8"
        ),
        RadioStation(
            id: "jo-8",
            name: "Watar FM",
            nameAr: "Watar FM",
            country: "Jordan",
            countryAr: "الأردن",
            flag: "🇯🇴",
            language: "Arabic",
            languageAr: "العربية",
            genre: "Live Radio",
            city: "Amman",
            exclusive: true,
            streamURL: "https://securestreams2.autopo.st:1243/live"
        ),
        RadioStation(
            id: "jo-9",
            name: "Nai FM 101.5",
            nameAr: "Nai FM 101.5",
            country: "Jordan",
            countryAr: "الأردن",
            flag: "🇯🇴",
            language: "Arabic",
            languageAr: "العربية",
            genre: "Live Radio",
            city: "Amman",
            exclusive: true,
            streamURL: "https://naifm.radioca.st/;"
        ),
        RadioStation(
            id: "jo-10",
            name: "Jeish FM 107.9",
            nameAr: "Jeish FM 107.9",
            country: "Jordan",
            countryAr: "الأردن",
            flag: "🇯🇴",
            language: "Arabic",
            languageAr: "العربية",
            genre: "News · Talk",
            city: "Amman",
            exclusive: true,
            streamURL: "https://jeishfm-alrayamedia.radioca.st/;"
        ),
        // MARK: - United States
        RadioStation(
            id: "us-1",
            name: "Classic Vinyl HD",
            nameAr: "Classic Vinyl HD",
            country: "United States",
            countryAr: "الولايات المتحدة",
            flag: "🇺🇸",
            language: "English",
            languageAr: "الإنجليزية",
            genre: "1930 · 1940",
            city: "USA",
            exclusive: true,
            streamURL: "https://icecast.walmradio.com:8443/classic"
        ),
        RadioStation(
            id: "us-2",
            name: "Fox News Radio",
            nameAr: "Fox News Radio",
            country: "United States",
            countryAr: "الولايات المتحدة",
            flag: "🇺🇸",
            language: "English",
            languageAr: "الإنجليزية",
            genre: "News",
            city: "USA",
            exclusive: true,
            streamURL: "https://live.amperwave.net/direct/foxnewsradio-foxnewsradioaac-imc?source=fnr.web"
        ),
        RadioStation(
            id: "us-3",
            name: "SomaFM Groove Salad (128k MP3)",
            nameAr: "SomaFM Groove Salad (128k MP3)",
            country: "United States",
            countryAr: "الولايات المتحدة",
            flag: "🇺🇸",
            language: "English",
            languageAr: "الإنجليزية",
            genre: "Ambient · Chillout",
            city: "USA",
            exclusive: true,
            streamURL: "https://ice4.somafm.com/groovesalad-128-mp3"
        ),
        RadioStation(
            id: "us-4",
            name: "WALM 2 HD",
            nameAr: "WALM 2 HD",
            country: "United States",
            countryAr: "الولايات المتحدة",
            flag: "🇺🇸",
            language: "English",
            languageAr: "الإنجليزية",
            genre: "Choral · Christian",
            city: "USA",
            exclusive: true,
            streamURL: "https://icecast.walmradio.com:8443/walm2"
        ),
        RadioStation(
            id: "us-5",
            name: "Only Hits K-Pop",
            nameAr: "Only Hits K-Pop",
            country: "United States",
            countryAr: "الولايات المتحدة",
            flag: "🇺🇸",
            language: "English",
            languageAr: "الإنجليزية",
            genre: "K-Pop · Korean",
            city: "USA",
            exclusive: true,
            streamURL: "https://kpop.onlyhit.us/play"
        ),
        RadioStation(
            id: "us-6",
            name: "ROCK FM Classic Rock",
            nameAr: "ROCK FM Classic Rock",
            country: "United States",
            countryAr: "الولايات المتحدة",
            flag: "🇺🇸",
            language: "English",
            languageAr: "الإنجليزية",
            genre: "Hard Rock · Metal",
            city: "USA",
            exclusive: true,
            streamURL: "https://audiotainment-sw.streamabc.net/atsw-classicrock-mp3-128-2538548?"
        ),
        RadioStation(
            id: "us-7",
            name: "Christmas Vinyl HD",
            nameAr: "Christmas Vinyl HD",
            country: "United States",
            countryAr: "الولايات المتحدة",
            flag: "🇺🇸",
            language: "English",
            languageAr: "الإنجليزية",
            genre: "Christian · Christmas",
            city: "USA",
            exclusive: true,
            streamURL: "https://icecast.walmradio.com:8443/christmas"
        ),
        RadioStation(
            id: "us-8",
            name: "KEXP",
            nameAr: "KEXP",
            country: "United States",
            countryAr: "الولايات المتحدة",
            flag: "🇺🇸",
            language: "English",
            languageAr: "الإنجليزية",
            genre: "Afrobeats · Alternative",
            city: "USA",
            exclusive: true,
            streamURL: "https://kexp.streamguys1.com/kexp160.aac?listenerid=f4bcb5c771d830fbdd4195088a946ea6&awparams=companionAds%3Atrue"
        ),
        RadioStation(
            id: "us-9",
            name: "Classic Vinyl HD Opus",
            nameAr: "Classic Vinyl HD Opus",
            country: "United States",
            countryAr: "الولايات المتحدة",
            flag: "🇺🇸",
            language: "English",
            languageAr: "الإنجليزية",
            genre: "1930 · 1940",
            city: "USA",
            exclusive: true,
            streamURL: "https://icecast.walmradio.com:8443/classic_opus"
        ),
        RadioStation(
            id: "us-10",
            name: "MSNBC",
            nameAr: "MSNBC",
            country: "United States",
            countryAr: "الولايات المتحدة",
            flag: "🇺🇸",
            language: "English",
            languageAr: "الإنجليزية",
            genre: "News",
            city: "USA",
            exclusive: true,
            streamURL: "https://tunein.cdnstream1.com/3511_96.mp3"
        ),
        RadioStation(
            id: "us-11",
            name: "CBS News Live",
            nameAr: "CBS News Live",
            country: "United States",
            countryAr: "الولايات المتحدة",
            flag: "🇺🇸",
            language: "English",
            languageAr: "الإنجليزية",
            genre: "Live News · Cam",
            city: "New York",
            exclusive: true,
            streamURL: "https://cbsn-us.cbsnstream.cbsnews.com/out/v1/55a8648e8f134e82a470f83d562deeca/master.m3u8",
            webcamURL: "https://cbsn-us.cbsnstream.cbsnews.com/out/v1/55a8648e8f134e82a470f83d562deeca/master.m3u8"
        ),
        // MARK: - Turkey
        RadioStation(
            id: "tr-1",
            name: "Power POP",
            nameAr: "Power POP",
            country: "Turkey",
            countryAr: "تركيا",
            flag: "🇹🇷",
            language: "Turkish",
            languageAr: "التركية",
            genre: "00S · 70S",
            city: "Istanbul",
            exclusive: true,
            streamURL: "https://listen.powerapp.com.tr/powerpop/128/chunks.m3u8"
        ),
        RadioStation(
            id: "tr-2",
            name: "KRAL FM",
            nameAr: "KRAL FM",
            country: "Turkey",
            countryAr: "تركيا",
            flag: "🇹🇷",
            language: "Turkish",
            languageAr: "التركية",
            genre: "Live Radio",
            city: "Istanbul",
            exclusive: true,
            streamURL: "https://dygedge2.radyotvonline.net/kralfm/playlist.m3u8"
        ),
        RadioStation(
            id: "tr-3",
            name: "DamarTurk FM",
            nameAr: "DamarTurk FM",
            country: "Turkey",
            countryAr: "تركيا",
            flag: "🇹🇷",
            language: "Turkish",
            languageAr: "التركية",
            genre: "Live Radio",
            city: "Istanbul",
            exclusive: true,
            streamURL: "https://live.radyositesihazir.com:10997/stream?type=http&nocache=99881"
        ),
        RadioStation(
            id: "tr-4",
            name: "JOY TÜRK TURKEY",
            nameAr: "JOY TÜRK TURKEY",
            country: "Turkey",
            countryAr: "تركيا",
            flag: "🇹🇷",
            language: "Turkish",
            languageAr: "التركية",
            genre: "Live Radio",
            city: "Istanbul",
            exclusive: true,
            streamURL: "https://playerservices.streamtheworld.com/api/livestream-redirect/JOY_TURK_SC?/"
        ),
        RadioStation(
            id: "tr-5",
            name: "Alem Fm",
            nameAr: "Alem Fm",
            country: "Turkey",
            countryAr: "تركيا",
            flag: "🇹🇷",
            language: "Turkish",
            languageAr: "التركية",
            genre: "Classical",
            city: "Istanbul",
            exclusive: true,
            streamURL: "https://turkmedya.radyotvonline.net/alemfmaac"
        ),
        RadioStation(
            id: "tr-6",
            name: "Radyo Fenomen",
            nameAr: "Radyo Fenomen",
            country: "Turkey",
            countryAr: "تركيا",
            flag: "🇹🇷",
            language: "Turkish",
            languageAr: "التركية",
            genre: "Turkey",
            city: "Istanbul",
            exclusive: true,
            streamURL: "https://live.radyofenomen.com/fenomen/128/icecast.audio"
        ),
        RadioStation(
            id: "tr-7",
            name: "Best FM",
            nameAr: "Best FM",
            country: "Turkey",
            countryAr: "تركيا",
            flag: "🇹🇷",
            language: "Turkish",
            languageAr: "التركية",
            genre: "Live Radio",
            city: "Istanbul",
            exclusive: true,
            streamURL: "https://ssldyg.radyotvonline.com/best/bestfm.stream/playlist.m3u8"
        ),
        RadioStation(
            id: "tr-8",
            name: "KRAL POP ALTERNATİF 2",
            nameAr: "KRAL POP ALTERNATİF 2",
            country: "Turkey",
            countryAr: "تركيا",
            flag: "🇹🇷",
            language: "Turkish",
            languageAr: "التركية",
            genre: "Live Radio",
            city: "Istanbul",
            exclusive: true,
            streamURL: "https://ssldyg.radyotvonline.com/smil/smil:kralpop.smil/playlist.m3u8"
        ),
        RadioStation(
            id: "tr-9",
            name: "TRT Türkü",
            nameAr: "TRT Türkü",
            country: "Turkey",
            countryAr: "تركيا",
            flag: "🇹🇷",
            language: "Turkish",
            languageAr: "التركية",
            genre: "Folk · Live Cam",
            city: "Istanbul",
            exclusive: true,
            streamURL: "https://rd-trtturku.medya.trt.com.tr/master_128.m3u8",
            webcamURL: "https://tv-trtturk.medya.trt.com.tr/master.m3u8"
        ),
        RadioStation(
            id: "tr-10",
            name: "Power FM",
            nameAr: "Power FM",
            country: "Turkey",
            countryAr: "تركيا",
            flag: "🇹🇷",
            language: "English",
            languageAr: "الإنجليزية",
            genre: "Hits · Pop · Cam",
            city: "Istanbul",
            exclusive: true,
            streamURL: "https://live.powerapp.com.tr/powerfmadver/mpeg/icecast.audio",
            webcamURL: "https://livetv.powerapp.com.tr/powerTV/powerhd.smil/playlist.m3u8"
        ),
        RadioStation(
            id: "tr-11",
            name: "TRT World Live",
            nameAr: "TRT World Live",
            country: "Turkey",
            countryAr: "تركيا",
            flag: "🇹🇷",
            language: "English",
            languageAr: "الإنجليزية",
            genre: "Live News · Cam",
            city: "Istanbul",
            exclusive: true,
            streamURL: "https://tv-trtworld.medya.trt.com.tr/master.m3u8",
            webcamURL: "https://tv-trtworld.medya.trt.com.tr/master.m3u8"
        ),
        // MARK: - UAE
        RadioStation(
            id: "ae-1",
            name: "Tinder Radio - Christmas Pop",
            nameAr: "Tinder Radio - Christmas Pop",
            country: "UAE",
            countryAr: "الإمارات",
            flag: "🇦🇪",
            language: "English",
            languageAr: "الإنجليزية",
            genre: "Pop",
            city: "Dubai",
            exclusive: false,
            streamURL: "https://streaming.exclusive.radio/er/christmaspop/icecast.audio"
        ),
        RadioStation(
            id: "ae-2",
            name: "Radio Mirchi Dubai",
            nameAr: "Radio Mirchi Dubai",
            country: "UAE",
            countryAr: "الإمارات",
            flag: "🇦🇪",
            language: "Arabic",
            languageAr: "العربية",
            genre: "Music",
            city: "Dubai",
            exclusive: false,
            streamURL: "https://eu8.fastcast4u.com/proxy/clyedupq/?mp=/1"
        ),
        RadioStation(
            id: "ae-3",
            name: "Quran Radio From Sharjah",
            nameAr: "Quran Radio From Sharjah",
            country: "UAE",
            countryAr: "الإمارات",
            flag: "🇦🇪",
            language: "Arabic",
            languageAr: "العربية",
            genre: "Islam",
            city: "Dubai",
            exclusive: false,
            streamURL: "https://l3.itworkscdn.net/smcquranlive/quranradiolive/icecast.audio"
        ),
        RadioStation(
            id: "ae-4",
            name: "Exclusively Depeche Mode",
            nameAr: "Exclusively Depeche Mode",
            country: "UAE",
            countryAr: "الإمارات",
            flag: "🇦🇪",
            language: "Arabic",
            languageAr: "العربية",
            genre: "Pop",
            city: "Dubai",
            exclusive: false,
            streamURL: "https://streaming.exclusive.radio/er/depechemode/icecast.audio"
        ),
        // MARK: - Saudi Arabia
        RadioStation(
            id: "sa-1",
            name: "Al Arabiya FM",
            nameAr: "Al Arabiya FM",
            country: "Saudi Arabia",
            countryAr: "السعودية",
            flag: "🇸🇦",
            language: "Arabic",
            languageAr: "العربية",
            genre: "News · Live Cam",
            city: "Riyadh",
            exclusive: false,
            streamURL: "https://fm.alarabiya.net/fm/myStream/playlist.m3u8",
            webcamURL: "https://live.alarabiya.net/alarabiapublish/alarabiya.smil/playlist.m3u8"
        ),
        RadioStation(
            id: "sa-2",
            name: "إذاعة الأخبار كل 5 دقائق REPLAY NEWS - العربية",
            nameAr: "إذاعة الأخبار كل 5 دقائق REPLAY NEWS - العربية",
            country: "Saudi Arabia",
            countryAr: "السعودية",
            flag: "🇸🇦",
            language: "Arabic",
            languageAr: "العربية",
            genre: "News",
            city: "Riyadh",
            exclusive: false,
            streamURL: "https://replaynewsar.ice.infomaniak.ch/replaynewsar-128.mp3"
        ),
        RadioStation(
            id: "sa-3",
            name: "إذاعة القرآن الكريم (مكة المكرمة)",
            nameAr: "إذاعة القرآن الكريم (مكة المكرمة)",
            country: "Saudi Arabia",
            countryAr: "السعودية",
            flag: "🇸🇦",
            language: "Arabic",
            languageAr: "العربية",
            genre: "Live Radio",
            city: "Riyadh",
            exclusive: false,
            streamURL: "https://n05.radiojar.com/4wqre23fytzuv?rj-ttl=5&rj-tok=AAABlo7vOaoAkavc0CM0frQ6zQ"
        ),
        RadioStation(
            id: "sa-4",
            name: "القارئ علي الحذيفي رواية قالون",
            nameAr: "القارئ علي الحذيفي رواية قالون",
            country: "Saudi Arabia",
            countryAr: "السعودية",
            flag: "🇸🇦",
            language: "Arabic",
            languageAr: "العربية",
            genre: "Classical",
            city: "Riyadh",
            exclusive: false,
            streamURL: "https://qurango.net/radio/ali_alhuthaifi_qalon"
        ),
        // MARK: - Lebanon
        RadioStation(
            id: "lb-1",
            name: "فيروز",
            nameAr: "فيروز",
            country: "Lebanon",
            countryAr: "لبنان",
            flag: "🇱🇧",
            language: "Arabic",
            languageAr: "العربية",
            genre: "Music",
            city: "Beirut",
            exclusive: false,
            streamURL: "https://stream.zeno.fm/9vrahqqfuuhvv"
        ),
        RadioStation(
            id: "lb-2",
            name: "Radio Liban Libre",
            nameAr: "Radio Liban Libre",
            country: "Lebanon",
            countryAr: "لبنان",
            flag: "🇱🇧",
            language: "Arabic",
            languageAr: "العربية",
            genre: "Arabic Music · General",
            city: "Beirut",
            exclusive: false,
            streamURL: "https://edge.mixlr.com/channel/qtqeb"
        ),
        RadioStation(
            id: "lb-3",
            name: "Fairuz فيروز",
            nameAr: "Fairuz فيروز",
            country: "Lebanon",
            countryAr: "لبنان",
            flag: "🇱🇧",
            language: "Arabic",
            languageAr: "العربية",
            genre: "Arabic · Classics",
            city: "Beirut",
            exclusive: false,
            streamURL: "https://stream.zeno.fm/xkhnk4vee18uv"
        ),
        RadioStation(
            id: "lb-4",
            name: "صوت كل لبنان",
            nameAr: "صوت كل لبنان",
            country: "Lebanon",
            countryAr: "لبنان",
            flag: "🇱🇧",
            language: "Arabic",
            languageAr: "العربية",
            genre: "Live Radio",
            city: "Beirut",
            exclusive: false,
            streamURL: "https://audio.osina.cloud:9323/stream"
        ),
        // MARK: - United Kingdom
        RadioStation(
            id: "gb-1",
            name: "Heart 80s",
            nameAr: "Heart 80s",
            country: "United Kingdom",
            countryAr: "المملكة المتحدة",
            flag: "🇬🇧",
            language: "English",
            languageAr: "الإنجليزية",
            genre: "80S · National",
            city: "London",
            exclusive: false,
            streamURL: "https://media-ssl.musicradio.com/Heart80sMP3"
        ),
        RadioStation(
            id: "gb-2",
            name: "BBC World Service",
            nameAr: "BBC World Service",
            country: "United Kingdom",
            countryAr: "المملكة المتحدة",
            flag: "🇬🇧",
            language: "English",
            languageAr: "الإنجليزية",
            genre: "Bbc",
            city: "London",
            exclusive: false,
            streamURL: "https://stream.live.vc.bbcmedia.co.uk/bbc_world_service"
        ),
        RadioStation(
            id: "gb-3",
            name: "CAPITAL - The UK's No.1 Hit Music Station",
            nameAr: "CAPITAL - The UK's No.1 Hit Music Station",
            country: "United Kingdom",
            countryAr: "المملكة المتحدة",
            flag: "🇬🇧",
            language: "English",
            languageAr: "الإنجليزية",
            genre: "Capital · Capital Fm",
            city: "London",
            exclusive: false,
            streamURL: "https://media-ssl.musicradio.com/CapitalUK"
        ),
        RadioStation(
            id: "gb-4",
            name: "talkSPORT",
            nameAr: "talkSPORT",
            country: "United Kingdom",
            countryAr: "المملكة المتحدة",
            flag: "🇬🇧",
            language: "English",
            languageAr: "الإنجليزية",
            genre: "News",
            city: "London",
            exclusive: false,
            streamURL: "https://radio.talksport.com/stream"
        ),
        RadioStation(
            id: "gb-5",
            name: "Sky News Live",
            nameAr: "Sky News Live",
            country: "United Kingdom",
            countryAr: "المملكة المتحدة",
            flag: "🇬🇧",
            language: "English",
            languageAr: "الإنجليزية",
            genre: "Live News · Cam",
            city: "London",
            exclusive: false,
            streamURL: "https://linear901-oo-hls0-prd-gtm.delivery.skycdp.com/17501/sde-fast-skynews/master.m3u8",
            webcamURL: "https://linear901-oo-hls0-prd-gtm.delivery.skycdp.com/17501/sde-fast-skynews/master.m3u8"
        ),
        // MARK: - Egypt
        RadioStation(
            id: "eg-1",
            name: "OM Kalthom",
            nameAr: "OM Kalthom",
            country: "Egypt",
            countryAr: "مصر",
            flag: "🇪🇬",
            language: "Arabic",
            languageAr: "العربية",
            genre: "Arabic · Classics",
            city: "Cairo",
            exclusive: false,
            streamURL: "https://stream.zeno.fm/zsgrfxg71s8uv"
        ),
        RadioStation(
            id: "eg-2",
            name: "إذاعة مشاري العفاسي",
            nameAr: "إذاعة مشاري العفاسي",
            country: "Egypt",
            countryAr: "مصر",
            flag: "🇪🇬",
            language: "Arabic",
            languageAr: "العربية",
            genre: "Live Radio",
            city: "Cairo",
            exclusive: false,
            streamURL: "https://qurango.net/radio/mishary_alafasi"
        ),
        RadioStation(
            id: "eg-3",
            name: "Nogoum FM",
            nameAr: "Nogoum FM",
            country: "Egypt",
            countryAr: "مصر",
            flag: "🇪🇬",
            language: "Arabic",
            languageAr: "العربية",
            genre: "Live Radio",
            city: "Cairo",
            exclusive: false,
            streamURL: "https://stream-159.zeno.fm/qb1zvsykm98uv?zt=eyJhbGciOiJIUzI1NiJ9.eyJzdHJlYW0iOiJxYjF6dnN5a205OHV2IiwiaG9zdCI6InN0cmVhbS0xNTkuemVuby5mbSIsInJ0dGwiOjUsImp0aSI6Ild2WTItbVhJU2Z5VlBEOHc3a2J1X0EiLCJpYXQiOjE3NzA5ODcyOTUsImV4cCI6MTc3MDk4NzM1NX0.ob8jdjoAgAzIcrxMk5b127wgaxpnJHEASSChnE5v5ro"
        ),
        RadioStation(
            id: "eg-4",
            name: "إذاعة ياسر الدوسري",
            nameAr: "إذاعة ياسر الدوسري",
            country: "Egypt",
            countryAr: "مصر",
            flag: "🇪🇬",
            language: "Arabic",
            languageAr: "العربية",
            genre: "Live Radio",
            city: "Cairo",
            exclusive: false,
            streamURL: "https://qurango.net/radio/yasser_aldosari"
        ),
        // MARK: - France
        RadioStation(
            id: "fr-1",
            name: "RTL",
            nameAr: "RTL",
            country: "France",
            countryAr: "فرنسا",
            flag: "🇫🇷",
            language: "French",
            languageAr: "الفرنسية",
            genre: "Généraliste",
            city: "Paris",
            exclusive: false,
            streamURL: "https://live.m6radio.quortex.io/webM89Hc99XApzgfhXNX8ASN5/grouprtl/national/short/audio-64000/index.m3u8"
        ),
        RadioStation(
            id: "fr-2",
            name: "Europe 1",
            nameAr: "Europe 1",
            country: "France",
            countryAr: "فرنسا",
            flag: "🇫🇷",
            language: "French",
            languageAr: "الفرنسية",
            genre: "Génaraliste",
            city: "Paris",
            exclusive: false,
            streamURL: "https://europe1.lmn.fm/europe1.mp3"
        ),
        RadioStation(
            id: "fr-3",
            name: "RMC Info Talk Sport",
            nameAr: "RMC Info Talk Sport",
            country: "France",
            countryAr: "فرنسا",
            flag: "🇫🇷",
            language: "French",
            languageAr: "الفرنسية",
            genre: "Sports News",
            city: "Paris",
            exclusive: false,
            streamURL: "https://audio.bfmtv.com/rmcradio_128.mp3?aw_0_1st.playerId=RMC_audio_web&aggregator=RMC_audio_web"
        ),
        // MARK: - Germany
        RadioStation(
            id: "de-1",
            name: "MANGORADIO",
            nameAr: "MANGORADIO",
            country: "Germany",
            countryAr: "ألمانيا",
            flag: "🇩🇪",
            language: "English",
            languageAr: "الإنجليزية",
            genre: "Music · Variety",
            city: "Berlin",
            exclusive: false,
            streamURL: "https://mangoradio.stream.laut.fm/mangoradio"
        ),
        RadioStation(
            id: "de-2",
            name: "SWR3",
            nameAr: "SWR3",
            country: "Germany",
            countryAr: "ألمانيا",
            flag: "🇩🇪",
            language: "German",
            languageAr: "الألمانية",
            genre: "News · Pop",
            city: "Berlin",
            exclusive: false,
            streamURL: "https://liveradio.swr.de/sw282p3/swr3/play.mp3"
        ),
        RadioStation(
            id: "de-3",
            name: "Deutschlandfunk | DLF | MP3 128k",
            nameAr: "Deutschlandfunk | DLF | MP3 128k",
            country: "Germany",
            countryAr: "ألمانيا",
            flag: "🇩🇪",
            language: "German",
            languageAr: "الألمانية",
            genre: "Culture · Information",
            city: "Berlin",
            exclusive: false,
            streamURL: "https://st01.sslstream.dlf.de/dlf/01/128/mp3/stream.mp3?aggregator=web"
        ),
        // MARK: - Spain
        RadioStation(
            id: "es-1",
            name: "RNE Radio Nacional",
            nameAr: "RNE Radio Nacional",
            country: "Spain",
            countryAr: "إسبانيا",
            flag: "🇪🇸",
            language: "Spanish",
            languageAr: "الإسبانية",
            genre: "Actualidad · Cultura",
            city: "Madrid",
            exclusive: false,
            streamURL: "https://rtvelivestream.rtve.es/rtvesec/rne/rne_r1_main.m3u8"
        ),
        RadioStation(
            id: "es-2",
            name: "LOS40 Classic",
            nameAr: "LOS40 Classic",
            country: "Spain",
            countryAr: "إسبانيا",
            flag: "🇪🇸",
            language: "Spanish",
            languageAr: "الإسبانية",
            genre: "Pop Rock",
            city: "Madrid",
            exclusive: false,
            streamURL: "https://playerservices.streamtheworld.com/api/livestream-redirect/LOS40_CLASSIC.mp3"
        ),
        RadioStation(
            id: "es-3",
            name: "Radio Nacional de España - Radio 5 Todo noticias",
            nameAr: "Radio Nacional de España - Radio 5 Todo noticias",
            country: "Spain",
            countryAr: "إسبانيا",
            flag: "🇪🇸",
            language: "Spanish",
            languageAr: "الإسبانية",
            genre: "News · Talk",
            city: "Madrid",
            exclusive: false,
            streamURL: "https://d131.rndfnk.com/star/crtve/rne5/main/mp3/128/stream.mp3?aggregator=tunein&cid=01GEP4MW5CAHPYP1EXHVKWFJ8W&sid=2OeE42hivuba6dTGvjnMGjKByQe&token=cdczXcnimVx4AY4iamqYbTMdu3cK7oBxmS2UQN9cWc0&tvf=pdPcDBxuVxdkMTMxLnJuZGZuay5jb20"
        ),
        // MARK: - Italy
        RadioStation(
            id: "it-1",
            name: "Radio Armisa",
            nameAr: "Radio Armisa",
            country: "Italy",
            countryAr: "إيطاليا",
            flag: "🇮🇹",
            language: "English",
            languageAr: "الإنجليزية",
            genre: "Anni 80 · Anni 90",
            city: "Rome",
            exclusive: false,
            streamURL: "https://onair.armisa.it/listen/armisa/radio.mp3"
        ),
        RadioStation(
            id: "it-2",
            name: "Radio Italia Solo Musica Italiana",
            nameAr: "Radio Italia Solo Musica Italiana",
            country: "Italy",
            countryAr: "إيطاليا",
            flag: "🇮🇹",
            language: "Italian",
            languageAr: "الإيطالية",
            genre: "Italian Pop",
            city: "Rome",
            exclusive: false,
            streamURL: "https://radioitaliasmi.akamaized.net/hls/live/2093120/RISMI/stream01/streamPlaylist.m3u8"
        ),
        RadioStation(
            id: "it-3",
            name: "Virgin Radio Italy",
            nameAr: "Virgin Radio Italy",
            country: "Italy",
            countryAr: "إيطاليا",
            flag: "🇮🇹",
            language: "Italian",
            languageAr: "الإيطالية",
            genre: "Alternative Rock · Classic Rock",
            city: "Rome",
            exclusive: false,
            streamURL: "https://icy.unitedradio.it/Virgin.mp3"
        ),
    ]
}
