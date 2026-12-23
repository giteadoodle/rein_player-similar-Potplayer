import '../locale_keys.dart';
import 'en.dart';

class IdTranslations {
  IdTranslations._();

  static final Map<String, String> translations =
      Map<String, String>.from(EnTranslations.translations)
        ..addAll({
          LocaleKeys.success: 'Berhasil',
          LocaleKeys.error: 'Kesalahan',
          LocaleKeys.info: 'Informasi',
          LocaleKeys.warning: 'Peringatan',
          LocaleKeys.close: 'Tutup',
          LocaleKeys.cancel: 'Batal',
          LocaleKeys.confirm: 'Konfirmasi',
          LocaleKeys.delete: 'Hapus',
          LocaleKeys.clearAll: 'Hapus Semua',
          LocaleKeys.noVideoPlaying: 'Tidak ada video yang sedang diputar',
          LocaleKeys.menuOpenFile: 'Buka File',
          LocaleKeys.menuSubtitles: 'Subtitle',
          LocaleKeys.menuAlbumFavorites: 'Album/Favorit',
          LocaleKeys.menuAddCurrentItemToFavorites:
              'Tambahkan Item Saat Ini ke Favorit',
          LocaleKeys.menuAddCurrentFolderToFavorites:
              'Tambahkan Folder Saat Ini ke Favorit',
          LocaleKeys.menuEditFavorites: 'Edit Favorit',
          LocaleKeys.menuTools: 'Alat',
          LocaleKeys.menuClosePlayback: 'Tutup Pemutaran',
          LocaleKeys.menuPlayback: 'Pemutaran',
          LocaleKeys.menuAddSubtitle: 'Tambah Subtitle',
          LocaleKeys.menuDisableSubtitle: 'Nonaktifkan Subtitle',
          LocaleKeys.menuShowHideSubtitles: 'Tampilkan/Sembunyikan Subtitle',
          LocaleKeys.menuSubtitleSync: 'Sesuaikan Sinkronisasi Subtitle',
          LocaleKeys.menuSubtitleSettings: 'Pengaturan Subtitle',
          LocaleKeys.menuSearchOnlineSubtitle: 'Cari Subtitle Online',
          LocaleKeys.menuSubtitleSearchSettings: 'Akun OpenSubtitles...',
          LocaleKeys.menuTranslateSubtitle: 'Terjemahkan Subtitle yang Dimuat',
          LocaleKeys.menuGenerateSubtitle: 'Buat Subtitle dari Audio',
          LocaleKeys.menuSaveSubtitleAsVideo:
              'Simpan Subtitle dengan Nama Video',
          LocaleKeys.menuSaveSubtitleAs: 'Simpan Subtitle Sebagai...',
          LocaleKeys.menuSubtitleLimits: 'Ketersediaan Fitur Subtitle Linux',
          LocaleKeys.subtitleTitle: 'Pengaturan Subtitle',
          LocaleKeys.subtitleSyncTitle: 'Sinkronisasi Subtitle',
          LocaleKeys.subtitleSyncReset: 'Atur Ulang',
          LocaleKeys.subtitleSearchTitle: 'Cari di OpenSubtitles',
          LocaleKeys.subtitleSearchHint: 'Judul film atau episode',
          LocaleKeys.subtitleLanguage: 'Bahasa subtitle',
          LocaleKeys.subtitleSearch: 'Cari',
          LocaleKeys.subtitleSearchNoResults: 'Subtitle tidak ditemukan.',
          LocaleKeys.subtitleConfigureProvider: 'Atur OpenSubtitles',
          LocaleKeys.subtitleApiKey: 'Kunci API OpenSubtitles',
          LocaleKeys.subtitleAccountName: 'Nama pengguna OpenSubtitles',
          LocaleKeys.subtitleAccountPassword: 'Kata sandi OpenSubtitles',
          LocaleKeys.subtitleCredentialsSaved:
              'Kredensial OpenSubtitles disimpan di keyring sistem.',
          LocaleKeys.subtitleDownload: 'Unduh dan muat',
          LocaleKeys.subtitleTranslationTitle: 'Terjemahan Subtitle Offline',
          LocaleKeys.subtitleSourceLanguage: 'Bahasa sumber',
          LocaleKeys.subtitleTargetLanguage: 'Bahasa tujuan',
          LocaleKeys.subtitleTranslationDisplay: 'Tampilan',
          LocaleKeys.subtitleTranslationOnly: 'Hanya terjemahan',
          LocaleKeys.subtitleOriginalFirst: 'Asli, lalu terjemahan',
          LocaleKeys.subtitleTranslationFirst: 'Terjemahan, lalu asli',
          LocaleKeys.subtitleTranslationApplied:
              'Subtitle terjemahan sedang ditampilkan.',
          LocaleKeys.subtitleTranslationNoFile:
              'Muat subtitle SRT atau WebVTT terlebih dahulu.',
          LocaleKeys.subtitleRestoreOriginal: 'Pulihkan yang asli',
          LocaleKeys.subtitleOriginalRestored: 'Subtitle asli dipulihkan.',
          LocaleKeys.subtitleTranslate: 'Terjemahkan',
          LocaleKeys.subtitleWhisperTitle: 'Buat Subtitle dengan Whisper',
          LocaleKeys.subtitleWhisperModel: 'Model',
          LocaleKeys.subtitleWhisperLanguage: 'Bahasa lisan',
          LocaleKeys.subtitleWhisperAuto: 'Deteksi otomatis',
          LocaleKeys.subtitleWhisperEnglish: 'Inggris',
          LocaleKeys.subtitleWhisperIndonesian: 'Indonesia',
          LocaleKeys.subtitleWhisperDownloading: 'Mengunduh model suara…',
          LocaleKeys.subtitleWhisperConverting:
              'Mengekstrak audio dengan FFmpeg…',
          LocaleKeys.subtitleWhisperTranscribing: 'Mentranskripsi dengan CPU…',
          LocaleKeys.subtitleWhisperLocalMediaRequired:
              'Whisper memerlukan file media lokal.',
          LocaleKeys.subtitleMissingFile:
              'File subtitle yang disimpan sudah tidak ada.',
          LocaleKeys.subtitleLocalVideoRequired:
              'Menyimpan dengan nama video memerlukan file video lokal.',
          LocaleKeys.subtitleNoFileToSave:
              'Muat file subtitle eksternal terlebih dahulu.',
          LocaleKeys.subtitleSaved: 'Subtitle disimpan',
          LocaleKeys.subtitleSavedMsg: 'File subtitle berhasil disimpan.',
          LocaleKeys.subtitleTranslationPrivacy:
              'Argos Translate berjalan secara lokal. Teks subtitle tidak dikirim ke layanan cloud.',
          LocaleKeys.subtitleWhisperPrivacy:
              'Whisper berjalan secara lokal menggunakan CPU. Model diunduh saat pertama kali digunakan; media tidak diunggah.',
        });
}
