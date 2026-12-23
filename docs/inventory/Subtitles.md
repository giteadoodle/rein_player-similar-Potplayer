# Inventaris PotPlayer - Subtitles

Sumber: `PotPlayer/Subtitles.pdf`

- Jumlah halaman: 123
- Format halaman: gambar/tangkapan layar (sumber PDF tidak memiliki lapisan teks)
- Metode inventaris: seluruh halaman dirender dan diperiksa sebagai gambar; OCR digunakan sebagai bantuan untuk teks yang sulit dibaca

## 1. Menu utama

### Subtitles

Halaman referensi utama: 92.

Menu/Submenu:
- Add/Select Subtitles
- Show/Hide Subtitles — `Alt+H`
- Browse/Edit/Sync Subtitles — `Alt+E`
- Input Subtitles — `Alt+P`
- Display on Video (TV-OUT)
- Display on Overlay/VMR/EVR Surface
- Subtitle Font Renderer
- Subtitle Style
- Subtitle Sync
- Subtitle Saving
- Stereo 3D Subtitle Mode
- Subtitle Searching
- Subtitle Translation
- Create subtitles from audio
- Create subtitles from audio (Real-time)
- Copy current subtitle to clipboard
- Display bitmap subtitles outside the video
- Display text subtitles inside the video
- Force subtitles to display under the video
- Enable ASS/SSA subtitle animations
- Use opaque box border style
- Use fade effect
- Use smooth output on VMR/EVR surface
- Subtitle Processing Settings

Status/opsi radio pada tangkapan layar halaman 92:
- Display on Video (TV-OUT): opsi radio
- Display on Overlay/VMR/EVR Surface: opsi radio, terlihat aktif
- Display bitmap subtitles outside the video: opsi aktif
- Display text subtitles inside the video: opsi aktif
- Use smooth output on VMR/EVR surface: opsi aktif

## 2. Pemilihan, pembukaan, dan pemasukan subtitle

### Buka file subtitle

- Menu: Subtitles -> Add/Select Subtitles
- Pintasan: tidak terlihat pada PDF
- Dialog: `Open`
- Penyaring file: `Subtitle files`
- Halaman: 2-5
- Nilai/opsi:
  - Pemilihan satu atau beberapa file subtitle
  - Semua berkas dapat dipilih melalui penyaring umum
- Tidak ada nilai default yang tertera

### Input Subtitle

- Menu: Subtitles -> Input Subtitles
- Pintasan: `Alt+P`
- Dialog: `Subtitle Input (During playback, press enter to activate it)`
- Halaman: 10
- Opsi:
  - Direct input
  - Line/File input
- Cara penggunaan: langsung mengetik subtitle saat pemutaran, tekan Enter untuk mengaktifkan
- Tidak ada nilai default yang tertera

### Tambah/pilih subtitle

- Menu: Subtitles -> Add/Select Subtitles
- Halaman: 3, 92
- Berfungsi sebagai submenu untuk memilih subtitle internal/eksternal; detail daftar tidak seluruhnya terbaca pada PDF

## 3. Subtitle Font

### Font klasik

- Halaman: 14, 17
- Dialog: `Font`
- Opsi:
  - Font
  - Font style
  - Size
  - Strikeout
  - Underline
  - Color
  - Script/charset
- Contoh/default yang terlihat:
  - Font: Segoe UI
  - Font style: Bold
  - Size: 18
- Tombol: OK, Cancel

### Subtitle Font Style Settings

- Menu: Subtitles -> Subtitle Font Renderer
- Halaman: 15-20
- Dialog: `Font Style`

Opsi dan nilai default yang terlihat:
- Default font: Segoe UI
- Size: 18
- Alternative font: Segoe UI
- Letter spacing: 0
- Restrict fonts to Korean alphabet: tidak aktif
- Charset: Default (Recommended)
- Line spacing: 107.5%
- Scale X: 100%
- Scale Y: 100%
- Ruby position: 0 atau 9; PDF menunjukkan variasi/tampilan yang berbeda antar halaman
- Paragraph align: Center
- Horizontal position (%): 50
- Vertical position (%): 95
- Top margin: 5
- Left margin: 5
- Right margin: 5
- Bottom margin: 5
- Outline:
  - Width/depth
  - Ind outline
  - Shadow: 3
  - Outline blur: 0
  - Outline gaussian blur: 0
