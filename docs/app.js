(() => {
  "use strict";

  const EXCLUSIVE_COUNTRIES = ["Jordan", "United States", "Turkey"];
  const STORAGE_KEYS = {
    favorites: "wavetune_ios_favorites",
    saved: "wavetune_ios_saved_stations",
    custom: "wavetune_ios_custom_stations"
  };

  const RADIO_BROWSER_MIRRORS = [
    "https://all.api.radio-browser.info",
    "https://de1.api.radio-browser.info",
    "https://at1.api.radio-browser.info"
  ];

  const SEARCH_SCOPES = [
    { id: "all", label: "All" },
    { id: "name", label: "Name" },
    { id: "country", label: "Country" },
    { id: "language", label: "Language" }
  ];

  const QUICK_SEARCHES = [
    { label: "Quran", query: "Quran" },
    { label: "Arabic", query: "Arabic" },
    { label: "Jordan", query: "Jordan" },
    { label: "Turkish", query: "Turkish" },
    { label: "News", query: "News" },
    { label: "Sports", query: "Sports" },
    { label: "Talk", query: "Talk" },
    { label: "BBC", query: "BBC" }
  ];

  const GENRES = [
    { label: "Pop", query: "pop" },
    { label: "Country", query: "country" },
    { label: "Rock", query: "rock" },
    { label: "Jazz", query: "jazz" },
    { label: "Classical", query: "classical" },
    { label: "Hip Hop", query: "hiphop" },
    { label: "R&B", query: "rnb" },
    { label: "Chill", query: "chill" },
    { label: "Dance", query: "dance" },
    { label: "Electronic", query: "electronic" },
    { label: "Oldies", query: "oldies" },
    { label: "80s", query: "80s" },
    { label: "90s", query: "90s" },
    { label: "Blues", query: "blues" },
    { label: "Reggae", query: "reggae" },
    { label: "Folk", query: "folk" },
    { label: "Ambient", query: "ambient" },
    { label: "Latin", query: "latin" },
    { label: "Acoustic", query: "acoustic" },
    { label: "Top 40", query: "top 40" }
  ];

  const COUNTRY_PRESETS = [
    { name: "Jordan", flag: "🇯🇴" },
    { name: "United States", flag: "🇺🇸" },
    { name: "Turkey", flag: "🇹🇷" },
    { name: "UAE", flag: "🇦🇪" },
    { name: "Saudi Arabia", flag: "🇸🇦" },
    { name: "Lebanon", flag: "🇱🇧" },
    { name: "Egypt", flag: "🇪🇬" },
    { name: "United Kingdom", flag: "🇬🇧" },
    { name: "France", flag: "🇫🇷" },
    { name: "Germany", flag: "🇩🇪" },
    { name: "Custom", flag: "📻" }
  ];

  const TAB_TITLES = ["Exclusive", "Countries", "Languages", "Favorites", "Online Search"];

  const ICONS = {
    heartFilled: `<svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 21.2l-1.4-1.3C5.4 15.2 2 12.1 2 8.2A5.2 5.2 0 017.2 3c1.8 0 3.5.9 4.8 2.3A6.4 6.4 0 0116.8 3 5.2 5.2 0 0122 8.2c0 3.9-3.4 7-8.6 11.7L12 21.2z"/></svg>`,
    heartOutline: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"><path d="M12 20.6l-1.2-1.1C5.6 14.9 2.5 12 2.5 8.4A4.7 4.7 0 017.2 3.7c1.6 0 3.2.8 4.8 2.4 1.6-1.6 3.2-2.4 4.8-2.4a4.7 4.7 0 014.7 4.7c0 3.6-3.1 6.5-8.3 11.1L12 20.6z"/></svg>`,
    playCircle: `<svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 2a10 10 0 100 20 10 10 0 000-20zm-2 14.2V7.8l7 4.2-7 4.2z"/></svg>`,
    pauseCircle: `<svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 2a10 10 0 100 20 10 10 0 000-20zm-1.5 14H8.2V8h2.3v8zm5.3 0h-2.3V8h2.3v8z"/></svg>`,
    playSolid: `<svg viewBox="0 0 24 24" fill="currentColor"><path d="M7 4.8v14.4L19 12 7 4.8z"/></svg>`,
    pauseSolid: `<svg viewBox="0 0 24 24" fill="currentColor"><path d="M6.5 4h4v16h-4V4zm7 0h4v16h-4V4z"/></svg>`,
    videoFilled: `<svg viewBox="0 0 24 24" fill="currentColor"><path d="M3 6.5A2.5 2.5 0 015.5 4h8A2.5 2.5 0 0116 6.5v11a2.5 2.5 0 01-2.5 2.5h-8A2.5 2.5 0 013 17.5v-11zm14.5 3.1l3.6-2.4A1 1 0 0122.7 8v8a1 1 0 01-1.6.8l-3.6-2.4V9.6z"/></svg>`,
    videoOutline: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"><rect x="2.8" y="5.5" width="12.4" height="13" rx="2.3"/><path d="M15.2 10l5.6-3.2v10.4L15.2 14z"/></svg>`,
    trash: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"><path d="M3.5 6.5h17M9 6.5V4.5a1 1 0 011-1h4a1 1 0 011 1v2M6.5 6.5l1 13a1.5 1.5 0 001.5 1.4h6a1.5 1.5 0 001.5-1.4l1-13M10 11v5M14 11v5"/></svg>`,
    plusCircle: `<svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 2a10 10 0 100 20 10 10 0 000-20zm4.5 11H13v3.5a1 1 0 11-2 0V13H7.5a1 1 0 110-2H11V7.5a1 1 0 112 0V11h3.5a1 1 0 110 2z"/></svg>`,
    searchCircle: `<svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 2a10 10 0 100 20 10 10 0 000-20zm4.4 15.8l-2.9-2.9a4.6 4.6 0 111.1-1.1l2.9 2.9a.75.75 0 11-1.1 1.1zM10.7 7.6a3.1 3.1 0 100 6.2 3.1 3.1 0 000-6.2z"/></svg>`,
    chevronRight: `<svg class="chevron" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M9 5l7 7-7 7"/></svg>`,
    waveform: `<span class="waveform" aria-label="Playing"><span></span><span></span><span></span><span></span></span>`,
    antenna: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"><circle cx="12" cy="12" r="2.2" fill="currentColor"/><path d="M7.8 16.2a6 6 0 010-8.4M16.2 7.8a6 6 0 010 8.4M4.9 19.1a10 10 0 010-14.2M19.1 4.9a10 10 0 010 14.2"/></svg>`,
    exportDoc: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 16V4M7 9l5-5 5 5M4 17v2a2 2 0 002 2h12a2 2 0 002-2v-2"/></svg>`,
    importDoc: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 4v12M7 11l5 5 5-5M4 17v2a2 2 0 002 2h12a2 2 0 002-2v-2"/></svg>`,
    globe: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><circle cx="12" cy="12" r="9.5"/><path d="M2.5 12h19M12 2.5a14 14 0 010 19M12 2.5a14 14 0 000 19"/></svg>`,
    wifiOff: `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"><path d="M2 8.5a15.5 15.5 0 0112-3.7M22 8.5a15.5 15.5 0 00-4-2.5M5.5 12.2a10 10 0 017-2.7M18.5 12.2a10 10 0 00-2-1.4M9 15.8a5 5 0 016 0M12 19.5h.01M3 3l18 18"/></svg>`
  };

  const state = {
    catalog: [],
    favoriteIDs: new Set(),
    savedStations: [],
    customStations: [],
    selectedTab: 0,
    searchText: "",
    selectedExclusiveCountry: "ALL",
    selectedCountry: "ALL",
    selectedLanguage: "ALL",
    onlineQuery: "",
    onlineScope: "all",
    onlineResults: [],
    onlineSearching: false,
    onlineHasSearched: false,
    onlineError: null,
    onlineAbort: null,
    currentStation: null,
    currentQueue: [],
    isPlaying: false,
    isBuffering: false,
    statusMessage: "",
    sleepTimerMinutes: 0,
    sleepTimeoutId: null,
    carModeOpen: false,
    carRegion: "ALL",
    selectedAddCountry: "Jordan",
    wasPlayingBeforeVideo: false,
    webcamStation: null,
    audioHls: null,
    videoHls: null,
    wakeLock: null,
    swStatus: "Checking...",
    hlsPromise: null
  };

  const el = {
    audio: document.getElementById("radio-audio"),
    warningBanner: document.getElementById("warning-banner"),
    warningBannerText: document.getElementById("warning-banner-text"),
    navTitle: document.getElementById("nav-title"),
    localSearchWrap: document.getElementById("local-search-wrap"),
    localSearchInput: document.getElementById("local-search-input"),
    localSearchClear: document.getElementById("local-search-clear"),
    onlineSearchForm: document.getElementById("online-search-form"),
    onlineSearchInput: document.getElementById("online-search-input"),
    onlineSearchClear: document.getElementById("online-search-clear"),
    onlineSearchGo: document.getElementById("online-search-go"),
    filterStrip: document.getElementById("filter-strip"),
    contentScroll: document.getElementById("content-scroll"),
    miniPlayer: document.getElementById("mini-player"),
    miniFlag: document.getElementById("mini-flag"),
    miniInfo: document.getElementById("mini-info"),
    miniTitle: document.getElementById("mini-title"),
    miniStatus: document.getElementById("mini-status"),
    miniCamBtn: document.getElementById("mini-cam-btn"),
    miniSleepBtn: document.getElementById("mini-sleep-btn"),
    miniPlayBtn: document.getElementById("mini-play-btn"),
    sleepMenu: document.getElementById("sleep-menu"),
    importFileInput: document.getElementById("import-file-input"),
    carMode: document.getElementById("car-mode"),
    carFlag: document.getElementById("car-flag"),
    carName: document.getElementById("car-name"),
    carSub: document.getElementById("car-sub"),
    carStatus: document.getElementById("car-status"),
    carStatusText: document.getElementById("car-status-text"),
    carPlayBtn: document.getElementById("car-play-btn"),
    carFavBtn: document.getElementById("car-fav-btn"),
    carFavIcon: document.getElementById("car-fav-icon"),
    carFavLabel: document.getElementById("car-fav-label"),
    addSheet: document.getElementById("add-station-sheet"),
    addForm: document.getElementById("add-station-form"),
    addUrlInput: document.getElementById("add-url-input"),
    addPasteBtn: document.getElementById("add-paste-btn"),
    addNameInput: document.getElementById("add-name-input"),
    addGenreInput: document.getElementById("add-genre-input"),
    addLangInput: document.getElementById("add-lang-input"),
    addCountryPills: document.getElementById("add-country-pills"),
    addCamInput: document.getElementById("add-cam-input"),
    addFavToggle: document.getElementById("add-fav-toggle"),
    addPlayToggle: document.getElementById("add-play-toggle"),
    addError: document.getElementById("add-error"),
    addSubmitBtn: document.getElementById("add-submit-btn"),
    camSheet: document.getElementById("cam-sheet"),
    camTitle: document.getElementById("cam-title"),
    camBody: document.getElementById("cam-body"),
    helpSheet: document.getElementById("help-sheet"),
    diagCard: document.getElementById("diag-card"),
    alertBackdrop: document.getElementById("alert-backdrop"),
    alertTitle: document.getElementById("alert-title"),
    alertMessage: document.getElementById("alert-message"),
    alertOkBtn: document.getElementById("alert-ok-btn")
  };

  // --- Helpers ---
  function escapeHtml(str) {
    return String(str ?? "")
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;")
      .replace(/'/g, "&#39;");
  }

  function hasWebcam(station) {
    if (!station || !station.webcamURL) return false;
    try {
      const u = new URL(station.webcamURL.trim());
      return u.protocol === "https:" || u.protocol === "http:";
    } catch {
      return false;
    }
  }

  function isDirectVideoWebcam(station) {
    if (!station || !station.webcamURL) return false;
    const lower = station.webcamURL.toLowerCase();
    return lower.includes(".m3u8") || lower.includes(".mp4") || lower.includes(".mov");
  }

  function allAvailableStations() {
    return [...state.customStations, ...state.catalog];
  }

  function getFavoriteStations() {
    const seen = new Set();
    const result = [];
    for (const st of [...state.customStations, ...state.catalog, ...state.savedStations]) {
      if (state.favoriteIDs.has(st.id) && !seen.has(st.id)) {
        seen.add(st.id);
        result.push(st);
      }
    }
    return result;
  }

  function getCountries() {
    return Array.from(new Set(allAvailableStations().map((s) => s.country))).sort();
  }

  function getLanguages() {
    return Array.from(new Set(allAvailableStations().map((s) => s.language))).sort();
  }

  function matchesLocalSearch(station) {
    if (!state.searchText) return true;
    const q = state.searchText.toLowerCase();
    return (
      station.name.toLowerCase().includes(q) ||
      station.country.toLowerCase().includes(q) ||
      station.genre.toLowerCase().includes(q)
    );
  }

  function isFavorite(station) {
    return Boolean(station && state.favoriteIDs.has(station.id));
  }

  function showAlert(title, message) {
    el.alertTitle.textContent = title;
    el.alertMessage.textContent = message;
    el.alertBackdrop.classList.remove("hidden");
  }

  function setWarning(message) {
    if (!message) {
      el.warningBanner.classList.add("hidden");
      el.warningBannerText.textContent = "";
      return;
    }
    el.warningBannerText.textContent = message;
    el.warningBanner.classList.remove("hidden");
  }

  // --- Persistence ---
  function loadPersisted() {
    try {
      const favRaw = localStorage.getItem(STORAGE_KEYS.favorites);
      if (favRaw) {
        const arr = JSON.parse(favRaw);
        if (Array.isArray(arr)) state.favoriteIDs = new Set(arr);
      }
    } catch {}
    try {
      const savedRaw = localStorage.getItem(STORAGE_KEYS.saved);
      if (savedRaw) {
        const arr = JSON.parse(savedRaw);
        if (Array.isArray(arr)) state.savedStations = arr;
      }
    } catch {}
    try {
      const customRaw = localStorage.getItem(STORAGE_KEYS.custom);
      if (customRaw) {
        const arr = JSON.parse(customRaw);
        if (Array.isArray(arr)) state.customStations = arr;
      }
    } catch {}
  }

  function persistFavorites() {
    try {
      localStorage.setItem(STORAGE_KEYS.favorites, JSON.stringify(Array.from(state.favoriteIDs)));
      localStorage.setItem(STORAGE_KEYS.saved, JSON.stringify(state.savedStations));
    } catch {}
  }

  function persistCustomStations() {
    try {
      localStorage.setItem(STORAGE_KEYS.custom, JSON.stringify(state.customStations));
    } catch {}
  }

  function toggleFavorite(station) {
    if (!station) return;
    if (state.favoriteIDs.has(station.id)) {
      state.favoriteIDs.delete(station.id);
    } else {
      state.favoriteIDs.add(station.id);
      const isCatalog = state.catalog.some((s) => s.id === station.id);
      const isCustom = state.customStations.some((s) => s.id === station.id);
      if (!isCatalog && !isCustom && !state.savedStations.some((s) => s.id === station.id)) {
        state.savedStations.push(station);
      }
    }
    persistFavorites();
    render();
  }

  function addCustomStation(station, addToFavs) {
    state.customStations.unshift(station);
    persistCustomStations();
    if (addToFavs) {
      state.favoriteIDs.add(station.id);
      persistFavorites();
    }
    render();
  }

  function removeCustomStation(station) {
    state.customStations = state.customStations.filter((s) => s.id !== station.id);
    state.savedStations = state.savedStations.filter((s) => s.id !== station.id);
    state.favoriteIDs.delete(station.id);
    persistCustomStations();
    persistFavorites();

    if (state.currentStation && state.currentStation.id === station.id) {
      stopPlayback("Removed");
    }
    render();
  }

  // --- HLS Loader (only needed on browsers without native HLS like desktop Chrome) ---
  function loadHlsLibrary() {
    if (window.Hls) return Promise.resolve(window.Hls);
    if (state.hlsPromise) return state.hlsPromise;
    state.hlsPromise = new Promise((resolve, reject) => {
      const script = document.createElement("script");
      script.src = "https://cdn.jsdelivr.net/npm/hls.js@1.5.17/dist/hls.min.js";
      script.async = true;
      script.onload = () => resolve(window.Hls);
      script.onerror = () => reject(new Error("HLS.js failed to load"));
      document.head.appendChild(script);
    });
    return state.hlsPromise;
  }

  function destroyAudioHls() {
    if (state.audioHls) {
      state.audioHls.destroy();
      state.audioHls = null;
    }
  }

  function destroyVideoHls() {
    if (state.videoHls) {
      state.videoHls.destroy();
      state.videoHls = null;
    }
  }

  // --- Audio Playback & Media Session (Lock Screen + CarPlay Now Playing) ---
  function updateMediaSession(station) {
    if (!("mediaSession" in navigator) || !station) return;
    try {
      navigator.mediaSession.metadata = new MediaMetadata({
        title: station.name,
        artist: `${station.flag} ${station.country} · ${station.genre}`,
        album: "WaveTune Radio Osa",
        artwork: [
          { src: new URL("./apple-touch-icon.png", window.location.href).href, sizes: "180x180", type: "image/png" },
          { src: new URL("./icon-192.png", window.location.href).href, sizes: "192x192", type: "image/png" },
          { src: new URL("./icon-512.png", window.location.href).href, sizes: "512x512", type: "image/png" }
        ]
      });
      navigator.mediaSession.playbackState = state.isPlaying ? "playing" : "paused";
    } catch {}
  }

  function setupMediaSessionHandlers() {
    if (!("mediaSession" in navigator)) return;
    const bind = (action, fn) => {
      try {
        navigator.mediaSession.setActionHandler(action, fn);
      } catch {}
    };
    // Clear seek handlers so CarPlay Now Playing shows clean Previous / Next station controls.
    bind("seekforward", null);
    bind("seekbackward", null);
    bind("seekto", null);

    bind("play", () => {
      if (state.currentStation && !state.isPlaying) {
        resumePlayback();
      } else if (!state.currentStation) {
        const first = allAvailableStations()[0];
        if (first) playStation(first, allAvailableStations());
      }
    });
    bind("pause", () => pausePlayback("Paused"));
    bind("stop", () => stopPlayback("Stopped"));
    bind("nexttrack", () => skipStation(1));
    bind("previoustrack", () => skipStation(-1));
  }

  function startAudioStream(station) {
    destroyAudioHls();
    setWarning(null);

    const url = station.streamURL;
    if (window.location.protocol === "https:" && url.toLowerCase().startsWith("http://")) {
      state.isPlaying = false;
      state.isBuffering = false;
      state.statusMessage = "HTTP stream blocked on HTTPS";
      setWarning("This station uses http://, which Safari blocks on HTTPS pages. Try an HTTPS stream.");
      renderPlayerUI();
      return;
    }

    const isHls = url.toLowerCase().includes(".m3u8");
    const nativeHls = el.audio.canPlayType("application/vnd.apple.mpegurl");

    el.audio.pause();
    el.audio.removeAttribute("src");
    el.audio.load();

    if (isHls && !nativeHls) {
      loadHlsLibrary()
        .then((Hls) => {
          if (!state.currentStation || state.currentStation.id !== station.id) return;
          if (Hls && Hls.isSupported()) {
            const hls = new Hls({ enableWorker: true });
            state.audioHls = hls;
            hls.loadSource(url);
            hls.attachMedia(el.audio);
            hls.on(Hls.Events.MANIFEST_PARSED, () => {
              el.audio.play().catch(handlePlayError);
            });
            hls.on(Hls.Events.ERROR, (_e, data) => {
              if (data.fatal) {
                state.isPlaying = false;
                state.isBuffering = false;
                state.statusMessage = "Stream unavailable";
                renderPlayerUI();
              }
            });
          } else {
            el.audio.src = url;
            el.audio.play().catch(handlePlayError);
          }
        })
        .catch(() => {
          el.audio.src = url;
          el.audio.play().catch(handlePlayError);
        });
    } else {
      el.audio.src = url;
      el.audio.play().catch(handlePlayError);
    }
  }

  function handlePlayError(err) {
    state.isPlaying = false;
    state.isBuffering = false;
    state.statusMessage = err && err.name === "NotAllowedError" ? "Tap Play to start" : "Stream unavailable";
    renderPlayerUI();
  }

  function playStation(station, queue = null) {
    if (!station) return;
    if (Array.isArray(queue) && queue.length > 0) {
      state.currentQueue = queue;
    }
    if (state.currentStation && state.currentStation.id === station.id) {
      togglePlayPause();
      return;
    }
    state.currentStation = station;
    state.isBuffering = true;
    state.isPlaying = false;
    state.statusMessage = "Connecting...";
    updateMediaSession(station);
    render();
    startAudioStream(station);
  }

  function resumePlayback() {
    if (!state.currentStation) return;
    state.isBuffering = true;
    state.statusMessage = "Connecting...";
    renderPlayerUI();
    if (!el.audio.src && !state.audioHls) {
      startAudioStream(state.currentStation);
    } else {
      el.audio.play().catch(() => startAudioStream(state.currentStation));
    }
  }

  function pausePlayback(msg = "Paused") {
    el.audio.pause();
    state.isPlaying = false;
    state.isBuffering = false;
    state.statusMessage = msg;
    if (state.currentStation) updateMediaSession(state.currentStation);
    render();
  }

  function stopPlayback(msg = "Stopped") {
    destroyAudioHls();
    el.audio.pause();
    el.audio.removeAttribute("src");
    el.audio.load();
    state.isPlaying = false;
    state.isBuffering = false;
    state.statusMessage = msg;
    if (state.currentStation) updateMediaSession(state.currentStation);
    render();
  }

  function togglePlayPause() {
    if (!state.currentStation) {
      const first = allAvailableStations()[0];
      if (first) playStation(first, allAvailableStations());
      return;
    }
    if (state.isPlaying || state.isBuffering) {
      pausePlayback("Paused");
    } else {
      resumePlayback();
    }
  }

  function skipStation(delta, overrideList = null) {
    const list = overrideList && overrideList.length
      ? overrideList
      : (state.currentQueue.length ? state.currentQueue : allAvailableStations());
    if (!list.length) return;
    const idx = state.currentStation
      ? list.findIndex((s) => s.id === state.currentStation.id)
      : -1;
    const nextIdx = idx === -1 ? 0 : (idx + delta + list.length) % list.length;
    playStation(list[nextIdx], list);
  }

  function bindAudioEvents() {
    el.audio.addEventListener("playing", () => {
      state.isPlaying = true;
      state.isBuffering = false;
      state.statusMessage = "LIVE";
      setupMediaSessionHandlers();
      if (state.currentStation) updateMediaSession(state.currentStation);
      render();
    });
    el.audio.addEventListener("waiting", () => {
      if (state.currentStation && !el.audio.paused) {
        state.isBuffering = true;
        state.statusMessage = "Buffering...";
        renderPlayerUI();
      }
    });
    el.audio.addEventListener("pause", () => {
      if (!state.isBuffering) {
        state.isPlaying = false;
        if (state.currentStation && state.statusMessage === "LIVE") {
          state.statusMessage = "Paused";
        }
        if (state.currentStation) updateMediaSession(state.currentStation);
        render();
      }
    });
    el.audio.addEventListener("error", () => {
      if (state.currentStation && el.audio.getAttribute("src")) {
        state.isPlaying = false;
        state.isBuffering = false;
        state.statusMessage = "Stream offline";
        render();
      }
    });
  }

  // --- Sleep Timer ---
  function setSleepTimer(minutes) {
    if (state.sleepTimeoutId) {
      clearTimeout(state.sleepTimeoutId);
      state.sleepTimeoutId = null;
    }
    state.sleepTimerMinutes = minutes;
    if (minutes > 0) {
      state.sleepTimeoutId = setTimeout(() => {
        state.sleepTimerMinutes = 0;
        state.sleepTimeoutId = null;
        pausePlayback("Sleep timer ended");
      }, minutes * 60 * 1000);
    }
    el.sleepMenu.classList.add("hidden");
    renderPlayerUI();
  }

  // --- Radio Browser API Search ---
  function flagEmojiFromCode(code) {
    const c = String(code || "").trim().toUpperCase();
    if (!/^[A-Z]{2}$/.test(c)) return "📻";
    return String.fromCodePoint(127397 + c.charCodeAt(0), 127397 + c.charCodeAt(1));
  }

  async function fetchRadioBrowser(params) {
    let lastErr = new Error("Search failed");
    for (const host of RADIO_BROWSER_MIRRORS) {
      const qs = new URLSearchParams({
        limit: "30",
        order: "clickcount",
        reverse: "true",
        hidebroken: "true",
        ...params
      });
      const url = `${host}/json/stations/search?${qs.toString()}`;
      try {
        const res = await fetch(url, { signal: state.onlineAbort?.signal });
        if (!res.ok) throw new Error(`HTTP ${res.status}`);
        return await res.json();
      } catch (err) {
        if (err.name === "AbortError") throw err;
        lastErr = err;
      }
    }
    throw lastErr;
  }

  function convertRadioBrowserDTO(dto, streamURL) {
    const cleanName = String(dto.name || "").replace(/\s+/g, " ").trim();
    const displayName = cleanName ? cleanName.slice(0, 64) : "Live Radio";
    const country = (dto.country || "").trim() || "International";
    const flag = flagEmojiFromCode(dto.countrycode);
    const rawLang = String(dto.language || "").split(",")[0].trim();
    const language = rawLang ? rawLang.charAt(0).toUpperCase() + rawLang.slice(1) : "Global";

    const tags = String(dto.tags || "")
      .split(",")
      .map((t) => t.trim())
      .filter(Boolean)
      .slice(0, 2)
      .map((t) => t.charAt(0).toUpperCase() + t.slice(1));
    let genre = tags.join(" · ");
    if (dto.bitrate && dto.bitrate > 0) {
      genre = genre ? `${genre} · ${dto.bitrate}k` : `${dto.bitrate}k`;
    }
    if (!genre) genre = "Online Radio";

    const city = (dto.state || "").trim() || country;
    const rawHome = String(dto.homepage || "").trim();
    const lowerHome = rawHome.toLowerCase();
    const lowerStream = streamURL.toLowerCase();
    let webcamURL = null;
    if (lowerStream.includes(".mp4") || lowerStream.includes(".mov")) {
      webcamURL = streamURL;
    } else if (
      (lowerHome.startsWith("https://") || lowerHome.startsWith("http://")) &&
      ["webcam", "studio", "youtube.com", "youtu.be", "twitch.tv", "live-tv", "diretta"].some((k) =>
        lowerHome.includes(k)
      )
    ) {
      webcamURL = rawHome;
    }

    return {
      id: `rb-${dto.stationuuid}`,
      name: displayName,
      nameAr: displayName,
      country,
      countryAr: country,
      flag,
      language,
      languageAr: language,
      genre,
      city,
      exclusive: false,
      streamURL,
      webcamURL
    };
  }

  async function runOnlineSearch(query = state.onlineQuery, scope = state.onlineScope) {
    const trimmed = query.trim();
    if (state.onlineAbort) {
      state.onlineAbort.abort();
      state.onlineAbort = null;
    }
    state.onlineQuery = query;
    state.onlineScope = scope;
    el.onlineSearchInput.value = query;
    el.onlineSearchClear.classList.toggle("hidden", !query);

    if (!trimmed) {
      state.onlineResults = [];
      state.onlineSearching = false;
      state.onlineError = null;
      state.onlineHasSearched = false;
      render();
      return;
    }

    state.onlineAbort = new AbortController();
    state.onlineSearching = true;
    state.onlineError = null;
    state.onlineHasSearched = true;
    render();

    try {
      let combined = [];
      if (scope === "name") {
        combined = await fetchRadioBrowser({ name: trimmed });
      } else if (scope === "country") {
        combined = await fetchRadioBrowser({ country: trimmed });
      } else if (scope === "language") {
        combined = await fetchRadioBrowser({ language: trimmed });
      } else {
        const [byName, byTag] = await Promise.all([
          fetchRadioBrowser({ name: trimmed }).catch(() => []),
          fetchRadioBrowser({ tag: trimmed }).catch(() => [])
        ]);
        combined = [...byName, ...byTag];
        if (combined.length < 5) {
          const byCountry = await fetchRadioBrowser({ country: trimmed }).catch(() => []);
          combined = [...combined, ...byCountry];
        }
        if (combined.length === 0) {
          combined = await fetchRadioBrowser({ name: trimmed });
        }
      }

      const seen = new Set();
      const stations = [];
      for (const dto of combined) {
        const raw = ((dto.url_resolved || "").trim() || (dto.url || "").trim());
        const lower = raw.toLowerCase();
        if (!lower.startsWith("https://") && !lower.startsWith("http://")) continue;
        if (seen.has(lower)) continue;
        seen.add(lower);
        stations.push(convertRadioBrowserDTO(dto, raw));
        if (stations.length >= 40) break;
      }

      // Prefer HTTPS streams first on HTTPS web pages
      if (window.location.protocol === "https:") {
        stations.sort((a, b) => {
          const aHttps = a.streamURL.toLowerCase().startsWith("https://") ? 0 : 1;
          const bHttps = b.streamURL.toLowerCase().startsWith("https://") ? 0 : 1;
          return aHttps - bHttps;
        });
      }

      state.onlineResults = stations;
      state.onlineSearching = false;
      render();
    } catch (err) {
      if (err.name === "AbortError") return;
      state.onlineResults = [];
      state.onlineSearching = false;
      state.onlineError = "Unable to search right now. Check your internet connection and try again.";
      render();
    }
  }

  // --- Google Drive Backup Export / Import (100% iOS Schema Compatible) ---
  async function exportFavoritesBackup() {
    const payload = {
      appName: "WaveTune Radio Osa",
      version: 1,
      exportedAt: new Date().toISOString(),
      favoriteIDs: Array.from(state.favoriteIDs).sort(),
      favoriteStations: getFavoriteStations(),
      customStations: state.customStations
    };
    const json = JSON.stringify(payload, null, 2);
    const filename = "WaveTuneRadioOsa_Favorites.json";
    const blob = new Blob([json], { type: "application/json" });

    // On iPhone Safari, Web Share Sheet lets users tap "Save to Files" -> Google Drive
    if (navigator.canShare && typeof File !== "undefined") {
      try {
        const file = new File([blob], filename, { type: "application/json" });
        if (navigator.canShare({ files: [file] })) {
          await navigator.share({
            files: [file],
            title: "WaveTune Radio Osa Favorites Backup"
          });
          showAlert(
            "Export Complete",
            "Your favorites and custom stations are ready. Choose Save to Files → Google Drive to store them in the cloud."
          );
          return;
        }
      } catch (err) {
        if (err && err.name === "AbortError") return;
      }
    }

    const url = URL.createObjectURL(blob);
    const a = document.createElement("a");
    a.href = url;
    a.download = filename;
    document.body.appendChild(a);
    a.click();
    a.remove();
    setTimeout(() => URL.revokeObjectURL(url), 1000);

    showAlert(
      "Export Complete",
      "WaveTuneRadioOsa_Favorites.json downloaded. Save it into Google Drive from the Files app."
    );
  }

  function parseBackupJson(rawText) {
    const parsed = JSON.parse(rawText);
    if (Array.isArray(parsed)) {
      return {
        favoriteIDs: parsed.map((s) => s.id).filter(Boolean),
        favoriteStations: parsed,
        customStations: parsed.filter((s) => String(s.id || "").startsWith("custom-"))
      };
    }
    if (parsed && (Array.isArray(parsed.favoriteIDs) || Array.isArray(parsed.favoriteStations) || Array.isArray(parsed.customStations))) {
      return {
        favoriteIDs: Array.isArray(parsed.favoriteIDs) ? parsed.favoriteIDs : [],
        favoriteStations: Array.isArray(parsed.favoriteStations) ? parsed.favoriteStations : [],
        customStations: Array.isArray(parsed.customStations) ? parsed.customStations : []
      };
    }
    throw new Error("The selected file is not a valid WaveTune Radio Osa favorites backup.");
  }

  function handleImportFile(file) {
    if (!file) return;
    const reader = new FileReader();
    reader.onload = () => {
      try {
        const payload = parseBackupJson(String(reader.result || ""));
        let customAdded = 0;
        for (const st of payload.customStations) {
          if (!st || !st.id || !st.streamURL) continue;
          const lower = st.streamURL.toLowerCase();
          if (!state.customStations.some((c) => c.id === st.id || c.streamURL.toLowerCase() === lower)) {
            state.customStations.push(st);
            customAdded++;
          }
        }

        const catalogIDs = new Set(state.catalog.map((s) => s.id));
        const customIDs = new Set(state.customStations.map((s) => s.id));
        let favoritesAdded = 0;

        for (const st of payload.favoriteStations) {
          if (!st || !st.id) continue;
          if (!catalogIDs.has(st.id) && !customIDs.has(st.id) && !state.savedStations.some((s) => s.id === st.id)) {
            state.savedStations.push(st);
          }
          if (!state.favoriteIDs.has(st.id)) {
            state.favoriteIDs.add(st.id);
            favoritesAdded++;
          }
        }

        for (const id of payload.favoriteIDs) {
          if (id && !state.favoriteIDs.has(id)) {
            state.favoriteIDs.add(id);
            favoritesAdded++;
          }
        }

        persistCustomStations();
        persistFavorites();
        render();
        showAlert(
          "Import Complete",
          `Added ${favoritesAdded} favorite(s) and ${customAdded} custom station(s).`
        );
      } catch (err) {
        showAlert("Import Failed", err.message || "Could not read backup file.");
      }
    };
    reader.onerror = () => showAlert("Import Failed", "Could not read the selected file.");
    reader.readAsText(file);
  }

  // --- Car Mode + Wake Lock ---
  function getCarActiveList() {
    if (state.carRegion === "FAVORITES") return getFavoriteStations();
    if (state.carRegion === "ALL") return allAvailableStations();
    return state.catalog.filter((s) => s.exclusive && s.country === state.carRegion);
  }

  async function requestWakeLock() {
    if ("wakeLock" in navigator) {
      try {
        state.wakeLock = await navigator.wakeLock.request("screen");
      } catch {}
    }
  }

  function releaseWakeLock() {
    if (state.wakeLock) {
      state.wakeLock.release().catch(() => {});
      state.wakeLock = null;
    }
  }

  function openCarMode() {
    state.carModeOpen = true;
    el.carMode.classList.remove("hidden");
    requestWakeLock();
    renderCarMode();
  }

  function closeCarMode() {
    state.carModeOpen = false;
    el.carMode.classList.add("hidden");
    releaseWakeLock();
  }

  function renderCarMode() {
    if (!state.carModeOpen) return;
    document.querySelectorAll(".car-region-btn").forEach((btn) => {
      btn.classList.toggle("active", btn.dataset.region === state.carRegion);
    });
    const st = state.currentStation;
    el.carFlag.textContent = st ? st.flag : "📻";
    el.carName.textContent = st ? st.name : "Tap Play to Start";
    el.carSub.textContent = st ? `${st.country} · ${st.genre}` : "";
    el.carStatus.classList.toggle("live", state.isPlaying);
    el.carStatusText.textContent = state.isPlaying ? "LIVE" : (state.statusMessage || "Ready");
    el.carPlayBtn.innerHTML = state.isPlaying ? ICONS.pauseSolid : ICONS.playSolid;

    if (st) {
      const fav = isFavorite(st);
      el.carFavBtn.classList.remove("hidden");
      el.carFavBtn.classList.toggle("fav", fav);
      el.carFavIcon.innerHTML = fav ? ICONS.heartFilled : ICONS.heartOutline;
      el.carFavLabel.textContent = fav ? "Saved to Favorites" : "Add to Favorites";
    } else {
      el.carFavBtn.classList.add("hidden");
    }
  }

  // --- Studio Cam Sheet ---
  function openWebcam(station) {
    if (!hasWebcam(station)) return;
    state.webcamStation = station;
    el.camTitle.textContent = `${station.flag} ${station.name}`;
    el.camSheet.classList.remove("hidden");

    if (isDirectVideoWebcam(station)) {
      state.wasPlayingBeforeVideo = state.isPlaying || state.isBuffering;
      if (state.wasPlayingBeforeVideo) pausePlayback("Paused for camera");

      el.camBody.innerHTML = `
        <div class="cam-dark">
          <div class="cam-top">
            <span class="cam-live"><span class="live-dot"></span>LIVE STUDIO CAM</span>
            <span style="color:rgba(255,255,255,0.75);">${escapeHtml(station.country)} · ${escapeHtml(station.genre)}</span>
          </div>
          <div class="cam-video-wrap" id="cam-video-wrap">
            <video id="cam-video" controls playsinline autoplay></video>
          </div>
          <div id="cam-error-box" class="hidden" style="text-align:center;color:rgba(255,255,255,0.8);padding:20px;">
            <p style="margin:0 0 12px;">Camera stream is temporarily offline or blocked in browser.</p>
            <button id="cam-retry-btn" class="btn-primary" style="max-width:160px;">Retry</button>
          </div>
        </div>
      `;
      startWebcamVideo(station.webcamURL);
      document.getElementById("cam-retry-btn")?.addEventListener("click", () => {
        document.getElementById("cam-error-box")?.classList.add("hidden");
        startWebcamVideo(station.webcamURL);
      });
    } else {
      state.wasPlayingBeforeVideo = false;
      el.camBody.innerHTML = `
        <div style="padding:20px;">
          <div class="cam-web-card">
            ${ICONS.globe}
            <h3 style="margin:0;font-size:19px;">${escapeHtml(station.name)} Studio</h3>
            <p style="margin:0;font-size:14px;color:var(--text-secondary);line-height:1.45;">
              This station hosts its live studio camera on its official website. Tap below to open it in a new tab while keeping the radio playing.
            </p>
            <a href="${escapeHtml(station.webcamURL)}" target="_blank" rel="noopener noreferrer" class="btn-primary" style="text-decoration:none;max-width:260px;">
              Open Live Studio Page
            </a>
            <span style="font-size:11px;color:var(--text-tertiary);word-break:break-all;">${escapeHtml(station.webcamURL)}</span>
          </div>
        </div>
      `;
    }
  }

  function startWebcamVideo(url) {
    destroyVideoHls();
    const video = document.getElementById("cam-video");
    const errBox = document.getElementById("cam-error-box");
    if (!video) return;
    const isHls = url.toLowerCase().includes(".m3u8");
    const nativeHls = video.canPlayType("application/vnd.apple.mpegurl");

    if (isHls && !nativeHls) {
      loadHlsLibrary()
        .then((Hls) => {
          if (Hls && Hls.isSupported()) {
            const hls = new Hls();
            state.videoHls = hls;
            hls.loadSource(url);
            hls.attachMedia(video);
            hls.on(Hls.Events.MANIFEST_PARSED, () => video.play().catch(() => {}));
            hls.on(Hls.Events.ERROR, (_e, d) => {
              if (d.fatal && errBox) errBox.classList.remove("hidden");
            });
          } else {
            video.src = url;
          }
        })
        .catch(() => errBox?.classList.remove("hidden"));
    } else {
      video.src = url;
      video.addEventListener("error", () => errBox?.classList.remove("hidden"), { once: true });
      video.play().catch(() => {});
    }
  }

  function closeWebcam() {
    destroyVideoHls();
    const video = document.getElementById("cam-video");
    if (video) {
      video.pause();
      video.removeAttribute("src");
    }
    el.camSheet.classList.add("hidden");
    el.camBody.innerHTML = "";
    const shouldResume = state.wasPlayingBeforeVideo;
    state.wasPlayingBeforeVideo = false;
    state.webcamStation = null;
    if (shouldResume && state.currentStation) {
      resumePlayback();
    }
  }

  // --- Add Station Sheet ---
  function renderAddCountryPills() {
    el.addCountryPills.innerHTML = COUNTRY_PRESETS.map(
      (c) =>
        `<button type="button" class="pill ${state.selectedAddCountry === c.name ? "active" : ""}" data-preset="${escapeHtml(c.name)}">${c.flag} ${escapeHtml(c.name)}</button>`
    ).join("");
    el.addCountryPills.querySelectorAll(".pill").forEach((btn) => {
      btn.addEventListener("click", () => {
        state.selectedAddCountry = btn.dataset.preset;
        renderAddCountryPills();
      });
    });
  }

  function openAddStation() {
    el.addError.classList.add("hidden");
    el.addError.textContent = "";
    renderAddCountryPills();
    el.addSubmitBtn.textContent = el.addPlayToggle.checked ? "Add & Play Station" : "Add Station";
    el.addSheet.classList.remove("hidden");
  }

  function closeAddStation() {
    el.addSheet.classList.add("hidden");
  }

  function submitAddStation(e) {
    e.preventDefault();
    const trimmedURL = el.addUrlInput.value.trim();
    const lowerURL = trimmedURL.toLowerCase();
    let parsed;
    try {
      parsed = new URL(trimmedURL);
      if (parsed.protocol !== "https:" && parsed.protocol !== "http:") throw new Error();
    } catch {
      el.addError.textContent = "Please enter a valid http:// or https:// radio stream URL.";
      el.addError.classList.remove("hidden");
      return;
    }

    if (allAvailableStations().some((s) => s.streamURL.toLowerCase() === lowerURL)) {
      el.addError.textContent = "This stream URL is already in your station list.";
      el.addError.classList.remove("hidden");
      return;
    }

    const trimmedCam = el.addCamInput.value.trim();
    let finalCam = null;
    if (trimmedCam) {
      try {
        const camParsed = new URL(trimmedCam);
        if (camParsed.protocol !== "https:" && camParsed.protocol !== "http:") throw new Error();
        finalCam = trimmedCam;
      } catch {
        el.addError.textContent = "The optional camera URL must start with http:// or https://.";
        el.addError.classList.remove("hidden");
        return;
      }
    }

    const country = state.selectedAddCountry || "Custom";
    const preset = COUNTRY_PRESETS.find((c) => c.name === country);
    const name = el.addNameInput.value.trim() || parsed.hostname || "Custom Radio";
    const genre = el.addGenreInput.value.trim() || "Custom Stream";
    const language = el.addLangInput.value.trim() || "Global";
    const station = {
      id: `custom-${crypto.randomUUID ? crypto.randomUUID() : Date.now()}`,
      name,
      nameAr: name,
      country,
      countryAr: country,
      flag: preset ? preset.flag : "📻",
      language,
      languageAr: language,
      genre,
      city: country,
      exclusive: false,
      streamURL: trimmedURL,
      webcamURL: finalCam
    };

    addCustomStation(station, el.addFavToggle.checked);
    el.addUrlInput.value = "";
    el.addNameInput.value = "";
    el.addCamInput.value = "";
    el.addError.classList.add("hidden");
    closeAddStation();

    if (el.addPlayToggle.checked) {
      playStation(station, [...state.customStations, ...getFavoriteStations()]);
    }
  }

  // --- Help & Credits Sheet ---
  function openHelp() {
    const isStandalone =
      window.matchMedia("(display-mode: standalone)").matches || window.navigator.standalone === true;
    const isHttps = window.location.protocol === "https:";
    const hasMediaSession = "mediaSession" in navigator;
    el.diagCard.innerHTML = `
      <div class="diag-row"><span>Installed as Home Screen App</span><span class="${isStandalone ? "badge-ok" : "help-muted"}">${isStandalone ? "Yes ✅" : "Browser Tab"}</span></div>
      <div class="help-divider"></div>
      <div class="diag-row"><span>Offline Cache (Service Worker)</span><span class="${state.swStatus === "Active ✅" ? "badge-ok" : "help-muted"}">${escapeHtml(state.swStatus)}</span></div>
      <div class="help-divider"></div>
      <div class="diag-row"><span>Secure HTTPS</span><span class="${isHttps ? "badge-ok" : "badge-warn"}">${isHttps ? "Enabled ✅" : "HTTP"}</span></div>
      <div class="help-divider"></div>
      <div class="diag-row"><span>Lock Screen / CarPlay Controls</span><span class="${hasMediaSession ? "badge-ok" : "help-muted"}">${hasMediaSession ? "Supported ✅" : "Limited"}</span></div>
      <div class="help-divider"></div>
      <div class="diag-row"><span>Catalog Stations</span><span class="help-muted">${state.catalog.length} curated + ${state.customStations.length} custom</span></div>
    `;
    el.helpSheet.classList.remove("hidden");
  }

  function closeHelp() {
    el.helpSheet.classList.add("hidden");
  }

  // --- Home Action ---
  function goHome() {
    closeCarMode();
    closeAddStation();
    closeWebcam();
    closeHelp();
    el.sleepMenu.classList.add("hidden");
    state.selectedTab = 0;
    state.selectedExclusiveCountry = "ALL";
    state.searchText = "";
    el.localSearchInput.value = "";
    el.localSearchClear.classList.add("hidden");
    render();
    el.contentScroll.scrollTop = 0;
  }

  // --- Rendering ---
  function stationRowHTML(station, allowDelete = false) {
    const isCurrent = state.currentStation && state.currentStation.id === station.id;
    const fav = isFavorite(station);
    const cam = hasWebcam(station);
    const directCam = isDirectVideoWebcam(station);
    const playIcon = isCurrent && state.isPlaying ? ICONS.waveform : ICONS.playCircle;
    return `
      <div class="station-row ${isCurrent ? "active" : ""}" data-station-id="${escapeHtml(station.id)}">
        <div class="station-flag">${escapeHtml(station.flag)}</div>
        <div class="station-meta">
          <div class="station-name">${escapeHtml(station.name)}</div>
          <div class="station-sub">${escapeHtml(station.country)} · ${escapeHtml(station.language)} · ${escapeHtml(station.genre)}</div>
        </div>
        <div class="row-actions">
          ${allowDelete ? `<button class="row-action-btn" data-action="delete" type="button" aria-label="Delete Custom Station">${ICONS.trash}</button>` : ""}
          ${cam ? `<button class="row-action-btn accent" data-action="webcam" type="button" aria-label="${directCam ? "Watch Live Camera" : "Open Studio Page"}">${directCam ? ICONS.videoFilled : ICONS.videoOutline}</button>` : ""}
          <button class="row-action-btn ${fav ? "fav" : ""}" data-action="favorite" type="button" aria-label="Toggle Favorite">${fav ? ICONS.heartFilled : ICONS.heartOutline}</button>
          <span class="play-indicator">${playIcon}</span>
        </div>
      </div>
    `;
  }

  function bindStationRows(container, stations) {
    const map = new Map(stations.map((s) => [s.id, s]));
    container.querySelectorAll(".station-row").forEach((row) => {
      const station = map.get(row.dataset.stationId);
      if (!station) return;
      row.addEventListener("click", (e) => {
        const actionBtn = e.target.closest("[data-action]");
        if (actionBtn) {
          e.stopPropagation();
          const action = actionBtn.dataset.action;
          if (action === "favorite") toggleFavorite(station);
          else if (action === "webcam") openWebcam(station);
          else if (action === "delete") removeCustomStation(station);
          return;
        }
        playStation(station, stations);
      });
    });
  }

  function renderFilterStrip() {
    let items = [];
    let selected = "ALL";
    let onSelect = () => {};

    if (state.selectedTab === 0) {
      items = [
        { id: "ALL", label: "All Exclusive" },
        ...EXCLUSIVE_COUNTRIES.map((c) => {
          const st = state.catalog.find((s) => s.country === c);
          return { id: c, label: `${st ? st.flag + " " : ""}${c}` };
        })
      ];
      selected = state.selectedExclusiveCountry;
      onSelect = (val) => { state.selectedExclusiveCountry = val; render(); };
    } else if (state.selectedTab === 1) {
      const countries = getCountries();
      items = [
        { id: "ALL", label: "All Countries" },
        ...countries.map((c) => {
          const st = allAvailableStations().find((s) => s.country === c);
          return { id: c, label: `${st ? st.flag + " " : ""}${c}` };
        })
      ];
      selected = state.selectedCountry;
      onSelect = (val) => { state.selectedCountry = val; render(); };
    } else if (state.selectedTab === 2) {
      items = [
        { id: "ALL", label: "All Languages" },
        ...getLanguages().map((l) => ({ id: l, label: l }))
      ];
      selected = state.selectedLanguage;
      onSelect = (val) => { state.selectedLanguage = val; render(); };
    } else if (state.selectedTab === 4) {
      items = SEARCH_SCOPES;
      selected = state.onlineScope;
      onSelect = (val) => {
        state.onlineScope = val;
        if (state.onlineQuery.trim()) runOnlineSearch(state.onlineQuery, val);
        else renderFilterStrip();
      };
    }

    if (items.length === 0) {
      el.filterStrip.classList.add("hidden");
      el.filterStrip.innerHTML = "";
      return;
    }

    el.filterStrip.classList.remove("hidden");
    el.filterStrip.innerHTML = items
      .map(
        (it) =>
          `<button type="button" class="pill ${selected === it.id ? "active" : ""}" data-filter-id="${escapeHtml(it.id)}">${escapeHtml(it.label)}</button>`
      )
      .join("");
    el.filterStrip.querySelectorAll(".pill").forEach((btn) => {
      btn.addEventListener("click", () => onSelect(btn.dataset.filterId));
    });
  }

  function renderStationListTab(stations) {
    const q = state.searchText.trim();
    const escalateHTML = q
      ? `<button type="button" class="action-card" id="escalate-search-btn">
          ${ICONS.searchCircle}
          <div class="action-card-body">
            <div class="action-card-title">Search online for "${escapeHtml(q)}"</div>
            <div class="action-card-sub">Find more stations from the internet</div>
          </div>
          ${ICONS.chevronRight}
        </button>`
      : "";

    if (stations.length === 0) {
      el.contentScroll.innerHTML = `
        <div class="empty-state">
          <p>No matching stations found.</p>
        </div>
        ${escalateHTML}
      `;
    } else {
      el.contentScroll.innerHTML = `
        <div class="card-group">
          ${stations
            .map(
              (st, idx) =>
                stationRowHTML(st) + (idx < stations.length - 1 ? `<div class="divider"></div>` : "")
            )
            .join("")}
        </div>
        ${escalateHTML}
      `;
      bindStationRows(el.contentScroll, stations);
    }

    document.getElementById("escalate-search-btn")?.addEventListener("click", () => {
      state.selectedTab = 4;
      runOnlineSearch(q, "all");
    });
  }

  function renderFavoritesTab() {
    const customs = state.customStations.filter(matchesLocalSearch);
    const favs = getFavoriteStations().filter(matchesLocalSearch);

    if (customs.length === 0 && favs.length === 0) {
      el.contentScroll.innerHTML = `
        <div class="empty-state">
          ${ICONS.heartOutline}
          <h2>No Favorites</h2>
          <p>Tap the heart on any station or add your own radio stream URL.</p>
          <div class="empty-actions">
            <button type="button" class="btn-primary" id="fav-empty-add">${ICONS.plusCircle}<span>Add Station by URL</span></button>
            <button type="button" class="btn-secondary" id="fav-empty-import">${ICONS.importDoc}<span>Import from Google Drive</span></button>
          </div>
        </div>
      `;
      document.getElementById("fav-empty-add")?.addEventListener("click", openAddStation);
      document.getElementById("fav-empty-import")?.addEventListener("click", () => el.importFileInput.click());
      return;
    }

    const customHTML = customs.length
      ? `<div class="section-block">
          <div class="section-label">My Custom Stations</div>
          <div class="card-group" id="custom-group">
            ${customs
              .map((s, i) => stationRowHTML(s, true) + (i < customs.length - 1 ? `<div class="divider"></div>` : ""))
              .join("")}
          </div>
        </div>`
      : "";

    const favHTML = favs.length
      ? `<div class="section-block">
          ${customs.length ? `<div class="section-label">Favorites</div>` : ""}
          <div class="card-group" id="fav-group">
            ${favs
              .map((s, i) => stationRowHTML(s, false) + (i < favs.length - 1 ? `<div class="divider"></div>` : ""))
              .join("")}
          </div>
        </div>`
      : "";

    el.contentScroll.innerHTML = `
      ${customHTML}
      ${favHTML}
      <button type="button" class="action-card" id="fav-add-card" style="margin-top:0;margin-bottom:18px;">
        ${ICONS.plusCircle}
        <div class="action-card-body">
          <div class="action-card-title">Add Station by URL</div>
        </div>
        ${ICONS.chevronRight}
      </button>
      <div class="section-block">
        <div class="section-label">Google Drive Backup &amp; Restore</div>
        <div class="card-group card-pad">
          <div class="btn-row">
            <button type="button" class="btn-primary" id="backup-export-btn">${ICONS.exportDoc}<span>Export</span></button>
            <button type="button" class="btn-secondary" id="backup-import-btn">${ICONS.importDoc}<span>Import</span></button>
          </div>
          <div class="caption-note">
            Choose Google Drive in the Files picker to save or load WaveTuneRadioOsa_Favorites.json (enable Google Drive under Browse → ••• → Edit if needed).
          </div>
        </div>
      </div>
    `;

    const cg = document.getElementById("custom-group");
    if (cg) bindStationRows(cg, customs);
    const fg = document.getElementById("fav-group");
    if (fg) bindStationRows(fg, favs);

    document.getElementById("fav-add-card")?.addEventListener("click", openAddStation);
    document.getElementById("backup-export-btn")?.addEventListener("click", exportFavoritesBackup);
    document.getElementById("backup-import-btn")?.addEventListener("click", () => el.importFileInput.click());
  }

  function renderOnlineSearchTab() {
    if (state.onlineSearching) {
      el.contentScroll.innerHTML = `
        <div class="empty-state" style="padding-top:80px;">
          <div class="spinner"></div>
          <p>Searching online stations...</p>
        </div>
      `;
      return;
    }

    if (state.onlineError) {
      el.contentScroll.innerHTML = `
        <div class="empty-state" style="padding-top:60px;">
          ${ICONS.wifiOff}
          <h2>Search Failed</h2>
          <p>${escapeHtml(state.onlineError)}</p>
          <div class="empty-actions">
            <button type="button" class="btn-primary" id="online-retry-btn">Retry</button>
          </div>
        </div>
      `;
      document.getElementById("online-retry-btn")?.addEventListener("click", () => runOnlineSearch());
      return;
    }

    if (!state.onlineHasSearched) {
      el.contentScroll.innerHTML = `
        <div class="discover-hero">
          ${ICONS.antenna}
          <h2>Discover Stations Worldwide</h2>
          <p>Search by name, country, language, or genre. Tap the heart to save any station to Favorites.</p>
        </div>
        <div class="section-label" style="padding-left:4px;">Quick Searches</div>
        <div class="chip-grid">
          ${QUICK_SEARCHES.map(
            (q) => `<button type="button" class="chip-btn" data-quick="${escapeHtml(q.query)}">${escapeHtml(q.label)}</button>`
          ).join("")}
        </div>
        <div class="section-label" style="padding-left:4px;">Genres</div>
        <div class="chip-grid">
          ${GENRES.map(
            (g) => `<button type="button" class="chip-btn" data-quick="${escapeHtml(g.query)}">${escapeHtml(g.label)}</button>`
          ).join("")}
        </div>
      `;
      el.contentScroll.querySelectorAll(".chip-btn").forEach((btn) => {
        btn.addEventListener("click", () => runOnlineSearch(btn.dataset.quick, "all"));
      });
      return;
    }

    if (state.onlineResults.length === 0) {
      el.contentScroll.innerHTML = `
        <div class="empty-state" style="padding-top:60px;">
          ${ICONS.antenna}
          <h2>No Stations Found</h2>
          <p>Try a different keyword or switch the search filter.</p>
        </div>
      `;
      return;
    }

    el.contentScroll.innerHTML = `
      <div class="section-label">${state.onlineResults.length} stations found</div>
      <div class="card-group" id="online-results-group">
        ${state.onlineResults
          .map(
            (s, i) => stationRowHTML(s) + (i < state.onlineResults.length - 1 ? `<div class="divider"></div>` : "")
          )
          .join("")}
      </div>
    `;
    bindStationRows(document.getElementById("online-results-group"), state.onlineResults);
  }

  function renderPlayerUI() {
    const st = state.currentStation;
    if (!st) {
      el.miniPlayer.classList.add("hidden");
      el.contentScroll.classList.add("no-player");
    } else {
      el.miniPlayer.classList.remove("hidden");
      el.contentScroll.classList.remove("no-player");
      el.miniFlag.textContent = st.flag;
      el.miniTitle.textContent = st.name;
      el.miniStatus.textContent = state.isPlaying ? "LIVE" : (state.statusMessage || "Ready");
      el.miniStatus.classList.toggle("live", state.isPlaying);
      el.miniPlayBtn.innerHTML = state.isPlaying ? ICONS.pauseCircle : ICONS.playCircle;

      const cam = hasWebcam(st);
      el.miniCamBtn.classList.toggle("hidden", !cam);
      if (cam) {
        el.miniCamBtn.innerHTML = isDirectVideoWebcam(st) ? ICONS.videoFilled : ICONS.videoOutline;
      }

      el.miniSleepBtn.classList.toggle("accent", state.sleepTimerMinutes > 0);
    }

    el.sleepMenu.querySelectorAll("button").forEach((btn) => {
      const m = Number(btn.dataset.sleep);
      btn.classList.toggle("active", m === state.sleepTimerMinutes);
      const label = m === 0 ? "Timer Off" : `${m} min`;
      btn.textContent = m === state.sleepTimerMinutes ? `${label} ✓` : label;
    });

    renderCarMode();
  }

  function render() {
    el.navTitle.textContent = TAB_TITLES[state.selectedTab];
    const isOnline = state.selectedTab === 4;
    el.localSearchWrap.classList.toggle("hidden", isOnline);
    el.onlineSearchForm.classList.toggle("hidden", !isOnline);
    el.onlineSearchGo.disabled = !el.onlineSearchInput.value.trim();

    document.querySelectorAll(".tab-item").forEach((tab) => {
      tab.classList.toggle("active", Number(tab.dataset.tab) === state.selectedTab);
    });

    renderFilterStrip();

    if (state.selectedTab === 0) {
      const list = state.catalog.filter(
        (s) =>
          s.exclusive &&
          (state.selectedExclusiveCountry === "ALL" || s.country === state.selectedExclusiveCountry) &&
          matchesLocalSearch(s)
      );
      renderStationListTab(list);
    } else if (state.selectedTab === 1) {
      const list = allAvailableStations().filter(
        (s) => (state.selectedCountry === "ALL" || s.country === state.selectedCountry) && matchesLocalSearch(s)
      );
      renderStationListTab(list);
    } else if (state.selectedTab === 2) {
      const list = allAvailableStations().filter(
        (s) => (state.selectedLanguage === "ALL" || s.language === state.selectedLanguage) && matchesLocalSearch(s)
      );
      renderStationListTab(list);
    } else if (state.selectedTab === 3) {
      renderFavoritesTab();
    } else {
      renderOnlineSearchTab();
    }

    renderPlayerUI();
  }

  // --- Wire Events ---
  function bindUIEvents() {
    document.getElementById("btn-home").addEventListener("click", goHome);
    document.getElementById("btn-add-station").addEventListener("click", openAddStation);
    document.getElementById("btn-car-mode").addEventListener("click", openCarMode);
    document.getElementById("btn-help").addEventListener("click", openHelp);

    document.querySelectorAll(".tab-item").forEach((tab) => {
      tab.addEventListener("click", () => {
        state.selectedTab = Number(tab.dataset.tab);
        el.sleepMenu.classList.add("hidden");
        render();
        el.contentScroll.scrollTop = 0;
      });
    });

    el.localSearchInput.addEventListener("input", (e) => {
      state.searchText = e.target.value;
      el.localSearchClear.classList.toggle("hidden", !state.searchText);
      render();
    });
    el.localSearchClear.addEventListener("click", () => {
      state.searchText = "";
      el.localSearchInput.value = "";
      el.localSearchClear.classList.add("hidden");
      render();
    });

    el.onlineSearchInput.addEventListener("input", (e) => {
      state.onlineQuery = e.target.value;
      el.onlineSearchClear.classList.toggle("hidden", !state.onlineQuery);
      el.onlineSearchGo.disabled = !state.onlineQuery.trim();
    });
    el.onlineSearchClear.addEventListener("click", () => runOnlineSearch("", state.onlineScope));
    el.onlineSearchForm.addEventListener("submit", (e) => {
      e.preventDefault();
      el.onlineSearchInput.blur();
      runOnlineSearch(el.onlineSearchInput.value, state.onlineScope);
    });

    // Mini Player
    el.miniPlayBtn.addEventListener("click", togglePlayPause);
    el.miniInfo.addEventListener("click", openCarMode);
    el.miniCamBtn.addEventListener("click", () => {
      if (state.currentStation) openWebcam(state.currentStation);
    });
    el.miniSleepBtn.addEventListener("click", (e) => {
      e.stopPropagation();
      el.sleepMenu.classList.toggle("hidden");
    });
    el.sleepMenu.querySelectorAll("button").forEach((btn) => {
      btn.addEventListener("click", () => setSleepTimer(Number(btn.dataset.sleep)));
    });
    document.addEventListener("click", (e) => {
      if (!el.sleepMenu.classList.contains("hidden") && !e.target.closest("#sleep-menu") && !e.target.closest("#mini-sleep-btn")) {
        el.sleepMenu.classList.add("hidden");
      }
    });

    // Car Mode
    document.getElementById("car-home-btn").addEventListener("click", goHome);
    document.getElementById("car-exit-btn").addEventListener("click", closeCarMode);
    document.getElementById("car-prev-btn").addEventListener("click", () => skipStation(-1, getCarActiveList()));
    document.getElementById("car-next-btn").addEventListener("click", () => skipStation(1, getCarActiveList()));
    el.carPlayBtn.addEventListener("click", () => {
      if (!state.currentStation) {
        const first = getCarActiveList()[0];
        if (first) playStation(first, getCarActiveList());
      } else {
        togglePlayPause();
      }
    });
    el.carFavBtn.addEventListener("click", () => {
      if (state.currentStation) toggleFavorite(state.currentStation);
    });
    document.querySelectorAll(".car-region-btn").forEach((btn) => {
      btn.addEventListener("click", () => {
        const region = btn.dataset.region;
        state.carRegion = state.carRegion === region ? "ALL" : region;
        const list = getCarActiveList();
        if (list.length > 0) {
          playStation(list[0], list);
        } else {
          renderCarMode();
        }
      });
    });

    // Add Station Sheet
    document.getElementById("add-cancel-btn").addEventListener("click", closeAddStation);
    document.getElementById("add-home-btn").addEventListener("click", goHome);
    el.addSheet.addEventListener("click", (e) => {
      if (e.target === el.addSheet) closeAddStation();
    });
    el.addPasteBtn.addEventListener("click", async () => {
      try {
        const text = await navigator.clipboard.readText();
        if (text) {
          el.addUrlInput.value = text.trim();
          el.addError.classList.add("hidden");
        }
      } catch {
        el.addUrlInput.focus();
      }
    });
    el.addPlayToggle.addEventListener("change", () => {
      el.addSubmitBtn.textContent = el.addPlayToggle.checked ? "Add & Play Station" : "Add Station";
    });
    el.addForm.addEventListener("submit", submitAddStation);

    // Studio Cam Sheet
    document.getElementById("cam-done-btn").addEventListener("click", closeWebcam);
    document.getElementById("cam-home-btn").addEventListener("click", goHome);
    el.camSheet.addEventListener("click", (e) => {
      if (e.target === el.camSheet) closeWebcam();
    });

    // Help Sheet
    document.getElementById("help-done-btn").addEventListener("click", closeHelp);
    document.getElementById("help-home-btn").addEventListener("click", goHome);
    el.helpSheet.addEventListener("click", (e) => {
      if (e.target === el.helpSheet) closeHelp();
    });

    // Import File Input
    el.importFileInput.addEventListener("change", (e) => {
      const file = e.target.files && e.target.files[0];
      handleImportFile(file);
      e.target.value = "";
    });

    // Alert
    el.alertOkBtn.addEventListener("click", () => el.alertBackdrop.classList.add("hidden"));
    el.alertBackdrop.addEventListener("click", (e) => {
      if (e.target === el.alertBackdrop) el.alertBackdrop.classList.add("hidden");
    });

    // Re-acquire Wake Lock when returning to Car Mode tab
    document.addEventListener("visibilitychange", () => {
      if (document.visibilityState === "visible" && state.carModeOpen) {
        requestWakeLock();
      }
    });
  }

  // --- Boot ---
  async function init() {
    loadPersisted();
    bindAudioEvents();
    bindUIEvents();
    setupMediaSessionHandlers();

    try {
      const res = await fetch("./stations.json");
      if (!res.ok) throw new Error("Failed to load stations");
      state.catalog = await res.json();
      state.currentQueue = state.catalog;
    } catch {
      state.catalog = [];
      showAlert("Load Error", "Unable to load station catalog.");
    }

    render();

    // Support launching straight into Car Mode via iOS Shortcuts CarPlay automation (?mode=car)
    const params = new URLSearchParams(window.location.search);
    if (params.get("mode") === "car") {
      const region = params.get("region");
      if (region && ["ALL", "FAVORITES", "Jordan", "United States", "Turkey"].includes(region)) {
        state.carRegion = region;
      }
      openCarMode();
    }

    if ("serviceWorker" in navigator) {
      navigator.serviceWorker
        .register("./sw.js")
        .then(() => {
          state.swStatus = "Active ✅";
        })
        .catch(() => {
          state.swStatus = "Unavailable";
        });
    } else {
      state.swStatus = "Not Supported";
    }
  }

  init();
})();
