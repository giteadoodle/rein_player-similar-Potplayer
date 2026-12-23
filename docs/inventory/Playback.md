# Playback.pdf inventory

All 73 pages were rendered and reviewed as images. Windows desktop chrome and
file-picker screenshots are context only, not Linux features.

## Main Playback menu

| Item | Shortcut / default shown | Page |
|---|---|---:|
| Play/Pause Playback | Space | 1 |
| Play Previous Item / Play Next Item | PgUp / PgDn | 1 |
| Chapter/Bookmark | H submenu | 1-6 |
| Jump (to) | submenu; see jump options below | 1, 7-9 |
| Speed | submenu; see speed options below | 1, 10 |
| Skip | submenu; see skip options below | 1, 11-15 |
| Playlist | submenu; see playlist options below | 1, 16-56 |
| A-B Repeat | B submenu | 1, 57-59 |
| Repeat Playback | submenu; default Disable | 1, 60 |
| Seamless Playback | submenu; default Disable (Recommended) | 1, 61-64 |
| Use shuffle playback mode | unchecked | 1 |
| Remember playback position | unchecked | 1 |
| Hide mouse cursor during playback | checked | 1 |
| Prevent screen saver during playback | checked | 1 |
| Close playback when playlist ends | unchecked | 1 |
| Send played and related files to Recycle Bin | unchecked | 1 |
| Show time info on tooltip when seeking | unchecked | 1 |
| Show thumbnail preview on navigation bar | unchecked | 1 |
| Show markers of bookmark/chapter on navigation bar | checked | 1 |
| Playback Settings | dialog | 1, 65-73 |

The separately displayed main-menu `Close Playback` item uses F4 (page 1).

## Chapter and bookmark

- View bookmarks as thumbnails: checked.
- Auto-delete selected bookmark: unchecked.
- Store bookmarks in `.pbf` instead of Registry/INI: unchecked.
- Prompt before adding a bookmark: unchecked.
- Show bookmark list in this menu: checked.
- Edit Bookmarks opens the Bookmark Editor (pages 2-6).
- Bookmark Editor: Find, Filter, Add, Edit, Delete, Batch change time, Clear,
  Up, Down, Check bookmark, Edit Time, and Edit Title. Filter choices are
  “List only files in current playlist” and “List only playing file” (page 5).
  Edit Title choices shown: Prologue, Opening, Ending, Preview (page 6).

## Jump and speed

- Jump menu: previous/next frame; 5-second and 30-second backward/forward;
  1-minute and 5-minute backward/forward; Starting point, Middle point, and
  30 seconds before ending; previous/next/current subtitle position; jump to
  specified time/frame; browse scenes by time interval, marker position, or
  subtitle interval; Time Jump Setting (pages 7-9).
- Time-jump defaults shown: Left/Right = 5 seconds; Ctrl+Left/Right = 30
  seconds; Shift+Left/Right = 1 minute; Ctrl+Alt+Left/Right = 5 minutes.
  “Jump to keyframe” is checked (page 9).
- Speed menu: Default/Last used, Decrease speed, Increase speed; audio speed
  modes are default-quality stretching, high-quality stretching
  (Recommended), pitch shifting, and FFmpeg stretching. Speed step is 0.1;
  “Keep playback speed changes” is checked (page 10).

## Skip

- Skip Setup enables skip intervals for Intro (at the start), Ending (at the
  end), and Chapter title(s); all are unchecked in the initial screenshot
  (pages 11-14).
- Interval editor includes start time, reverse playback time, end time,
  length, and storage location (Overall) (page 15).

## Playlist submenu within Playback

- Album: add/edit/delete album, start selected album immediately, open playlist
  storage folder (pages 16-24).
- Playlist: open playlist; remember default playlist/current URL items is
  checked (pages 16, 25-28).
- Playback Queue, Add & Edit, Remove, Sort by, Select, View as, and Playlist
  Settings (pages 16, 29-56).
- Add & Edit includes adding files, folders, URLs, and titles; editing,
  deleting, copying, moving, pasting, and ordering selected entries (pages
  29-36, 45-56).
- Remove includes removing selected/all/duplicate entries and deleting files
  (pages 37-38, 53).
- Sort by includes ascending/descending and metadata/name/extension/size/
  duration/date/path ordering (pages 38, 54).
- Select supports selecting all, inversion, and selection by criteria (pages
  39-40, 55).
- View as offers list and thumbnail sizes/layouts; Playlist Settings include
  list display, thumbnail, tooltip, duplicate, sorting, and playlist loading
  options (pages 40-44, 56).
- Native file dialogs in these screenshots are Windows context, not requested
  Linux features.

## Repeat and seamless playback

- A-B Repeat menu exposes point/segment control and section-repeat settings
  (pages 57-59).
- Repeat Playback choices: Disable, Enable: Repeat playlist, Enable: Repeat
  playing item. Default is Disable (page 60).
- Seamless Playback choices: Disable (Recommended), Enable Playback Multiple
  Files, Enable Preload & Combine Multiple Files. Settings include maximum
  files to process (5), optional preload before playback, streaming media
  buffering, custom audio storage locations, and folder priority (pages
  61-64).

## Playback Settings dialog

Defaults and choices visible on pages 66-73:

- Default window size: 1.0x video output; 320x240; “Operate only with the
  first playback at a runtime” unchecked. Choices include 0.5x, 1.0x, 1.5x,
  2.0x, fullscreen variants, custom, fit to aspect ratio, and maximize
  (pages 66, 73).
- Default window aspect ratio: Do not use (Recommended), 4:3, 16:9, 16:10,
  1.85:1, 2.35:1, Custom (pages 66-67).
- Audio speed control: Use FFmpeg audio time stretching; speed step 0.1
  (pages 66, 68).
- Playback failure: show error in box and stop autoplay (Recommended);
  alternatively show OSD and continue, or show OSD and stop autoplay (page 69).
- Process priority: Above Normal (Recommended); choices Low, Below Normal,
  Normal, High, Realtime (Not recommended) (page 70).
- Repeat video/audio playback: Disable; Repeat playlist; Repeat playing item.
  Shuffle video/audio playback unchecked (pages 66, 71-72).
- Open a file using worker thread: checked. Auto load external audio files,
  load previous/next files in folder, centered window, and display playback
  time in milliseconds: unchecked. Auto rotate based on metadata and auto
  retitle based on metadata: checked (page 66).
- Remember video/audio playback positions: unchecked. Prevent screen saver
  and hide mouse cursor: checked. Close playback at playlist end and move
  played files to Recycle Bin: unchecked (page 66).
- Thumbnail previews: unchecked; include bookmark/chapter title and time
  checked when previews are enabled. Bookmark/chapter markers checked; tooltip
  time and pause while seeking with mouse unchecked (page 66).

## Linux implementation notes

- Chapter playback and seamless multi-file decoding depend on backend-specific
  media capabilities; no Windows-only DirectShow/VMR/EVR behavior is implied.
- Recycle Bin maps to the Linux desktop trash, not permanent deletion.
- Screen positioning and screen-saver inhibition vary by X11/Wayland and
  desktop portal support. Unsupported behavior must be stated rather than
  shown as a nonfunctional option.
- Album-scoped remember-position behavior already exists and remains governed
  by the album checkbox; this Playback menu must not bypass that rule.
