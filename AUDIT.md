# Code audit: performance and lifecycle

Read of `lib/` on 2026-12-15, before any change. Ordered by how much each item
costs on a low-end phone (Realme C61, release build).

Severity: **high** = visible jank or a crash risk, **medium** = wasted work the
user can feel, **low** = cleanup.

| # | File | Area | Problem | Severity |
|---|------|------|---------|----------|
| 1 | `lib/screens/home_shell.dart` | startup, memory | `IndexedStack` builds all six tabs at startup, so dashboard, checklist, analytics, downloader, mushaf and profile are all built and kept alive. Every tab's `GlassCard`s stay mounted too. | high |
| 2 | `lib/widgets/glass_card.dart` | every screen | Each `GlassCard` wraps its child in `BackdropFilter` with a 20px blur, and a new `ImageFilter` is allocated on every build. There are dozens of them per tab. Backdrop blur is the most expensive thing the app asks the GPU to do on every frame while scrolling. | high |
| 3 | `lib/screens/checklist_screen.dart` | behaviour sliders | The whole screen `Provider.of`s `ChecklistProvider`, and the slider's `onChanged` writes the provider on every drag tick. Each tick rebuilds the full checklist tree and writes six `SharedPreferences` keys. | high |
| 4 | `lib/screens/quran_downloader_screen.dart` | network | Page mode fetches `api.alquran.cloud/v1/page/{n}` and range mode fetches `/v1/surah/{n}` only for metadata (surah name, ayah count, page mapping), even when the audio is already cached. The app already ships the same data locally in the `quran` package. | high |
| 5 | `lib/screens/mushaf_screen.dart` | search | `searchWords()` scans all 6,236 ayahs synchronously on the main isolate on every keystroke, inside `setState`. | medium |
| 6 | `lib/screens/athkar_screen.dart` | progress saving | Every tap on a zekr card writes three `SharedPreferences` keys and syncs the provider, which writes six more. | medium |
| 7 | `lib/screens/quran_downloader_screen.dart` | lifecycle | `setState` after `await` without a `mounted` check in `_processPage` / `_processAyahRange`; a download that finishes after the tab is gone throws. | medium |
| 8 | `lib/screens/quran_downloader_screen.dart` | lifecycle | `playerStateStream`, `durationStream` and `positionStream` subscriptions are never stored or cancelled; `setAudioSource` failures are unhandled, so a missing or corrupt file throws into the download flow. | medium |
| 9 | `lib/screens/mushaf_screen.dart` | lifecycle | The search `TextEditingController` is never disposed (the widget has no `dispose`). If the asset JSON fails to load, `isLoading` stays `true` and the screen spins forever with no error state. | medium |
| 10 | `lib/providers/checklist_provider.dart` | storage | `_saveAll()` rewrites six preference keys per toggle, and the whole history map is re-encoded to one string. | medium |
| 11 | `lib/screens/quran_page.dart` | unused params | `jsonData`, `shouldHighlightText` and `highlightVerse` are passed but never used. | low |
| 12 | `lib/screens/analytics_screen.dart`, `mushaf_screen.dart`, `quran_page.dart` | logging | `print()` calls in release builds. | low |
| 13 | `lib/providers/theme_provider.dart` vs `user_provider.dart` | state | Night mode is stored twice (`theme_pref` and `night_mode`); only `ThemeProvider` is read by the app. | low |

## Fixed in this branch

1, 2 (partly), 3, 4, 5, 6, 7, 8, 9, 12.

## Not fixed, and why

- **2 (the blur amount itself).** The structural cost is fixed (lazy tabs, cached
  filter, repaint isolation), but the 20px sigma stays. Lowering it to about 10
  makes the cards look almost identical and is the single biggest remaining
  speed win. It is a visual change, so it is his call.
- **10.** Coalescing the six writes into one key changes the on-disk format of
  saved progress. Not worth risking his existing data without his say-so.
- **11.** Removing the parameters touches the call site in `mushaf_screen.dart`;
  harmless as it is.
- **13.** Two sources for one setting needs a migration decision from him.
