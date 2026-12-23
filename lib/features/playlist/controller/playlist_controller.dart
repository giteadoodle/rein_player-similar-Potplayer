import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/core/remote_backend.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/playlist/controller/album_controller.dart';
import 'package:rein_player/features/playlist/models/album.dart';
import 'package:rein_player/utils/constants/rp_sizes.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';
import 'package:window_manager/window_manager.dart';

import '../views/add_playlist_modal.dart';

class PlaylistController extends GetxController {
  static PlaylistController get to => Get.find();

  final storage = RpLocalStorage();

  final isPlaylistWindowOpened = false.obs;
  Rx<double> playlistWindowWidth = RpSizes.minPlaylistWindowSize.obs;

  /// add playlist
  final playlistNameController = TextEditingController();
  final RxString selectedFolderPath = "".obs;
  final RxString selectedAlbumName = "".obs;
  final Rx<AlbumType> selectedAlbumType = AlbumType.internalPlaylist.obs;
  final RxString remoteProtocol = 'ftp'.obs;
  final RxString remoteHost = ''.obs;
  final RxInt remotePort = 21.obs;
  final RxString remoteUsername = ''.obs;
  final RxString remotePassword = ''.obs;
  final RxBool remoteUseSsl = false.obs;
  final RxBool remotePassive = true.obs;
  final Rx<ExternalSourceMode> externalSourceMode =
      ExternalSourceMode.fileSelection.obs;
  final RxString externalSource = ''.obs;
  final remoteHostController = TextEditingController();
  final remotePortController = TextEditingController(text: '21');
  final remoteUsernameController = TextEditingController();
  final remotePasswordController = TextEditingController();
  final externalSourceController = TextEditingController();
  final RxBool rememberPlaybackPositions = false.obs;
  final FocusNode playlistNameFocusNode = FocusNode();

  void togglePlaylistWindow() {
    // Toggle immediately for instant UI feedback
    final wasOpened = isPlaylistWindowOpened.value;
    isPlaylistWindowOpened.value = !wasOpened;

    // Resize window in background without blocking UI
    _resizeWindowForPlaylist(wasOpened);
  }