- Opsi:
  - Use outline background (uses 1st outline color)
  - Scale outline/shadow
  - Opaque box
  - Scale 2nd outline
  - Enable
- Halaman 18 juga menampilkan pilihan charset: Latin/Default, Korean 949, Simplified Chinese GBK 936, Traditional Chinese Big5 950, Japanese Shift-JIS 932, Thai 874, Central Europe 1250, Cyrillic, dan lainnya

### Pemilihan warna

- Dialog: `Color`
- Halaman: 20
- Mode:
  - Basic colors
  - Custom colors
- Opsi: Hue, Red, Green, Blue, Saturation, Luminance
- Tombol: Add to Custom Colors, OK, Cancel

## 4. Sinkronisasi dan Bahasa

### Adjust Sync

- Menu: Subtitles -> Subtitle Sync
- Halaman: 21-24
- Dialog: `Adjust Sync`
- Tombol: OK, Cancel
- Nilai tepat tidak seluruhnya terbaca pada tangkapan halaman

### Language/Sync/Other

- Dialog pengaturan pada: Subtitles -> Subtitle Sync atau pengaturan subtitle
- Halaman: 25-26

Opsi dan nilai:
- Tab/bagian `Language`
- Subtitle priority:
  - Default (Recommended)
  - Prefer external subtitles
  - Prefer embedded subtitle
  - Allow external subtitles only (ignores embedded subtitles)
- Preferred languages: dapat berisi daftar kode bahasa, contoh pada halaman: forced, English, default, eng, en, english
- 2nd preferred languages: daftar teks bebas
- Don't auto select non-preferred subtitle languages
- 2nd subtitle position: 5%
- Prefer multiple languages of SMI subtitle
- Invert screen position of multiple languages if preferred langs doesn't match
- Turn on 2nd subtitle output when different subtitles are available
- Show auto-generated subtitles
- Remember subtitle track selections

Sinkronisasi:
- Subtitle sync step: 0.5 s
- Sync button step: 5 s
- Maximum sync range: 50 s
- Keep subtitle sync changes over whole runtime
- Max showing period: 60 s
- Min showing period: 0 s
- Allow overlapping subtitle time periods

## 5. Fade, 3D, dan lokasi penyimpanan

### Fade/3D/Location

- Menu: Subtitles -> Stereo 3D Subtitle Mode atau pengaturan terkait
- Halaman: 30-32
- Bagian `Subtitle Fade Effect`
- Opsi:
  - Enable Fade In
  - Fade In: 20% (nilai yang terlihat)
  - Fade Out: 20% (nilai yang terlihat)
- Bagian `Stereo 3D Subtitle Mode`
- Nilai:
  - Disable (Recommended)
  - Enable SBS (Side by Side)
  - Enable TAB (Top and Bottom)
- Opsi:
  - Width depth: 3
  - Height depth: 0
  - Pixel Scaling
  - Scale subtitles after output
  - Override depth of 3D subtitles
  - Auto determine 3D subtitle mode from video filename
- Bagian `Custom Subtitle Storage Location`
- Opsi:
  - Tambah folder
  - Hapus folder
  - Naik/turun prioritas
  - Prioritize the specified folder
- Dialog pemilihan folder tersedia pada halaman 32

## 6. Upload subtitle

### Subtitle Uploader

- Menu: Subtitles -> Subtitle Saving atau upload subtitle
- Halaman: 34-35
- Bagian/kolom:
  - Upload Subtitles
  - Provider
  - Account
  - Subtitle
  - Video title
  - Replace subtitle
  - Replace video
  - Delete
  - Edit
  - Upload
  - Setting
  - Close
- Provider yang terlihat: OpenSubtitles
- Format yang terlihat: SRT
- Dialog pemilihan file subtitle tersedia pada halaman 35

## 7. Pencarian subtitle online

### Subtitle Searching / Online Subtitle Database

- Menu: Subtitles -> Subtitle Searching
- Halaman: 36-45
- Subbagian:
  - Online Subtitle Database
  - Subtitle Uploader

Opsi:
- Auto search: Never
- Setelah pencarian: Do nothing
- Exclusion patterns
- Show the dialog when subtitles are found with auto search
- Find only subtitles that exactly match filenames
- Load the first found subtitle
- Add all found subtitle
- Add only subs in preferred langs
- Provider
- Features
- Account
- Supported languages

