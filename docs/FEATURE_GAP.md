# Feature gap analysis

This file covers `Playback.pdf` (pages 1-73) and `Subtitles.pdf` (pages
1-123), reviewed as images. Other PDFs have not yet been inventoried.
Windows-only UI and file dialogs are context, not Linux features.

| Feature | PDF pages | Current status | Evidence / Linux implementation | Difficulty / priority |
|---|---:|---|---|---|
| Play/pause, previous/next, volume, seek, speed, jump-to-time | 1, 7, 10 | Partial | `ControlsController`, `PlaybackSpeedController`, G-key binding, time parser/dialog, and backend-routed seeking exist. Frame/keyframe and subtitle-position navigation remain unavailable. | Medium / High |
| Bookmarks and A-B repeat | 2-6, 57-59 | Partial | Persistent bookmarks and A-B segment controller/overlay exist; Playback menu now links bookmark actions and draws markers. Chapter browsing and bookmark editor settings are incomplete. | Medium / High |
| Playlist actions and shuffle mode | 16-56 | Partial | Album/playlist menus and shuffle command exist; Playback settings now persist a shuffle mode and restore the previous list order when disabled. Other playlist-dialog features are tracked with the Playlist PDF. | Medium / Medium |
| Repeat item/playlist | 60-62, 71-72 | Implemented | Persisted repeat mode restarts the item or wraps to the first playlist entry on completion for enabled backends. Audio-only repeat distinctions are not available. | Low / High |
| Playback Settings (supported controls) | 66-73 | Partial | Dialog persists repeat, shuffle, speed step/retention, seek preview/time, bookmark markers, and pause-while-seeking. Album-scoped resume and playlist-end behavior remain governed by their existing settings. | Medium / High |
| Skip intervals | 7-9 | Implemented | Existing fixed/adaptive seek preferences persist regular and big skip amounts and route seeks through the selected backend. | Low / High |
| Chapter browsing | 11-15 | Partial | Next/previous chapter commands use mpv chapter metadata; the menu disables these actions for GStreamer/VLC. Empty chapter lists are reported to the user. | Medium / High |
| Scene/frame navigation | 11-15 | Missing | No shared scene-detection or frame-stepping API is available across mpv, GStreamer, and VLC backends. | High / Medium |
| Seamless multi-file playback | 61-64 | Missing | Backend support is inconsistent; defer rather than expose a nonfunctional toggle. | High / Low |
| Audio time-stretch modes | 10, 68 | Partial | Playback rate and configurable 0.05-0.5 speed step exist, with saved rate optional. The four audio-stretch algorithms are not exposed because support differs across backends. | Medium / Medium |
| Screen-saver inhibition | 1, 66 | Missing | Desktop inhibition APIs differ and are not guaranteed across Linux sessions; no unreliable toggle is exposed. | Medium / Medium |
| Fullscreen cursor hiding | 1, 66 | Implemented | A persisted Playback setting controls the existing fullscreen cursor timer; defaults to enabled to preserve current behavior. | Low / Medium |
| Recycle Bin equivalent | 1, 66 | Implemented | Local Linux media deletion now uses GIO `g_file_trash`; non-Linux behavior is unchanged. | Low / Medium |
| Window geometry/aspect ratio and process priority | 66-73 | Not implemented | Wayland restricts window positioning; process priorities from the Windows dialog do not map directly to safe desktop behavior. Pinning/always-on-top remains available where the compositor permits it. | Medium / Low |

The Playback Settings dialog includes a collapsed compatibility section that
explains unavailable features for the selected backend. Chapter controls are
enabled only for mpv and disabled for GStreamer/VLC.

## Subtitles