  Future<void> pickExternalPlaylist() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['m3u', 'm3u8', 'pls'],
      allowMultiple: false,
    );
    if (result == null || result.files.single.path == null) return;
    externalSource.value = result.files.single.path!;
    externalSourceController.text = externalSource.value;
  }

  Future<void> _resizeWindowForPlaylist(bool wasOpened) async {
    final isMaximized = await windowManager.isMaximized();

    // If maximized, don't resize - let the layout handle it
    if (isMaximized) {
      return;
    }

    // If not maximized, resize the window
    final currentSize = await windowManager.getSize();

    if (wasOpened) {
      // Closing playlist - subtract playlist width
      await windowManager.setSize(Size(
          currentSize.width - playlistWindowWidth.value, currentSize.height));
    } else {
      // Opening playlist - add playlist width
      final newWidth = currentSize.width + playlistWindowWidth.value;
      await windowManager.setSize(Size(newWidth, currentSize.height));
    }
  }

  void updatePlaylistWindowSizeOnDrag(DragUpdateDetails details) {
    final dx = details.delta.dx;
    final videoAndControlScreenSize =
        VideoAndControlController.to.videoAndControlScreenSize.value;

    if (dx > 0 && playlistWindowWidth.value > RpSizes.minPlaylistWindowSize) {
      playlistWindowWidth.value -= dx;
    } else if (dx < 0 &&
        videoAndControlScreenSize > RpSizes.minWindowAndControlScreenSize) {
      playlistWindowWidth.value -= dx;
    }
  }

  Future<void> showAddPlaylistModal() {
    return Get.dialog(const RpAddPlaylistModal(), barrierDismissible: false);
  }

  Future<void> pickFolder() async {
    String? folderPath = await FilePicker.platform.getDirectoryPath();
    selectedFolderPath.value = folderPath ?? "";
  }

  void setRemoteProtocol(String protocol) {
    remoteProtocol.value = protocol;
    remotePort.value = protocol == 'ftp'
        ? (remoteUseSsl.value ? 990 : 21)
        : (remoteUseSsl.value ? 443 : 80);
    remotePortController.text = remotePort.value.toString();
  }

  void setRemoteSsl(bool enabled) {
    remoteUseSsl.value = enabled;
    remotePort.value = remoteProtocol.value == 'ftp'
        ? (enabled ? 990 : 21)
        : (enabled ? 443 : 80);
    remotePortController.text = remotePort.value.toString();
  }

  Future<void> createAlbum({
    required String name,
    required AlbumType type,
    String folderPath = '',
  }) async {
    remoteHost.value = remoteHostController.text.trim();
    remoteUsername.value = remoteUsernameController.text;
    remotePassword.value = remotePasswordController.text;
    externalSource.value = externalSourceController.text.trim();
    if (name.trim().isEmpty) {
      RpSnackbar.error(message: LocaleKeys.snackFillAllFields.tr);
      return;
    }

    if ((type == AlbumType.internalPlaylist ||
            type == AlbumType.localFileNavigator) &&
        (folderPath.isEmpty ||
            AlbumController.to.albums
                .any((album) => album.location == folderPath))) {
      RpSnackbar.error(message: LocaleKeys.snackFillAllFields.tr);
      return;
    }

    if (type == AlbumType.remoteFileNavigator && remoteHost.value.isEmpty) {
      RpSnackbar.error(message: LocaleKeys.snackFillAllFields.tr);
      return;
    }

    if (type == AlbumType.remoteFileNavigator) {
      remotePort.value = int.tryParse(remotePortController.text.trim()) ?? 0;
      if (remotePassword.value.isNotEmpty && remoteUsername.value.isEmpty) {
        RpSnackbar.error(
          message: 'A username is required when a remote password is set.',
        );
        return;
      }
      try {
        RemoteBackend.buildRootUri(Album(
          name: name.trim(),
          location: '',
          remoteProtocol: remoteProtocol.value,
          remoteHost: remoteHost.value,
          remotePort: remotePort.value,
          remoteUseSsl: remoteUseSsl.value,
        ));
      } on FormatException catch (error) {
        RpSnackbar.error(message: error.message);
        return;
      }
    }

    if (type == AlbumType.externalPlaylist &&
        externalSourceMode.value != ExternalSourceMode.playedItems &&
        externalSourceMode.value != ExternalSourceMode.bookmarkedItems &&
        externalSource.value.isEmpty) {
      RpSnackbar.error(message: LocaleKeys.snackFillAllFields.tr);
      return;
    }

    if (type == AlbumType.externalPlaylist &&
        externalSourceMode.value == ExternalSourceMode.addressInput) {
      final uri = Uri.tryParse(externalSource.value);
      if (uri == null ||
          !{'http', 'https'}.contains(uri.scheme) ||
          uri.host.isEmpty) {
        RpSnackbar.error(
            message: 'Playlist address must use HTTP or HTTPS.');
        return;
      }
    }

    final albumId = type == AlbumType.remoteFileNavigator
        ? 'remote-${DateTime.now().microsecondsSinceEpoch}'
        : '';
    if (type == AlbumType.remoteFileNavigator &&
        remotePassword.value.isNotEmpty) {
      try {
        await RemoteBackend().storePassword(albumId, remotePassword.value);
      } catch (error) {
        RpSnackbar.error(message: error.toString());
        return;
      }
    }

    final album = Album(
      id: albumId.isEmpty ? null : albumId,
      name: name.trim(),
      location: (type == AlbumType.internalPlaylist ||
              type == AlbumType.localFileNavigator)
          ? folderPath
          : '',
      type: type,
      remoteProtocol: remoteProtocol.value,
      remoteHost: remoteHost.value,
      remotePort: remotePort.value,
      remoteUsername: remoteUsername.value,
      remoteKeyringAccount: remotePassword.value.isEmpty ? '' : albumId,
      remoteUseSsl: remoteUseSsl.value,
      remotePassive: remotePassive.value,
      externalSource: externalSource.value,
      externalSourceMode: externalSourceMode.value,
      rememberPlaybackPositions: rememberPlaybackPositions.value,
    );
    AlbumController.to.albums.add(album);
    await AlbumController.to.dumpAllAlbumsToStorage();
    await AlbumController.to
        .updateSelectedAlbumIndex(AlbumController.to.albums.length - 1);
    clearForm();
    Get.back();
  }

  void createNewPlaylist() async {
    if (playlistNameController.text.trim().isEmpty ||
        selectedFolderPath.isEmpty) {
      RpSnackbar.error(message: LocaleKeys.snackFillAllFields.tr);
      return;
    }

    if (AlbumController.to.albums
        .any((album) => album.location == selectedFolderPath.value)) {
      RpSnackbar.warning(
        title: LocaleKeys.snackAlreadyAdded.tr,
        message: LocaleKeys.snackAlreadyAddedMsg.tr,
      );
      return;
    }

    AlbumController.to.albums.add(
      Album(
        name: playlistNameController.value.text.trim(),
        location: selectedFolderPath.value,
      ),
    );

    /// dump list to local storage
    AlbumController.to.dumpAllAlbumsToStorage();
    await AlbumController.to
        .updateSelectedAlbumIndex(AlbumController.to.albums.length - 1);
    clearForm();
    Get.back();

    RpSnackbar.success(
      title: LocaleKeys.snackPlaylistCreated.tr,
      message: LocaleKeys.snackPlaylistCreatedMsg.tr,
    );
  }

  void clearForm() {
    playlistNameController.clear();
    selectedFolderPath.value = '';
    selectedAlbumName.value = '';
    selectedAlbumType.value = AlbumType.internalPlaylist;
    remoteProtocol.value = 'ftp';
    remoteHost.value = '';
    remotePort.value = 21;
    remotePortController.text = '21';
    remoteUsername.value = '';
    remotePassword.value = '';
    remoteUseSsl.value = false;
    remotePassive.value = true;
    externalSourceMode.value = ExternalSourceMode.fileSelection;
    externalSource.value = '';
    remoteHostController.clear();
    remoteUsernameController.clear();
    remotePasswordController.clear();
    externalSourceController.clear();
    rememberPlaybackPositions.value = false;
  }

  @override
  void onClose() {
    playlistNameController.dispose();
    playlistNameFocusNode.dispose();
    remoteHostController.dispose();
    remoteUsernameController.dispose();
    remotePasswordController.dispose();
    externalSourceController.dispose();
    remotePortController.dispose();
    super.onClose();
  }
}
