# Subtitles.pdf inventory

All 123 pages were rendered and reviewed as images. Windows Explorer, Windows
desktop chrome, and unrelated Linux desktop chrome are context only. The Linux
screenshots on pages 97-123 show the Subtitle Browser in use; they do not add
new menu options beyond the browser actions listed below.

## Main Subtitles menu

| Item | Shortcut / initial state shown | Page |
|---|---|---:|
| Add/Select Subtitles | `L` sequence | 1, 92 |
| Show/Hide Subtitles | `Alt+H`; checked | 1, 92 |
| Browse/Edit/Sync Subtitles | `Alt+E` | 1, 92 |
| Input Subtitles | `Alt+P` | 1, 10 |
| Display on Video (TV-OUT) | `Alt+I` | 1, 92 |
| Display on Overlay/VMR/EVR Surface | selected alternative; Windows renderer | 1, 92 |
| Subtitle Font Renderer | submenu | 1, 11-19 |
| Subtitle Style | submenu | 1, 12-19 |
| Subtitle Sync | submenu | 1, 20-26 |
| Subtitle Saving | submenu | 1, 27, 95 |
| Stereo 3D Subtitle Mode | submenu; Disable selected | 1, 28-32 |
| Subtitle Searching | submenu | 1, 33-45 |
| Subtitle Translation | submenu; Do not use selected | 1, 46-58 |
| Create subtitles from audio | submenu | 1, 59-71 |
| Create subtitles from audio (Real-time) | submenu; Not used selected | 1, 72-83 |
| Copy current subtitle to clipboard | action | 1 |
| Display bitmap subtitles outside the video | checked | 1 |
| Display text subtitles inside the video | selected | 1 |
| Force subtitles to display under the video | unchecked | 1 |
| Enable ASS/SSA subtitle animations | unchecked | 1 |
| Use opaque box border style | unchecked | 1 |
| Use fade effect | unchecked | 1 |
| Use smooth output on VMR/EVR surface | Windows renderer option | 1 |
| Subtitle Processing Settings | dialog | 1, 84-91 |

## Font, style, and position

- Font family/weight/italic/style selectors include a Default style and an
  Alternative style. The sample text is `AaBbYyZz`; font-style examples are
  shown on pages 12-17.
- Subtitle Font Style Settings (pages 15-19): default font is Segoe UI, 18 pt;
  charset is Default (Recommended) - Latin 1; paragraph alignment is Center.
  Horizontal position is 50 and vertical position is 95; each margin is 5.
- Color/style controls include primary and secondary text colors, outline and
  shadow colors, outline width, secondary outline width, Gaussian blur,
  opacity, opaque box, and outline/edge style (pages 15-16).
- The charset menu includes Latin, Central European, Cyrillic, Greek, Turkish,
  Hebrew, Arabic, Baltic, Vietnamese, and other encodings (pages 18-19).
- Font renderer choices include the default renderer, Automatic selection
  (Recommended), and FreeType (Medium compatibility for speed); page 11 notes
  SDI-High compatibility/reasonable speed.

## Synchronization and subtitle saving

- Sync actions: adjust subtitle sync, decrease/increase sync by 0.5 s, 5 s,
  or 50 s, reset sync, and apply changes from the next position (pages 20-23).
- Subtitle Language/Sync/Other settings (pages 24-26): subtitle priority is
  Default (Recommended); preferred language list is populated; remember
  subtitle track selection is checked. The dialog also shows a second
  preferred-language list and controls for multiple-language SMI subtitles,
  second subtitle output, generated subtitles, sync step values (0.5/5/50 s),
  minimum display period, and keeping sync changes for the whole playback.
- Subtitle Saving (page 27): Apply subtitle sync (`Alt+S`), Save subtitle as
  video filename (`Ctrl+Shift+S`), Save subtitle as (`Ctrl+Alt+S`), and
  “Save translation when saving subtitles” (checked).

## 3D, online search, and translation

- Stereo 3D mode is initially Disable. Options cover subtitle placement,
  depth, scaling after output, and automatic 3D detection from the video
  filename (pages 28-32).
- Online Subtitle Search settings (pages 33-45): auto-search defaults to Never;
  after-search action defaults to Do nothing; exclusion patterns are blank;
  “Show the dialog when subtitles are found with auto search” is unchecked;
  exact filename matching is checked. Providers shown include Napisy24,
  OpenSubtitles, podnapisi, SubDL, titlovi, and ysub. Search/download dialogs
  include title, language/provider/file/format, load/save/open-webpage,
  add/save checked, resend request, settings, and subtitle-file properties.
- Online translation defaults to Do not use, Show translation only, and Google
  Translate (pages 46-58). Modes include Always use and language-conditional
  use; output can show translation only, above source, or below source.
  Engines shown: Bing, DeepL, Google, Libre, LM Studio, Naver Papago, and
  Yandex. Source/target language selectors contain many languages. Provider
  settings include accounts/API keys, test, information, open provider folder,
  reload, and ordering.

## Speech recognition and processing

- Offline subtitle generation uses Whisper engines/accelerators and model
  choices (pages 59-71): CPU, BLAS, Vulkan, CUDA, Const-me, Whisper-Faster,
  Faster-Whisper-XXL; models include tiny through large variants. Options
  include language (Auto by default), additional parameters, voice emphasis,
  VAD, completion notification, save beside video, auto-start policy, progress,
  and Start. ReinPlayer implements file-based CPU transcription with bundled
  whisper.cpp in the Debian package, on-demand tiny/base/small/medium and
  large-v1/v2/v3/turbo models, FFmpeg audio extraction, and local SRT output.
  Large-v3 is presented as the generic "large" choice. Language selection
  supports automatic detection, English, and Indonesian; real-time recognition
  and advanced VAD/auto-start controls are not implemented. Upstream
  whisper.cpp also supports OpenBLAS, Vulkan, and NVIDIA CUDA builds, but the
  Debian package currently bundles its CPU-only build.
- Real-time subtitle generation is marked Beta and initially Not used
  (pages 72-83). It offers Whisper engine/model/language, delay, paragraph
  alignment, voice emphasis, and download/update controls.
- Subtitle Processing Settings (pages 84-91) include output renderer/surface,
  default/automatic/FreeType renderer, preferred language and matching,
  alignment, line breaks, font loading, online-video subtitle timing,
  external-subtitle matching/auto-load, bitmap/text placement, bitmap
  overrides, SMI offsets, ASS/SSA animation, whitespace cleanup, and subtitle
  file size/placement options. The screenshots do not establish defaults for
  every checkbox; only visible checked/selected states are recorded above.

## Subtitle Browser

- Pages 92-96 show a browser/editor with subtitle-track/language choices,
  timed subtitle rows, source/translation entries, and an Adjust Sync action.
- Browser save actions (page 95): apply subtitle sync, save as the video
  filename (`Ctrl+Shift+S`), save as (`Ctrl+Alt+S`), and save translation when
  saving (checked).
- Pages 97-123 are screenshots of the browser in a Linux desktop environment,
  including changing playback position and the displayed subtitle rows. The
  desktop shell and unrelated windows are context, not player features.

## Linux implementation boundary

The repository's mpv backend can support local text subtitles, style, and
subtitle delay. GStreamer/VLC currently render a native video texture without
exposing subtitle tracks to Flutter. Windows-only TV-Out/VMR/EVR/3D renderer
choices remain unavailable. OpenSubtitles search/download, Argos offline
translation, and CPU Whisper transcription are implemented for Linux/mpv;
online subtitle translation, other providers, real-time transcription, and
advanced subtitle processing remain unavailable.
