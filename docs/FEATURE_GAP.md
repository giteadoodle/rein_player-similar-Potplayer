# PotPlayer Feature Gap

## Subtitles

| Fitur | PDF dan halaman | Ada/sebagian/belum/tidak bisa di Linux | Bukti di kode | Cara implementasi | Kesulitan | Prioritas |
|---|---:|---|---|---|---|---|
| Copy current subtitle to clipboard | Subtitles.pdf 92, 95 | Ada | `SubtitleController.copyCurrentSubtitleToClipboard` dan menu Subtitles; commit `feature/subtitles-copy-current` | Menyalin isi subtitle eksternal yang sudah dimuat ke clipboard sistem dan menampilkan notifikasi | Rendah | P2 |
| Add/Select Subtitles | Subtitles.pdf 2-5, 92 | Ada | `SubtitleController.loadSubtitle` dan menu Subtitles | Dukungan SRT, VTT, ASS, SSA sudah tersedia | Rendah | P0 |
| Show/Hide Subtitle | Subtitles.pdf 92 | Ada/sebagian | `SubtitleController.toggleSubtitle`; belum ditambahkan sebagai item menu dengan label Show/Hide | Sinkronkan state menu dengan toggle dan pintasan | Rendah | P1 |
| Browse/Edit/Sync Subtitles | Subtitles.pdf 93-123 | Belum | Tidak ada browser/editor subtitle di repo | Tambahkan browser cue, sinkronisasi, pencarian, dan penyimpanan | Tinggi | P1 |
| Subtitle font/style | Subtitles.pdf 14-20, 85-91 | Ada/sebagian | `SubtitleStylingController`, `SubtitleSettingsModal` | Selesaikan outline, letter spacing, scale, ASS/SSA libass dan opsi rendering Linux | Sedang | P1 |
| Adjust Subtitle Sync | Subtitles.pdf 21-26 | Belum | Tidak ada offset sinkronisasi subtitle di kode | Gunakan MPV/subtitle delay dan simpan offset per pemutaran | Sedang | P1 |
| Language/track priority | Subtitles.pdf 25-26 | Belum | Pemilihan `SubtitleTrack.auto()` belum memiliki preferensi bahasa/track | Tambahkan konfigurasi preferensi dan pemilihan track embedded/external | Sedang | P1 |
| Subtitle fade/3D/location | Subtitles.pdf 30-32 | Sebagian/tidak bisa langsung | Tidak ada pengaturan fade/3D/storage folder | Fade dan lokasi penyimpanan dapat ditambahkan; mode 3D spesifik Windows perlu penyesuaian Linux/MPV | Tinggi | P3 |
| Subtitle uploader | Subtitles.pdf 34-35 | Belum | Tidak ada integrasi upload subtitle | Membutuhkan provider API, autentikasi, metadata video, dan ketentuan layanan | Tinggi | P3 |
| Subtitle search providers | Subtitles.pdf 36-45 | Ada/sebagian | `SubtitleSearchService` membuka pencarian situs OpenSubtitles, Napisy24, Podnapisi, SubDL, Titlovi, YSUB | API provider belum diklaim; pencarian web dapat digunakan tanpa API key, sedangkan unduh otomatis perlu integrasi API khusus | Tinggi | P2 |
| Subtitle downloader | Subtitles.pdf 41-42 | Belum | Tidak ada dialog downloader | Tambahkan pencarian, daftar hasil, preview, penyimpanan dan filter bahasa | Tinggi | P2 |
| Subtitle translation | Subtitles.pdf 46-58 | Belum | Tidak ada engine terjemahan subtitle | Integrasi backend API/lokal terpisah; rahasiakan API key dan hindari pengiriman teks tanpa persetujuan | Tinggi | P2 |
| LibreTranslate | Subtitles.pdf 50-53 | Ada | `SubtitleTranslationService` mendukung endpoint LibreTranslate | Endpoint self-hosted dengan Argos; API key dan endpoint dapat dikonfigurasi | Sedang | P3 |
| LM Studio translation | Subtitles.pdf 50-53 | Ada | `SubtitleTranslationService` mendukung API OpenAI-compatible | Endpoint lokal, model, dan API key dapat dikonfigurasi | Sedang | P3 |
| DeepL/Google/Microsoft/Yandex translation | Subtitles.pdf 50-58 | Ada/sebagian | Backend konfigurabel tersedia; API key dan ketentuan akun diperlukan | Menjalankan API penyedia dengan persetujuan pengguna | Tinggi | P2 |
| Create subtitles with Whisper | Subtitles.pdf 60-83 | Ada/sebagian | `WhisperSubtitleService` dan dialog Faster-Whisper CPU | Runtime Python diinstal saat digunakan; model dan unduhan ditangani saat transkripsi | Tinggi | P2 |
| Faster-Whisper | Subtitles.pdf 66-69 | Ada sebagai runtime eksternal CPU/CUDA/BLAS | `WhisperSubtitleService` menginstal Faster-Whisper ke virtualenv pengguna | Paket Python opsional; model diunduh saat digunakan | Sedang | P2 |
| Whisper Vulkan/BLAS/CUDA | Subtitles.pdf 74-81 | Ada sebagai runtime opsional | Dialog Whisper menyediakan CPU, BLAS, Vulkan, CUDA; Faster-Whisper memakai CTranslate2, Vulkan memakai build whisper.cpp lokal | BLAS dapat memakai OpenBLAS melalui paket `libopenblas0`; CUDA memerlukan driver NVIDIA, CUDA/CuDNN, dan paket pip; Vulkan memerlukan `libvulkan1`, `glslc`, CMake/Ninja/Git | Tinggi | P3 |
| Whisper model generic `large` | Subtitles.pdf 68, 81 | Ada sebagaimana arahan implementasi | Belum ada file model pilihan di repo | Memetakan `large` ke `large-v3`; kecilkan risiko memilih model lama | Rendah | P2 |
| Subtitle processing settings | Subtitles.pdf 85-91 | Sebagian | Styling aktif sebagian; tidak ada semua opsi rendering | Tambahkan libass/display engine, HTML tags, border style, smooth output sesuai kemampuan MPV/Linux | Sedang | P2 |
| Subtitle Browser/editor | Subtitles.pdf 93-123 | Ada/sebagian | `SubtitleBrowserDialog` dan `SubtitleCueParser` | Daftar cue, pencarian, edit teks, shift ±0.5 detik, apply dan save SRT | Sedang | P1 |
| Sinkronisasi offset subtitle | Subtitles.pdf 21-24 | Ada | Browser dan dialog Language/Sync menyimpan offset serta mengatur `sub-delay` MPV | Sinkronisasi cue dan offset runtime MPV | Rendah | P1 |
| Preferensi bahasa dan track | Subtitles.pdf 25-26 | Ada/sebagian | `SubtitleLanguageSyncDialog` menyimpan preferensi dan mengatur `slang`/`secondary-sid` MPV | Pemilihan track embedded/external masih terbatas API MPV dan metadata video | Sedang | P1 |
| Fade/3D subtitle | Subtitles.pdf 30-32 | Ada untuk SBS/TAB | `SubtitleFade3DDialog` mengatur fade dan filter MPV/libavfilter `stereo3d` untuk SBS/TAB | Filter menghasilkan output left-view/2D dan membutuhkan codec/libavfilter kompatibel | Tinggi | P2 |
| Download/upload subtitle provider | Subtitles.pdf 34-45 | Ada untuk OpenSubtitles API | Dialog API mendukung API key, pencarian, download, dan upload OpenSubtitles; provider lain memakai pencarian situs/URL | Provider tambahan memerlukan endpoint, autentikasi, dan ketentuan API khusus | Tinggi | P2 |
| Penyimpanan subtitle dan metadata | Subtitles.pdf 42, 95 | Ada/sebagian | Save SRT, Save next to video, browser save | Metadata episode/video belum lengkap di semua format | Sedang | P1 |
| Subtitle ASS/libass dan rendering lanjutan | Subtitles.pdf 85-91 | Ada/sebagian | `SubtitleProcessingDialog` mengatur libass, override style, margin, dan HTML state | HTML tags, border, smoothing, dan rendering bitmap perlu verifikasi MPV/libass | Sedang | P1 |
| Whisper real-time chunk | Subtitles.pdf 72-83 | Ada untuk chunk sinkron | Dialog dan service mengekstrak chunk dari posisi pemutaran dan menggabungkan cue | Live mode menggunakan interval FFmpeg/Whisper; bukan streaming WebSocket, tetapi kompatibel Debian/Ubuntu | Tinggi | P2 |

