![StreamMatch Banner](assets/images/banner.svg)

<div align="center">

# STREAMMATCH

**Satu tempat untuk semua streamingmu** — rekomendasi film/series berbasis mood, swipe ala Tinder untuk match, watchlist, riwayat, progres episode, Premium via Midtrans, plus panel admin dan analitik platform.

[![Flutter](https://img.shields.io/badge/Flutter-3.44.8-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-%3E%3D3.0.0_%3C4.0.0-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Firebase](https://img.shields.io/badge/Firebase-Auth_%2B_Core-DD2C00?logo=firebase&logoColor=white)](https://firebase.google.com)
[![Midtrans](https://img.shields.io/badge/Midtrans-Snap_Sandbox-00B4FF?logoColor=white)](https://midtrans.com)
[![Material 3](https://img.shields.io/badge/Material_3-Dark_Theme-7C6FF7)](https://m3.material.io)
[![Version](https://img.shields.io/badge/version-1.0.0%2B1-1DB954)](pubspec.yaml)

`Flutter 3.44.8` · `Dart >=3.0.0 <4.0.0` · `Material 3` · Tema gelap sinematik (`AppTheme.dark`) · Backend Laravel + Firebase Auth

</div>

> Bayangkan membuka Netflix: hero spotlight yang gelap-sinematik, deretan kartu Trending, filter platform (Netflix / Disney+ / Vidio / Prime), lalu satu ketukan untuk detail, swipe kanan untuk match, dan semuanya tercatat otomatis di riwayat. Itulah pengalaman yang dibangun StreamMatch — ungu premium (`#7C6FF7`) di atas hitam bioskop (`#0A0A0F`).

## Kenapa StreamMatch

| | | |
|---|---|---|
| **MOOD AI** | **SWIPE MATCH** | **PREMIUM** |
| Pilih 1 dari 6 mood + durasi, AI backend mencarikan tontonan terbaik (`MoodScreen` → `recordMood` + `getByMood`). | Geser kanan = LIKE + dialog `It's a Match!`, kiri = SKIP. Stack 3 kartu + overlay LIKE/SKIP (`SwipeMatchScreen`). | Upgrade Rp 15.000 via Midtrans Snap di WebView, verifikasi otomatis, badge Premium langsung aktif. |

## Daftar Isi

- [Tampilan](#tampilan)
- [Fitur Utama](#fitur-utama)
- [Tech Stack & Dependensi](#tech-stack--dependensi)
- [Arsitektur & Struktur Folder](#arsitektur--struktur-folder)
- [Alur Aplikasi & Navigasi](#alur-aplikasi--navigasi)
- [Role: Free, Premium, Admin](#role-free-premium-admin)
- [Data Model](#data-model)
- [Konfigurasi (AppConstants)](#konfigurasi-appconstants)
- [Backend API Reference](#backend-api-reference)
- [Auth Flow](#auth-flow)
- [Payment Flow (Midtrans Snap)](#payment-flow-midtrans-snap)
- [Theme & Design System](#theme--design-system)
- [Reusable Widgets](#reusable-widgets)
- [Firebase Setup](#firebase-setup)
- [Cara Menjalankan](#cara-menjalankan)
- [Testing & Analisis](#testing--analisis)
- [Catatan Penting](#catatan-penting)
- [Keamanan](#keamanan)
- [Troubleshooting](#troubleshooting)

## Tampilan

Pengalaman ala aplikasi streaming: splash sinematik (logo scale + fade + loading dots), shell 4 tab (Beranda, Mood AI, Watchlist, Profil), home dengan banner Mood AI + banner gradient Swipe Match + chip platform + rel Trending horizontal + katalog vertikal, detail dengan poster `SliverAppBar` + badge platform/rating + tombol tonton + watchlist + konten serupa.

| Layar bioskop | Yang terlihat |
|---|---|
| `SplashScreen` | Logo play ungu di atas glow gelap, judul STREAMMATCH, tagline, loading dots. |
| `HomeScreen` | Header StreamMatch + tombol search, banner Mood AI (kartu gelap), banner Swipe Match (gradient ungu), chip platform, `Trending minggu ini` (kartu vertikal 138px), `Semua konten` (kartu horizontal). |
| `DetailScreen` | Poster full-bleed dengan gradient, badge platform + rating bintang + tahun + durasi, deskripsi + tags, tombol `Tonton di {platform}` dan `Simpan Watchlist`. |
| `SwipeMatchScreen` | Tumpukan 3 kartu poster dengan overlay LIKE/SKIP saat drag, tombol manual X/bookmark. |
| `ProfileScreen` | Header profil + badge Free/Premium/Admin, card upgrade Premium, menu riwayat/pengaturan, card admin jika role admin. |

> Galeri screenshot: taruh file PNG di `docs/screenshots/` (mis. `home.png`, `detail.png`, `swipe.png`, `profile.png`) lalu tampilkan di tabel ini. Folder `assets/images/` saat ini berisi `banner.svg` di atas; `assets/lottie/` masih kosong dan belum dideklarasikan di `pubspec.yaml`.

## Fitur Utama

| Area | Layar | Fungsi |
|---|---|---|
| Splash | `features/splash/splash_screen.dart` (`SplashScreen`) | Animasi logo scale + fade + loading dots, cek `AuthService.isLoggedIn()`, redirect ke `MainShell` atau `LoginScreen`. |
| Auth | `features/auth/login_screen.dart` (`LoginScreen`) | Login email/password (`AuthService.login`), login Google (`loginWithGoogle`), link ke register, validasi form, state loading/error terpisah. |
| Auth | `features/auth/register_screen.dart` (`RegisterScreen`) | Registrasi nama/email/password/konfirmasi via `AuthService.register`, sukses langsung ke `MainShell`. |
| Shell | `features/shell/main_shell.dart` (`MainShell`) | `NavigationBar` 4 tab: Beranda, Mood AI, Watchlist, Profil. |
| Home | `features/home/home_screen.dart` (`HomeScreen`) | Banner Mood AI, banner Swipe Match, filter chip platform (Semua, Netflix, Disney+, Vidio, Prime), list Trending horizontal + Semua konten vertikal, pull-to-refresh. |
| Discover | `features/discover/search_screen.dart` (`SearchScreen`) | Pencarian live berdasarkan title/genre/platform/tags, sugesti 5 populer, empty state, result count. |
| Discover | `features/discover/detail_screen.dart` (`DetailScreen`) | Poster `SliverAppBar`, badge platform/rating/tahun/durasi, deskripsi + tags, tombol `Tonton di {platform}` (catat ke `WatchHistoryService`), toggle `Simpan Watchlist`, konten serupa. |
| Discover | `features/discover/swipe_match_screen.dart` (`SwipeMatchScreen`) | Tinder-like: drag threshold 35% lebar, kanan = LIKE (simpan + dialog `It's a Match!`), kiri = SKIP, tombol manual X/bookmark, stack 3 kartu + overlay LIKE/SKIP. |
| Mood AI | `features/mood/mood_screen.dart` (`MoodScreen`) | 2 langkah: picker grid 6 mood (`SampleData.moods`) + durasi, lalu `recordMood` + `getByMood` untuk hasil rekomendasi. |
| Mood | `features/mood/mood_history_screen.dart` (`MoodHistoryScreen`) | Riwayat mood pribadi: Total Sesi, Favorit, Jenis, bar Top-4, list histori + tanggal. |
| Watchlist | `features/watchlist/watchlist_screen.dart` (`WatchlistScreen`) | Daftar simpanan group per-platform, statistik Disimpan/Platform/Selesai, badge count, empty state. |
| History | `features/history/watch_history_screen.dart` (`WatchHistoryScreen`) | Timeline `Hari ini/Kemarin/d MMM yyyy HH:mm`, hapus 1/semua + dialog konfirmasi, `Tonton Lagi`. Sumber: `SharedPreferences` lokal + `MovieService.getAll()`. |
| Progress | `features/progress/episode_progress_screen.dart` (`EpisodeProgressScreen`) | Tracking episode via `ProgressService`: seksi Sedang Ditonton/Selesai, progress bar %, dialog stepper update episode. Dibuka dari menu Profil `Riwayat Tontonan`. |
| Profile | `features/profile/profile_screen.dart` (`ProfileScreen`) | Hub pusat: header profil, badge Free/Premium/Admin, card Admin Panel + Data Intelligence (jika admin), card upgrade Premium, menu Riwayat Tontonan/Mood, Pengaturan, Notifikasi, Privasi/FAQ (bottom sheet), logout. |
| Profile | `features/profile/account_settings_screen.dart` (`AccountSettingsScreen`) | Ganti avatar (`ImagePicker` + `updateAvatar`), edit nama (`updateName`), email read-only, Danger Zone hapus akun (`deleteAccount`). |
| Payment | `features/payment/payment_webview_screen.dart` (`PaymentWebViewScreen`) | Checkout Midtrans Snap via `WebView` (`vtweb/{snapToken}`), intercept `finish/success`, `error/failure`, `unfinish/pending`, verifikasi ke backend. |
| Admin | `features/admin/admin_screen.dart` (`AdminScreen`) | List katalog (`MovieService.getAll`), FAB tambah, edit/hapus (`DELETE /admin/movies/{id}`). |
| Admin | `features/admin/admin_form_screen.dart` (`AdminMovieFormScreen`) | Form tambah/edit: 7 field (judul/genre/deskripsi/rating/tahun/durasi/tags) + dropdown 4 platform + 6 mood + switch trending + picker poster, submit `Multipart POST /admin/movies[/{id}]`. |
| Analytics | `features/analytics/analytics_dashboard_screen.dart` (`AnalyticsDashboardScreen`) | Dashboard B2B: `active_users`, Distribusi Platform (`total_bookmarks`), Distribusi Mood (total sesi), Top 5 Film (`bookmark_count`). |

## Tech Stack & Dependensi

| Paket | Versi | Kegunaan di app ini |
|---|---|---|
| `flutter` (sdk) | — | UI framework. |
| `firebase_core` | `^2.27.0` | `Firebase.initializeApp` di `main.dart`. |
| `firebase_auth` | `^4.17.8` | Email/password + Google credential (`AuthService`). |
| `google_sign_in` | `^6.2.1` | Login Google, `GoogleSignIn().signIn()`. |
| `http` | `^1.2.0` | Semua panggilan REST ke `baseUrl` + Midtrans Snap. |
| `flutter_secure_storage` | `^9.0.0` | Simpan sensitif: `auth_token`, user, flag premium/admin, avatar. Dipakai 7 service. |
| `shared_preferences` | `^2.2.2` | Simpan non-sensitif + riwayat lokal `watch_history_entries` (`WatchHistoryService`). |
| `image_picker` | `^1.0.7` | Pilih avatar (`AccountSettings`) dan poster film (`AdminForm`). |
| `webview_flutter` | `^4.7.0` | Halaman bayar Midtrans Snap. |
| `intl` | `^0.19.0` | Format tanggal (`watch_history`) dan mata uang (Rp 15.000). |
| `animate_do` | `^3.3.4` | Animasi `FadeInUp` di login/register/splash. |
| `flutter_test` (dev) | sdk | Widget/unit test. |
| `flutter_lints` (dev) | `^3.0.0` | Aturan lint bawaan. |

Dependensi yang sudah dihapus karena tidak dipakai: `google_fonts`, `cached_network_image`, `lottie`, `flutter_svg`, `provider`.

## Arsitektur & Struktur Folder

Pola: `core` (fondasi) → `data` (model + service) → `features` (UI per fitur). UI hanya memanggil `data/services`, tidak ada logika HTTP di screen. Semua service berupa class `static` tanpa DI.

```
lib/
  main.dart                          # StreamMatchApp + Firebase init
  firebase_options.dart              # Generated FlutterFire CLI (jangan edit manual)
  core/
    theme/app_theme.dart             # AppTheme.dark + warna
    config/app_constants.dart        # AppConstants: baseUrl, Midtrans, harga, storage keys
    widgets/movie_widgets.dart       # PlatformBadge, RatingChip, TagChip, MovieCardVertical/Horizontal
  data/
    models/models.dart               # Movie, StreamPlatform, MoodOption
    dummy/sample_data.dart           # SampleData.moods (6 mood const)
    services/
      auth_service.dart              # register/login/google/logout/session
      movie_service.dart             # getAll/trending/byMood + fromJson
      watchlist_service.dart         # CRUD watchlist + cache
      watch_history_service.dart     # Riwayat lokal (SharedPreferences)
      progress_service.dart          # CRUD progres episode + cache
      user_service.dart              # updateName/avatar/deleteAccount
      payment_service.dart           # snap-token + verify
      analytics_service.dart         # recordMood/mood-history/platform-stats
  features/
    splash/splash_screen.dart
    auth/login_screen.dart, register_screen.dart, widgets/auth_widgets.dart
    shell/main_shell.dart
    home/home_screen.dart
    discover/detail_screen.dart, search_screen.dart, swipe_match_screen.dart
    mood/mood_screen.dart, mood_history_screen.dart
    watchlist/watchlist_screen.dart
    history/watch_history_screen.dart
    progress/episode_progress_screen.dart
    profile/profile_screen.dart, account_settings_screen.dart
    payment/payment_webview_screen.dart
    admin/admin_screen.dart, admin_form_screen.dart
    analytics/analytics_dashboard_screen.dart
test/
  widget_test.dart                   # Test AuthTextField + SampleData.moods
assets/
  images/banner.svg                  # Banner sinematik README (di atas)
  images/ (lainnya kosong) · lottie/ (kosong) # Belum dipakai, tidak dideklarasikan di pubspec
```

## Alur Aplikasi & Navigasi

```
main (StreamMatchApp)
 └─ SplashScreen (2800ms + isLoggedIn?)
     ├─ true  → MainShell [Beranda|Mood AI|Watchlist|Profil]
     └─ false → LoginScreen ⇄ RegisterScreen → MainShell
```

- `MainShell` tidak push, hanya `setState(_currentIndex)` ganti body.
- Layar lain selalu `Navigator.push` dari Home/Profil lalu `pop` kembali. Pengecualian: `DetailScreen` antar film serupa memakai `pushReplacement` (back-stack diganti).
- `LoginScreen` sukses: `pushReplacement(MainShell)`. `RegisterScreen` sukses: `pushAndRemoveUntil(MainShell)`. Logout/hapus akun: `pushAndRemoveUntil(LoginScreen)`.
- `MoodScreen` 2-step internal via `setState` (`picker ⇄ results`), bukan route baru.
- `ProfileScreen` adalah hub ke: `AccountSettings`, `Admin`, `AnalyticsDashboard`, `PaymentWebView (expect bool)`, `EpisodeProgress`, `MoodHistory`.

## Role: Free, Premium, Admin

| Role | Penentu | Akses |
|---|---|---|
| User Free | `isPremium()==false`, `isAdmin()==false` | Semua fitur discovery, watchlist, history, mood. Card upgrade Premium tampil. |
| Premium | `FlutterSecureStorage[keyIsPremium]=='true'` (ditulis saat `verifyPayment` sukses) | Sama + badge Premium, tanpa upsell. Harga `15000` IDR. |
| Admin | `FlutterSecureStorage[keyIsAdmin]=='true'` (dari backend saat login) | Tambahan card `Admin Panel` (CRUD film) + `Data Intelligence` (analitik B2B). |

## Data Model

`lib/data/models/models.dart`:

- `Movie`: `id, title, genre, platform, description, posterUrl, duration: String`, `platformColor: Color`, `rating: double`, `year: int`, `tags: List<String>`, `isBookmarked: bool=false` (satu-satunya mutable).
- `StreamPlatform`: `name, initial: String`, `color: Color`, `isActive: bool=true`.
- `MoodOption` (const): `label, emoji, description: String`, `color: Color`.

`lib/data/dummy/sample_data.dart` hanya berisi 6 mood const (dipakai `MoodScreen`):

| Label | Emoji | Deskripsi | Warna |
|---|---|---|---|
| Santai | Santai | Ringan & menghibur | `0xFF4FC3F7` |
| Seru | Seru | Aksi & menegangkan | `0xFFFF6B35` |
| Emosional | Emosional | Drama & menyentuh | `0xFFEC407A` |
| Ketawa | Ketawa | Komedi & lucu | `0xFFFFD54F` |
| Misteri | Misteri | Thriller & teka-teki | `0xFF7C6FF7` |
| Inspiratif | Inspiratif | Motivasi & nyata | `0xFF1DB954` |

`EpisodeProgress` (`progress_service.dart`): `movieId, currentEpisode, totalEpisodes, isCompleted, lastWatchedAt`, getter `progressPercent`, `fromJson`.

## Konfigurasi (AppConstants)

`lib/core/config/app_constants.dart`:

| Konstanta | Nilai |
|---|---|
| `isProduction` | dari `--dart-define=IS_PRODUCTION` (default `false`) |
| `baseUrl` | dari `--dart-define=BASE_URL` (default dev/prod lihat kode) |
| `midtransClientKey` | dari `--dart-define=MIDTRANS_CLIENT_KEY` (default placeholder) |
| `midtransSnapUrl` | `https://app.sandbox.midtrans.com/snap/v1/transactions` |
| `premiumPriceIDR` | `15000` |
| `keyToken` | `auth_token` |
| `keyUserId` | `user_id` |
| `keyUserName` | `user_name` |
| `keyUserEmail` | `user_email` |
| `keyIsPremium` | `is_premium` |
| `keyIsAdmin` | `is_admin` |
| `keyAvatarUrl` | `avatar_url` |

Semua nilai di atas dibaca via `String.fromEnvironment` / `bool.fromEnvironment`, jadi nilai asli tidak perlu di-commit. Cara isi saat run/build (ganti dengan nilai dari dashboard/laptop kamu, jangan commit perintah berisi key asli):

```powershell
flutter run --dart-define=BASE_URL=http://IP_LAPTOP_KAMU:8000/api --dart-define=MIDTRANS_CLIENT_KEY=Mid-client-xxxx
flutter build apk --release --dart-define=IS_PRODUCTION=true --dart-define=BASE_URL=https://domain-kamu.com/api --dart-define=MIDTRANS_CLIENT_KEY=Mid-client-xxxx
```

Tanpa flag, app memakai default placeholder di kode (tidak akan tersambung ke backend sungguhan).

## Backend API Reference

Base: `${AppConstants.baseUrl}`. Auth: header `Authorization: Bearer <auth_token>` + `Content-Type: application/json`, kecuali multipart avatar/poster.

### Auth (`auth_service.dart`)

| Method | HTTP | Path | Body |
|---|---|---|---|
| `register` | POST | `/auth/register` | `name, email, firebase_uid, firebase_token` → `201` simpan 6 keys session |
| `login` | POST | `/auth/login` | `email, firebase_token` → `200` simpan session |
| `loginWithGoogle` | POST | `/auth/google` | `name, email, firebase_uid, firebase_token, avatar` → `200/201` simpan session |
| `logout` | POST | `/auth/logout` | header saja → `Firebase signOut` + `Google signOut` + `WatchlistService.clear()` + `deleteAll()` |

Getter lokal: `getToken`, `getUserName`, `isLoggedIn`, `isPremium`, `isAdmin`.

### Movie (`movie_service.dart`)

| Method | HTTP | Path |
|---|---|---|
| `getAll` | GET | `/movies` |
| `getTrending` | GET | `/movies/trending` |
| `getByMood(mood)` | GET | `/movies/mood/{mood}` |

Parser: `fromJson` (konversi `platform_color` hex → `Color`, `poster_url` relatif → absolut via `baseUrl.replaceAll('/api','')`, `tags` string JSON atau list).

### Watchlist (`watchlist_service.dart`)

| Method | HTTP | Path | Body |
|---|---|---|---|
| `fetchAll` | GET | `/watchlist` | — |
| `add(movie)` | POST | `/watchlist` | `movie_id: int.parse(movie.id)` |
| `remove(movieId)` | DELETE | `/watchlist/{movieId}` | — |
| `checkFromApi(movieId)` | GET | `/watchlist/check/{movieId}` | — → `is_bookmarked` |

Cache lokal: `all`, `isLoaded`, `isBookmarked(movieId)`, `clear()` (dipanggil saat logout).

### History lokal (`watch_history_service.dart`)

Tanpa HTTP (kecuali `fetchHistory` memanggil `MovieService.getAll()` lalu join). Storage `SharedPreferences: watch_history_entries` (list JSON `movie_id + watched_at`).

`addToHistory(movie)`, `fetchHistory()` (sort desc), `isWatched(movieId)`, `removeFromHistory(movieId)`, `clearHistory()`.

### Progress (`progress_service.dart`)

| Method | HTTP | Path | Body |
|---|---|---|---|
| `fetchAll` | GET | `/progress` | — (isi cache) |
| `updateProgress` | POST | `/progress/{movieId}` | `current_episode, total_episodes` |
| `removeProgress` | DELETE | `/progress/{movieId}` | — |

Cache: `getProgress(movieId)`, `allProgress` (sort `lastWatchedAt` desc), `clear()`.

### User (`user_service.dart`)

| Method | HTTP | Path | Body |
|---|---|---|---|
| `updateName(name)` | POST | `/user/update-name` | `name` → tulis `keyUserName` jika `200` |
| `updateAvatar(file)` | POST Multipart | `/user/update-avatar` | field `avatar` (file) → tulis `keyAvatarUrl` |
| `deleteAccount` | DELETE | `/user/delete-account` | — → `deleteAll()` jika `200` |
| `getAvatarUrl` | — (lokal) | — | baca `keyAvatarUrl` |

### Payment (`payment_service.dart`)

| Method | HTTP | Path | Body |
|---|---|---|---|
| `createSnapToken` | POST | `/payment/snap-token` | `user_id, name, email, amount: 15000, order_id: SM-PREMIUM-{userId}-{epoch}, item_name: StreamMatch Premium` |
| `verifyPayment(orderId)` | POST | `/payment/verify` | `order_id` → tulis `keyIsPremium='true'` jika `200 && is_premium==true` |

### Analytics (`analytics_service.dart`)

| Method | HTTP | Path | Body |
|---|---|---|---|
| `recordMood(mood, {duration})` | POST | `/analytics/mood` | `mood, duration_preference` |
| `getMoodHistory` | GET | `/analytics/mood-history` | — |
| `getPlatformStats` | GET | `/analytics/platform-stats` | — → `active_users, platform_stats, mood_stats, top_movies` |

### Admin (dipakai langsung di screen, tanpa service khusus)

| Aksi | HTTP | Path |
|---|---|---|
| List (via `MovieService.getAll`) | GET | `/movies` |
| Tambah/edit film (multipart: title, genre, platform, platform_color, rating, year, duration, description, tags, mood, is_trending, poster) | POST | `/admin/movies` (tambah) atau `/admin/movies/{id}` (edit) |
| Hapus film | DELETE | `/admin/movies/{id}` |

## Auth Flow

1. Firebase dulu (`createUserWithEmailAndPassword` / `signInWithEmailAndPassword` / `GoogleSignIn` → `signInWithCredential`), ambil `firebase_uid` + `idToken`.
2. Kirim ke backend Laravel (`/auth/register|login|google`), backend balas `token + user{id,name,email,is_premium,is_admin}`.
3. Simpan ke `FlutterSecureStorage` via `_saveSession`. Semua request berikutnya pakai `Bearer` token tersebut.
4. Logout: `POST /auth/logout` (jika ada token) → `Firebase signOut` + `Google signOut` + `WatchlistService.clear()` + `deleteAll()`.

## Payment Flow (Midtrans Snap)

1. `ProfileScreen._startPayment()` → `PaymentService.createSnapToken()` → dapat `snap_token + order_id`.
2. `push<bool>(PaymentWebViewScreen(snapToken, orderId))` → `WebView https://app.sandbox.midtrans.com/snap/v2/vtweb/{snapToken}`.
3. Intercept URL: `finish/success` → `verifyPayment(orderId)` → `pop(true)` jika premium; `error/failure` → `pop(false)`; `unfinish/pending` → snack + tetap di halaman.
4. `ProfileScreen` refresh `isPremium` jika hasil `true`.

## Theme & Design System

`lib/core/theme/app_theme.dart` (`AppTheme.dark`, `useMaterial3: true`) — palet bioskop:

| Token | Hex | Dipakai untuk |
|---|---|---|
| `bg` | `0xFF0A0A0F` | Background scaffold (hitam bioskop) |
| `bgCard` | `0xFF13131A` | Kartu film, dialog, bottom sheet |
| `bgSurface` | `0xFF1C1C26` | Input, chip non-aktif, placeholder poster |
| `accent` | `0xFF7C6FF7` | Primer: tombol, badge premium, indikator aktif |
| `accentAlt` | `0xFF4FC3F7` | Sekunder: ikon jam, highlight Santai |
| `accentGreen` | `0xFF1DB954` | Sukses: snackbar hapus/update berhasil |
| `textPrimary` | `0xFFF1F1F5` | Judul, nama film |
| `textSecondary` | `0xFF8E8EA0` | Subjudul, genre |
| `textMuted` | `0xFF4A4A5C` | Hint, durasi, empty state |
| `border` | `0xFF22222E` | Border kartu/input 0.5 |
| `error` | `0xFFE24B4A` | Error banner, tombol hapus |
| `netflix` | `0xFFE50914` | Badge + chip Netflix |
| `disney` | `0xFF113CCF` | Badge + chip Disney+ |
| `vidio` | `0xFF00B4FF` | Badge + chip Vidio |
| `prime` | `0xFF00A8E1` | Badge + chip Prime |

`ThemeData`: `scaffoldBackgroundColor: bg`, `ColorScheme.dark(primary: accent, secondary: accentAlt, surface: bgCard, error: error)`, `AppBarTheme(bg, elevation 0, title 18/w600)`, `InputDecorationTheme(filled bgSurface, radius 14, border 0.5)`, `ElevatedButtonTheme(bg accent, fg white, radius 14)`, `CardThemeData(bgCard, radius 16)`.

## Reusable Widgets

`lib/core/widgets/movie_widgets.dart`:

- `PlatformBadge(name, color, small=false)`: pill `color 15% + border 40%`.
- `RatingChip(rating)`: ikon star `0xFFFFD54F` + angka 1 desimal.
- `TagChip(label)`: pill `bgSurface`.
- `MovieCardVertical(movie, onTap)`: lebar 138, poster 188 + fallback, badge kanan-atas, bookmark kiri-atas, title/genre/rating/durasi.
- `MovieCardHorizontal(movie, onTap)`: poster 70x94, title + bookmark, genre, badge + rating + durasi, deskripsi max 2 baris.

`lib/features/auth/widgets/auth_widgets.dart`:

- `AuthTextField(controller, label, hint, icon, obscure, suffixIcon, keyboardType, validator)`.
- `ErrorBanner(message)`.
- `AuthDivider(text)`.
- `GoogleSignInButton(loading, onTap)` (logo `G` + loading state).

## Firebase Setup

- Project: `streammatch-2e698` (`firebase.json`).
- Android: `appId 1:945129710654:android:9553b55a36a878b211dd6f` → `android/app/google-services.json`.
- iOS/macOS: `...:ios:ef95a6831b6d7fb211dd6f`, Web: `...:web:634d7f4b4da62c4411dd6f`, Windows: `...:web:9fe4b049617def0411dd6f` (lihat `lib/firebase_options.dart`).
- Auth yang dipakai: Email/Password + Google Sign-In (aktifkan keduanya di Firebase Console).

## Cara Menjalankan

Prasyarat: Flutter stable, Dart `>=3.0.0 <4.0.0`, Android Studio/Xcode atau Chrome, backend Laravel jalan, Firebase config terisi.

```powershell
git clone <repo-url>
Set-Location streammatch
flutter pub get
flutter analyze
flutter test
flutter run --dart-define=BASE_URL=http://IP_LAPTOP_KAMU:8000/api --dart-define=MIDTRANS_CLIENT_KEY=Mid-client-xxxx
```

Backend & network:

1. Jalankan backend Laravel (contoh `php artisan serve --host=0.0.0.0 --port=8000`).
2. Isi nilai via `--dart-define` (lihat [Konfigurasi](#konfigurasi-appconstants)): emulator → `BASE_URL=http://10.0.2.2:8000/api`, HP fisik → `BASE_URL=http://IP_WIFI_LAPTOP:8000/api`, rilis → tambah `IS_PRODUCTION=true` + `BASE_URL` + `MIDTRANS_CLIENT_KEY` production.
3. Pastikan HP/emulator satu jaringan dengan laptop jika pakai IP LAN.

Build:

```powershell
flutter build apk --release
flutter build web --release
flutter build windows --release
```

## Testing & Analisis

```powershell
flutter analyze
flutter test
```

- `test/widget_test.dart`: (1) `AuthTextField` render label + hint, (2) `SampleData.moods` tidak kosong dan berjumlah 6. Tidak butuh Firebase (disengaja agar stabil).
- `flutter analyze` saat ini: 0 error, 0 warning. Sisa 80+ `info` pre-existing (mayoritas `withOpacity` deprecated dari SDK baru, `prefer_const_*`, `use_build_context_synchronously`) — tidak memengaruhi runtime.

## Catatan Penting

- Tidak ada komentar kode di `lib/` dan `test/` (disengaja dibersihkan, kecuali `ignore_for_file`).
- `EpisodeProgressScreen` dan `WatchHistoryScreen` sama-sama berjudul `Riwayat Tontonan` di AppBar; yang dibuka dari menu Profil adalah `EpisodeProgressScreen` (sumber `ProgressService`), sedangkan `WatchHistoryScreen` (sumber lokal `SharedPreferences`) saat ini tidak ada navigasi masuk.
- Storage ganda disengaja bawaan kode: sensitif di `flutter_secure_storage`, riwayat lokal di `shared_preferences`. Jangan disamakan tanpa migrasi.
- `assets/lottie/` masih kosong dan tidak dideklarasikan di `pubspec.yaml`. `assets/images/` berisi `banner.svg` untuk README ini. Tambahkan file + deklarasi jika ingin dipakai di aplikasi.
- `baseUrl` dan `midtransClientKey` dibaca dari `--dart-define` (default placeholder, lihat [Konfigurasi](#konfigurasi-appconstants)). Nilai asli hanya di mesin lokal / CI secrets, tidak di-commit.
- `DetailScreen` antar film serupa memakai `pushReplacement`, jadi tombol back tidak kembali ke film sebelumnya.

## Keamanan

Repo ini disiapkan untuk publik, jadi nilai asli tidak ditulis di dokumentasi — ganti placeholder di atas dengan nilai dari dashboard masing-masing.

| Secret | Sifat | Aturan |
|---|---|---|
| Midtrans **client key** (`Mid-client-...`) | Publishable, memang harus tertanam di aplikasi agar Snap jalan | Boleh ada di kode, tapi jangan dipajang di README. Ambil dari dashboard Midtrans (gunakan key Sandbox untuk dev, key production untuk rilis). |
| Midtrans **server key** (`Mid-server-...`) | Rahasia, hanya untuk backend | **Jangan pernah** masuk kode Flutter, README, atau git. Hanya disimpan di server Laravel. |
| Firebase `apiKey` / `appId` / `projectId` | Public by design (tertanam di APK/IPA) | Boleh di repo, tapi aktifkan pembatasan: Android package name + SHA-1, iOS bundle ID, dan API restrictions di Google Cloud Console. |
| `android/app/google-services.json` | Berisi API key Firebase | Sudah di-`.gitignore` dan di-untrack dari git (file lokal tetap ada agar build jalan); bagikan ke anggota tim via kanal aman, jangan commit ulang. |
| IP lokal / domain backend | Bukan secret, tapi spesifik lingkungan | Tulis sebagai placeholder (`IP_LAPTOP_KAMU`, `domain-kamu.com`) di docs; nilai asli cukup di kode lokal atau `--dart-define`/`.env` yang di-`.gitignore`. |

Catatan: nilai asli pernah ter-commit di history git. Redaksi README tidak menghapus history — rotasi key di dashboard Midtrans dan pembatasan Firebase adalah perbaikan yang sebenarnya. Contoh pemakaian env:

```powershell
flutter run --dart-define=BASE_URL=http://IP_LAPTOP_KAMU:8000/api --dart-define=MIDTRANS_CLIENT_KEY=Mid-client-xxxx
```

## Troubleshooting

| Gejala | Penyebab umum | Solusi |
|---|---|---|
| `Koneksi ke server gagal` / list kosong | `baseUrl` salah / backend mati / beda jaringan | Cek `AppConstants.baseUrl`, jalankan backend, samakan WiFi, coba `10.0.2.2` untuk emulator |
| Login Firebase gagal | `google-services.json` / `GoogleService-Info.plist` belum dipasang, SHA-1 belum didaftar, Email/Google provider mati | Lengkapi file Firebase, tambah SHA-1 debug, aktifkan provider di console |
| WebView bayar blank | `snapToken` null / URL salah | Pastikan `createSnapToken` sukses dan buka `vtweb/{snapToken}` |
| Premium tidak aktif setelah bayar | `verifyPayment` gagal / `is_premium` false | Cek `POST /payment/verify`, lalu restart app agar `isPremium()` baca ulang storage |
| `flutter pub get` gagal | Cache / versi SDK | `flutter clean`, `flutter pub get`, pastikan Dart `>=3.0.0 <4.0.0` |

---

<div align="center">

Dibangun dengan Flutter · Firebase Auth · Laravel API · Midtrans Snap

**StreamMatch — temukan tontonan yang pas untuk setiap mood.**

</div>
