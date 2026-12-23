import 'dart:io';

import 'package:get/get.dart';
import 'package:path/path.dart' as path;
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/core/remote_backend.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/playback/models/video_audio_item.dart';
import 'package:rein_player/features/playlist/controller/album_controller.dart';
import 'package:rein_player/features/playlist/controller/album_content_controller.dart';
import 'package:rein_player/features/playlist/models/album.dart';
import 'package:rein_player/features/playlist/models/playlist_item.dart';

class RemotePlaylistController extends GetxController {
  static RemotePlaylistController get to => Get.find();

  final RemoteBackend _backend = RemoteBackend();
  Album? currentAlbum;
  Uri? _rootUri;
  Directory? _downloadDirectory;
  File? _previousDownload;

  Future<void> loadAlbum(Album album) async {
    currentAlbum = album;
    try {
      _rootUri = RemoteBackend.buildRootUri(album);
      AlbumContentController.to.clearNavigationStack();
      await loadRemoteDirectory(_rootUri.toString());
    } on FormatException catch (error) {
      RpSnackbar.error(message: error.message);
    }
  }

  Future<void> loadRemoteDirectory(
    String location, {
    bool pushStack = true,
  }) async {
    final album = currentAlbum;
    if (album == null) return;

    final uri = Uri.parse(location);
    final root = _rootUri;
    if (root == null ||
        uri.scheme != root.scheme ||
        uri.host != root.host ||
        uri.port != root.port ||
        !uri.path.startsWith(root.path)) {
      RpSnackbar.error(message: 'Remote navigation left the configured root.');
      return;
    }

    final content = AlbumContentController.to;
    content.isLoading.value = true;
    try {
      final items = await _backend.listDirectory(uri, album);
      content.currentContent.value = items
          .where((item) => _isWithinRoot(Uri.parse(item.location), root))
          .toList();
      if (pushStack) content.addToNavigationStack(uri.toString());
      content.canNavigateBack.value = content.canNavigationStackBack();
    } catch (error) {
      RpSnackbar.error(message: 'Could not read remote folder: $error');
    } finally {
      content.isLoading.value = false;
    }
  }

  bool canOpenRemoteItem(String location) {
    final uri = Uri.tryParse(location);
    return uri != null && _findRemoteAlbum(uri) != null;
  }

  Album? _findRemoteAlbum(Uri uri) {
    Album? match;
    var longestRootPath = -1;
    for (final album in AlbumController.to.albums) {
      if (album.type != AlbumType.remoteFileNavigator) continue;
      try {
        final root = RemoteBackend.buildRootUri(album);
        if (_isWithinRoot(uri, root) && root.path.length > longestRootPath) {
          match = album;
          longestRootPath = root.path.length;
        }
      } on FormatException {
        continue;
      }
    }
    return match;
  }

  bool _isWithinRoot(Uri uri, Uri root) =>
      uri.scheme == root.scheme &&
      uri.host == root.host &&
      uri.port == root.port &&
      uri.path.startsWith(root.path);

  Future<bool> openRemoteItem(PlaylistItem item) async {
    if (item.isDirectory) return false;

    final uri = Uri.tryParse(item.location);
    if (uri == null) return false;
    var album = currentAlbum;
    if (album == null || _rootUri == null || !_isWithinRoot(uri, _rootUri!)) {
      album = _findRemoteAlbum(uri);
      if (album == null) return false;
      currentAlbum = album;
      _rootUri = RemoteBackend.buildRootUri(album);
    }
    final activeAlbum = album;

    File? download;
    try {
      _downloadDirectory ??=
          await Directory.systemTemp.createTemp('rein-player-remote-');
      final uri = Uri.parse(item.location);
      final filename = path.basename(uri.path);
      download = File(
        path.join(
          _downloadDirectory!.path,
          '${DateTime.now().microsecondsSinceEpoch}-$filename',
        ),
      );
      await _backend.downloadToFile(uri, activeAlbum, download);
      if (currentAlbum?.id != activeAlbum.id) {
        await download.delete();
        return false;
      }
      await VideoAndControlController.to.loadVideoFromUrl(
        VideoOrAudioItem(
          item.name,
          item.location,
          playbackLocation: download.path,
        ),
      );
      AlbumController.to.updateAlbumCurrentItemToPlay(item.location);
      await AlbumController.to.dumpAllAlbumsToStorage();
      final previous = _previousDownload;
      _previousDownload = download;
      if (previous != null && await previous.exists()) {
        await previous.delete();
      }
      return true;
    } catch (error) {
      if (download != null && await download.exists()) {
        await download.delete();
      }
      RpSnackbar.error(message: 'Could not open remote media: $error');
      return false;
    }
  }

  @override
  void onClose() {
    final directory = _downloadDirectory;
    if (directory != null && directory.existsSync()) {
      directory.deleteSync(recursive: true);
    }
    super.onClose();
  }
}