## Video

| Fitur | PDF dan halaman | Ada/sebagian/belum/tidak bisa di Linux | Bukti di kode | Cara implementasi | Kesulitan | Prioritas |
|---|---:|---|---|---|---|---|
| Transformasi/flip/rotate | Video.pdf 62 | Ada | `VideoProcessingController.applyTransform` | MPV `vf=hflip,vflip,transpose` | Rendah | P1 |
| Warna | Video.pdf 1, 62 | Ada | `VideoProcessingController.applyColor` | MPV brightness/contrast/saturation/hue | Rendah | P1 |
| Resize | Video.pdf 38-43 | Ada | `applyResize` | MPV FFmpeg `scale` filter | Rendah | P1 |
| Deinterlace | Video.pdf 45-54 | Ada | `applyDeinterlace` | MPV `deinterlace` dan libavfilter yadif | Rendah | P1 |
| Crop/extend | Video.pdf 56-58 | Ada/sebagian | `applyCrop` | libavfilter crop; extend border memerlukan pad | Sedang | P1 |
| Effects/deband/denoise/sharpen | Video.pdf 62 | Ada/sebagian | `applyEffect` | MPV/libavfilter deband/hqdn3d/unsharp/yadif | Sedang | P1 |
| Pixel shader GLSL | Video.pdf 3-21 | Ada | `loadPixelShader`/`clearPixelShader` | File .glsl/.hook diterapkan melalui MPV `glsl-shaders` | Sedang | P2 |
| VapourSynth script | Video.pdf 93-94 | Ada/sebagian | `loadVapourSynthScript` | MPV `vapoursynth=` jika build MPV menyediakan plugin; paket opsi vapoursynth | Sedang | P2 |
| Frame capture | Video.pdf 69-72 | Ada | `VideoCaptureService.captureFrame` | FFmpeg frame extraction pada posisi pemutaran | Rendah | P1 |
| Consecutive capture | Video.pdf 69-72 | Ada | `captureConsecutive` | FFmpeg berulang pada interval waktu | Rendah | P1 |
| Thumbnail sheet | Video.pdf 66-67 | Ada | `createThumbnail` | FFmpeg fps/scale/tile | Rendah | P1 |
| Video recorder | Video.pdf 75-84 | Ada | `startRecording`/`stopRecording` | FFmpeg libx264/AAC ke MKV | Sedang | P1 |
| 3D MVC | Video.pdf 22-35 | Tidak bisa langsung | Tidak ada decoder MVC native Linux | Codec/decoder MPV spesifik; tidak wajib untuk lane pertama | Tinggi | P3 |
| API subtitle provider custom | PDF Subtitles provider | Ada | Dialog API mendukung preset OpenSubtitles dan mode custom; endpoint, header, parameter, response field, download dan upload dapat diisi pengguna | Provider manapun dapat dicoba tanpa kredensial bawaan; validitas API tetap ditentukan provider | Sedang | P1 |
| 3D format comprehensive | Video.pdf 22-35 | Ada/sebagian | `Stereo3DProfile` mendukung SBS, TAB, interleaved, checkerboard, alternating, anaglyph, mono, frame pack | Native H264-MVC decoding tetap bergantung decoder/driver; conversion menggunakan FFmpeg/libavfilter | Tinggi | P1 |
| AviSynth | Video.pdf 89-90 | Tidak bisa di Linux | Tidak ada integrasi AviSynth | AviSynth Windows-only; tidak ditambahkan | Tinggi | P3 |
| Direct3D processing | Video.pdf 97-105 | Tidak bisa di Linux | Tidak ada renderer Direct3D Linux | Abaikan D3D; gunakan MPV/libavfilter Linux | Tinggi | P3 |

## Playback backend Linux

| Backend | Status | Implementasi |
|---|---|---|
| MPV | Utama dan terintegrasi UI | Media, subtitle, seek, volume, dan property MPV native |
| GStreamer | Real pada Linux, bukan sekadar pilihan | `playbin` native, seek/volume/play/pause/position/duration |
| VLC | Real pada Linux, bukan sekadar pilihan | `libvlc_media_player`, seek/volume/play/pause/position/duration |

- GStreamer dan VLC memakai Flutter `FlPixelBufferTexture`; GStreamer mengirim frame RGBA dari `appsink`, VLC mengirim frame melalui callback video ke buffer pixel bersama.
- Warna dasar VLC memiliki adjustment API.
- Subtitle eksternal dari konten data ditulis ke file SRT sementara untuk GStreamer/VLC.