Provider yang tercantum:
- Napisy24
- OpenSubtitles
- Podnapisi
- SubDL
- Titlovi
- YSUB

Provider memiliki fitur download/upload dan mendukung format serta bahasa yang berbeda. Tidak ada akun API universal yang tertera sebagai default.

### Subtitle Downloader

- Halaman: 41-42
- Dialog: `Subtitle Downloader`
- Kolom pencarian:
  - Title
  - Search by title
  - Language
  - Provider
  - File
  - Format
- Tombol:
  - Load selected subtitle
  - Save selected subtitle as
  - Open subtitle's webpage
  - Add checked ones
  - Save checked ones
  - Resend request
  - Settings
  - Close
- Dialog edit properti berkas subtitle menampilkan metadata:
  - title
  - country
  - year
  - month
  - day
  - episodeName
  - seasonNumber
  - episodeNumber
  - channelName
  - formatName
  - audioCodec
  - audioChannel
  - videoEncoder
  - videoCodec

### File ekstensi pencarian

- Halaman: 39
- Folder: `Extension/Subtitle/Search`
- Ekstensi terlihat untuk Napisy24, OpenSubtitles, Podnapisi, dan provider lain

## 8. Terjemahan subtitle

### Subtitle Translation

- Menu: Subtitles -> Subtitle Translation
- Halaman: 46-58
- Dialog utama: `Subtitle Translation`
- Subbagian:
  - Online Subtitle Translation

Opsi:
- Auto translation: Do not use
- Lang(s) to translate
- Screen placement:
  - Show translation only
  - Show translation at top of source subtitles
  - Show translation at bottom of source subtitles
- Translation engine
- Provider
- Account
- Source Language
- Translation Language

Engine/provider yang terlihat:
- Bing translate
- DeepL translate
- Google translate
- Libre Translate
- LM Studio translate
- Naver Papago translate (NMT)
- Yandex translate
- Sogou translate

Pengaturan provider:
- Halaman 55 menampilkan Google Translate dengan:
  - Filename
  - Title
  - Description
  - Source: Auto detect
  - Setting
  - Translation: English
  - Real-time subtitle translation test
  - Tombol Test, OK, Cancel
- Halaman 56 menampilkan dialog API key Google
- Tidak ada nilai API/key default

Bahasa:
- Halaman 57-58 menampilkan daftar panjang bahasa sumber/tujuan, termasuk Arabic, Bulgarian, Catalan, Chinese simplified/traditional, Croatian, Czech, Dutch, English, Esperanto, Estonian, Filipino, Finnish, French, Galician, Georgian, German, Greek, Gujarati, Hausa, Hebrew, Hindi, Hmong, Hungarian, Icelandic, Igbo, Indonesian, dan bahasa lain

File ekstensi:
- Halaman 54
- Folder: `Extension/Subtitle/Translate`
- Ekstensi terlihat untuk bing, DeepL, Google, dan provider lainnya

## 9. Pembuatan subtitle dari audio

### Whisper AI Engine

- Menu: Subtitles -> Create subtitles from audio
- Halaman: 60-74, 78-83
- Submenu: Create subtitles from audio -> Whisper AI engine
- Implementasi/engine yang terlihat:
  - whisper.cpp CPU
  - whisper.cpp BLAS
  - whisper.cpp Vulkan
  - whisper.cpp CUDA
  - Faster-Whisper
  - Whisper Const-me
- Halaman 61 dan 62 menampilkan folder engine
- Halaman 74 menampilkan folder Modul/Whisper dan backend `Const-me`, `cpu`, `Vulkan`, serta executable `whisper-bin`

Dialog `Create subtitles from audio`:
- Halaman: 66-71
- Opsi:
  - Engine
  - Download
  - Additional parameter
  - Show option
  - Language
  - Applying voice emphasis filter when extracting speech
  - Use VAD filter
  - Sound notification when translation is complete
  - Auto Start
  - Save subtitles in same folder as video, jika memungkinkan
  - Progress
  - Close
- Opsi Auto Start yang terlihat:
  - If there are no subtitles
  - Automatically generated when playback starts
  - Do not use
- Default yang terlihat pada tangkapan: tidak ada subtitle/existing state untuk mode pertama