| Feature | PDF pages | Current status | Evidence / Linux implementation | Difficulty / priority |
|---|---:|---|---|---|
| Load external SRT/VTT/ASS/SSA, show/hide, remember selection | 1, 3-10, 92-96 | Partial | `SubtitleController` loads a local file, persists its path per local media item (not remote URLs) and the enable state, and reapplies it when that item is reopened. mpv automatic track selection is available, but there is no embedded-track browser. `Alt+H` is not hard-coded; the existing configurable subtitle-toggle binding remains. | Medium / High |
| Subtitle font, size, position, color, alignment, outline | 11-19, 84-91 | Partial | Existing `SubtitleStylingController` and `SubtitleSettingsModal` persist basic style preferences and supply media_kit's subtitle renderer. The PDF's charset, multi-style, margin, and additional renderer settings are not exposed. Existing defaults are 20 px and differ from the PDF's 18 pt. Linux font availability depends on installed fonts and fallback. | Low / High |
| Subtitle sync delay | 20-26, 95 | Implemented for mpv | Added persisted delay and `-0.5/-5/-50`, `+0.5/+5/+50`, and reset actions using mpv's `sub-delay` property. Delay is restored when media opens. | Low / High |
| Save loaded external subtitle | 27, 95 | Implemented for mpv | Save As and save using the video filename use the Linux file picker; the loaded subtitle's original format extension is preserved. Embedded tracks and translated text are not exported. | Low / Medium |
| GStreamer/VLC subtitle tracks and text rendering | 1, 10-19, 84-91 | Unavailable | `NativeBackendVideo` displays a native texture and `NativePlaybackBackendController` exposes no subtitle API. Subtitle actions are disabled for these backends and the menu explains the limitation. | High / Medium |
| Online search/download and translation | 33-58 | Partial | OpenSubtitles search and subtitle downloads are available for Linux/mpv; API/account credentials use Secret Service. Online subtitle translation and other providers are not implemented. Argos Translate provides offline local SRT/WebVTT translation instead. | Medium / High |
| Offline speech-to-subtitle | 59-71 | Implemented for Debian/Ubuntu | The `.deb` bundles the CPU-only whisper.cpp v1.7.6 `whisper-cli` (MIT); tiny/base/small/medium and large-v1/v2/v3/turbo models are downloaded on demand from Hugging Face with SHA-1 verification. FFmpeg extracts local media audio, and SRT output is loaded into mpv. Large-v3 is shown as the generic “large” choice. | Medium / High |
| Real-time speech-to-subtitle | 72-83 | Not implemented | The CLI workflow transcribes a file and cannot provide the PDF's real-time recognition, delay, or live-download behavior. | High / Low |
| Windows renderer, TV-Out, VMR/EVR, 3D, advanced processing, Subtitle Browser | 1, 28-32, 84-123 | Not implemented | These depend on Windows rendering paths or a separate track editor/browser. Linux desktop screenshots on pages 97-123 are context; there is no equivalent browser in the app. | High / Low |

The Debian package now depends on `ffmpeg` for audio extraction and
`python3`/`python3-venv` for on-demand Argos Translate setup. Package builds
require `build-essential`, `cmake`, and `git` to compile the bundled
whisper.cpp CLI. Argos Translate uses `argostranslate==1.9.6` in a user
virtual environment; the `crypto` Dart package verifies Whisper model files
and has no separate apt package. Models are downloaded only when selected and
are not included in the `.deb`. The PDF's save/sync shortcuts
(`Ctrl+Shift+S`, `Ctrl+Alt+S`, `Alt+S`, `Alt+E`, and
`Alt+P`) are not bound because those actions are not part of the current
configurable keyboard-action set; the existing toggle shortcut is unchanged.
The app interface locales are limited to English and Indonesian; untranslated
Indonesian keys currently use the English strings. Subtitle search language
selection remains independent and includes multiple subtitle languages.

## Validation

The full Flutter test suite passed (26 tests). Targeted analysis of the changed
subtitle implementation reported no issues; full-project analysis still
reports existing lint/info notices outside this change. The Linux release
bundle and Debian package built successfully. `dpkg-deb` confirms the package
contains the Whisper CLI, its MIT license, and the new runtime dependencies.
The package was not installed into a clean Debian/Ubuntu system, and live
OpenSubtitles requests, Argos model installation, Whisper model download, and
actual transcription were not exercised in this environment.