Model:
- Whisper.cpp: tiny, base, small, medium, large, large-v1, large-v2, large-v3, large-v3-turbo
- Faster-Whisper: tiny, tiny.en, base, base.en, small, small.en, medium, medium.en, large, large-v1, large-v2, large-v3, large-v3-turbo
- Halaman 68 menampilkan daftar model Faster-Whisper
- Halaman 81 menampilkan daftar model umum yang sama
- Nilai default yang terlihat: tiny (halaman 81), dengan rekomendasi Vulkan pada halaman 78/80

Bahasa:
- Halaman 70-82 menampilkan daftar Auto plus bahasa seperti English, Korean, Japanese, German, Russian, French, Portuguese, Turkish, Polish, Catalan, Dutch, Arabic, Swedish, Italian, Indonesian, Hindi, Finnish, Vietnamese, Hebrew, Ukrainian, Greek, Malayalam, Welsh, Slovak, Telugu, Persian, Latvia, dan banyak lainnya
- Dialog konfirmasi unduhan engine muncul sebelum download (halaman 83)

## 10. Real-time audio-to-subtitle

- Menu: Subtitles -> Create subtitles from audio (Real-time)
- Halaman: 72-83
- Dialog: `Create subtitles from audio (Real-time)... - Beta`
- Opsi yang terlihat:
  - Using condition
    - Not used
    - Use if no subtitles
    - Use only when generating subtitles from sound is not possible
  - Delay
    - Always use
    - Use if there are no subtitles
  - Engine/update/download
  - Language
  - Applying voice emphasis filter
  - Paragraph alignment
- Engine default/rekomendasi yang terlihat: whisper.cpp Vulkan (Recommended)
- Model default yang terlihat: tiny

## 11. Pengaturan tampilan subtitle

### Subtitle Processing Settings

- Menu: Subtitles -> Subtitle Processing Settings
- Halaman: 85-91
- Dialog: `Subtitle Setting`

Opsi utama:
- Output:
  - Display on Overlay/VMR/EVR surface
  - Display on video (TV-OUT)
- Display engine:
  - Use default engine (Recommended)
- Font rendering:
  - GDI - High compatibility, reasonable speed
  - FreeType - Medium compatibility, fast speed
  - DirectWrite - Medium compatibility, fast speed
- ASS/SSA subtitle style:
  - Use style defined in subtitle (Recommended)
  - Use libass for ASS/SSA subtitle, other use default engine
  - Use libass for all subtitles
  - Auto selection
  - Override default style only
  - Override all style
  - Override font face only
- Ignore HTML tags
- Absolute size
- Relative size
- Font face
- Font color
- All fonts
- All styles
- Show subtitle
- Display bitmap subs outside the video
- Use smooth output on VMR/EVR surface
- Display text subs inside the video
- Correct AR with subs on top/bottom
- Render subtitle in 3D
- Other kombinasi tampilan yang terlihat pada halaman 85-91

## 12. Subtitle Browser

- Menu: Subtitles -> Browse/Edit/Sync Subtitles
- Pintasan: `Alt+E`
- Halaman: 8, 93-123
- Dialog: `Subtitle Browser`

Kolom/indikator:
- Daftar subtitle track
- Daftar cue subtitle dengan waktu mulai dan waktu akhir
- Durasi cue dalam milidetik
- Indikator track aktif/default
- Search field
- Kontrol navigasi waktu dan subtitle
- Tombol/text alignment: Left, Center, Right, Justify
- Kontrol jump/seek dan prev/next subtitle

Fungsi yang terlihat pada menu konteks:
- Apply subtitle sync
- Save subtitle as video filename
- Save subtitle as
- Save translation when saving subtitles
- Halaman 95 menampilkan pintasan:
  - Apply subtitle sync: `Alt+S`
  - Save subtitle as video filename: `Ctrl+Shift+S`
  - Save subtitle as: `Ctrl+Alt+S`
- Opsi: Save translation when saving subtitles

Representasi file:
- Halaman 93 menampilkan subtitle ASS untuk beberapa bahasa: English, Portuguese (Brazil), Spanish
- Browser dapat menampilkan beberapa track secara paralel

## 13. Pintasan yang teridentifikasi

- Show/Hide Subtitles: `Alt+H`
- Browse/Edit/Sync Subtitles: `Alt+E`
- Input Subtitles: `Alt+P`
- Apply subtitle sync di Subtitle Browser: `Alt+S`
- Save subtitle as video filename: `Ctrl+Shift+S`
- Save subtitle as: `Ctrl+Alt+S`
