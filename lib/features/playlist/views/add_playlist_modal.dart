import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/playlist/controller/playlist_controller.dart';
import 'package:rein_player/features/playlist/models/album.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

import 'package:rein_player/utils/constants/rp_sizes.dart';

class RpAddPlaylistModal extends StatelessWidget {
  const RpAddPlaylistModal({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.grey[900],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: Container(
        width: 400,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// title and close
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  LocaleKeys.playlistAddNewPlaylist.tr,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () {
                    PlaylistController.to.clearForm();
                    Get.back();
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),

            /// Album name
            GestureDetector(
              onTap: () {
                PlaylistController.to.playlistNameFocusNode.requestFocus();
              },
              child: SizedBox(
                height: RpSizes.textInputSize,
                child: TextField(
                  controller: PlaylistController.to.playlistNameController,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.normal),
                  focusNode: PlaylistController.to.playlistNameFocusNode,
                  decoration: InputDecoration(
                    labelText: LocaleKeys.playlistName.tr,
                    labelStyle:
                        TextStyle(color: RpColors.black_600, fontSize: 12),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: RpColors.black_500),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            /// Album type
            Obx(() => RadioGroup<AlbumType>(
                  groupValue: PlaylistController.to.selectedAlbumType.value,
                  onChanged: (value) {
                    if (value != null) {
                      PlaylistController.to.selectedAlbumType.value = value;
                    }
                  },
                  child: Column(
                    children: [
                      RadioListTile<AlbumType>(
                        value: AlbumType.internalPlaylist,
                        activeColor: RpColors.accent,
                        title: const Text(
                          'Internal Playlist',
                          style: TextStyle(color: RpColors.white),
                        ),
                      ),
                      RadioListTile<AlbumType>(
                        value: AlbumType.localFileNavigator,
                        activeColor: RpColors.accent,
                        title: const Text(
                          'Local File Navigator',
                          style: TextStyle(color: RpColors.white),
                        ),
                      ),
                      RadioListTile<AlbumType>(
                        value: AlbumType.remoteFileNavigator,
                        activeColor: RpColors.accent,
                        title: const Text(
                          'Remote File Navigator',
                          style: TextStyle(color: RpColors.white),
                        ),
                      ),
                      RadioListTile<AlbumType>(
                        value: AlbumType.externalPlaylist,
                        activeColor: RpColors.accent,
                        title: const Text(
                          'External Playlist (read-only)',
                          style: TextStyle(color: RpColors.white),
                        ),
                      ),
                    ],
                  ),
                )),
            const SizedBox(height: 12),

            /// Source settings
            Obx(() {
              final type = PlaylistController.to.selectedAlbumType.value;
              if (type == AlbumType.remoteFileNavigator) {
                return const _RemoteFields();
              }
              if (type == AlbumType.externalPlaylist) {
                return const _ExternalPlaylistFields();
              }
              return const _LocalFolderFields();
            }),
            const SizedBox(height: 24),

            /// Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    PlaylistController.to.clearForm();
                    Get.back();
                  },
                  child: Text(
                    LocaleKeys.cancel.tr,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    final controller = PlaylistController.to;
                    controller.createAlbum(
                      name: controller.playlistNameController.text,
                      type: controller.selectedAlbumType.value,
                      folderPath: controller.selectedFolderPath.value,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: RpColors.accent,
                  ),
                  child: Text(
                    LocaleKeys.playlistCreatePlaylist.tr,
                    style: Theme.of(context)
                        .textTheme
                        .labelLarge!
                        .copyWith(color: Colors.black),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LocalFolderFields extends StatelessWidget {
  const _LocalFolderFields();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Obx(() => Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      border: Border.all(color: RpColors.black_500),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      PlaylistController.to.selectedFolderPath.value.isEmpty
                          ? LocaleKeys.playlistNoFolderSelected.tr
                          : PlaylistController.to.selectedFolderPath.value,
                      style: Theme.of(context).textTheme.labelMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  )),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: PlaylistController.to.pickFolder,
              icon: const Icon(Icons.folder_open),
              label: Text(LocaleKeys.playlistBrowse.tr),
              style: ElevatedButton.styleFrom(
                backgroundColor: RpColors.black_600,
                textStyle: const TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
        Obx(
          () => SwitchListTile(
            value: PlaylistController.to.rememberPlaybackPositions.value,
            activeThumbColor: RpColors.accent,
            title: const Text(
              'Remember playback positions within playlist',
              style: TextStyle(color: RpColors.white),
            ),
            onChanged: (value) {
              PlaylistController.to.rememberPlaybackPositions.value = value;
            },
          ),
        ),
      ],
    );
  }
}

class _RemoteFields extends StatelessWidget {
  const _RemoteFields();

  @override
  Widget build(BuildContext context) {
    return Obx(() => Column(
          children: [
            DropdownButton<String>(
              value: PlaylistController.to.remoteProtocol.value,
              dropdownColor: RpColors.gray_800,
              items: const [
                DropdownMenuItem(value: 'ftp', child: Text('FTP')),
                DropdownMenuItem(value: 'webdav', child: Text('WebDAV')),
                DropdownMenuItem(value: 'http', child: Text('HTTP')),
              ],
              onChanged: (value) {
                if (value != null) {
                  PlaylistController.to.setRemoteProtocol(value);
                }
              },
            ),
            TextField(
              controller: PlaylistController.to.remoteHostController,
              style: const TextStyle(color: RpColors.white),
              decoration: const InputDecoration(
                labelText: 'Host / Root path',
              ),
            ),
            TextField(
              controller: PlaylistController.to.remotePortController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: RpColors.white),
              decoration: const InputDecoration(labelText: 'Port'),
            ),
            TextField(
              controller: PlaylistController.to.remoteUsernameController,
              style: const TextStyle(color: RpColors.white),
              decoration: const InputDecoration(labelText: 'Username'),
            ),
            TextField(
              controller: PlaylistController.to.remotePasswordController,
              obscureText: true,
              style: const TextStyle(color: RpColors.white),
              decoration: const InputDecoration(labelText: 'Password'),
            ),
            SwitchListTile(
              value: PlaylistController.to.remoteUseSsl.value,
              activeThumbColor: RpColors.accent,
              title: const Text(
                'SSL',
                style: TextStyle(color: RpColors.white),
              ),
              onChanged: (value) =>
                  PlaylistController.to.setRemoteSsl(value),
            ),
            if (PlaylistController.to.remoteProtocol.value == 'ftp')
              SwitchListTile(
                value: PlaylistController.to.remotePassive.value,
                activeThumbColor: RpColors.accent,
                title: const Text(
                  'Passive',
                  style: TextStyle(color: RpColors.white),
                ),
                onChanged: (value) =>
                    PlaylistController.to.remotePassive.value = value,
              ),
          ],
        ));
  }
}

class _ExternalPlaylistFields extends StatelessWidget {
  const _ExternalPlaylistFields();

  @override
  Widget build(BuildContext context) {
    return Obx(() => Column(
          children: [
            RadioGroup<ExternalSourceMode>(
              groupValue: PlaylistController.to.externalSourceMode.value,
              onChanged: (value) {
                if (value != null) {
                  PlaylistController.to.externalSourceMode.value = value;
                }
              },
              child: Column(
                children: [
                  for (final mode in ExternalSourceMode.values)
                    RadioListTile<ExternalSourceMode>(
                      value: mode,
                      activeColor: RpColors.accent,
                      title: Text(
                        _externalModeName(mode),
                        style: const TextStyle(color: RpColors.white),
                      ),
                    ),
                ],
              ),
            ),
            if (PlaylistController.to.externalSourceMode.value ==
                    ExternalSourceMode.fileSelection ||
                PlaylistController.to.externalSourceMode.value ==
                    ExternalSourceMode.addressInput)
              TextField(
                controller: PlaylistController.to.externalSourceController,
                style: const TextStyle(color: RpColors.white),
                decoration: InputDecoration(
                  labelText: PlaylistController.to.externalSourceMode.value ==
                          ExternalSourceMode.fileSelection
                      ? 'Playlist file'
                      : 'Playlist address',
                  suffixIcon: PlaylistController.to.externalSourceMode.value ==
                          ExternalSourceMode.fileSelection
                      ? IconButton(
                          onPressed: PlaylistController.to.pickExternalPlaylist,
                          icon: const Icon(Icons.folder_open),
                        )
                      : null,
                ),
              ),
          ],
        ));
  }

  String _externalModeName(ExternalSourceMode mode) {
    switch (mode) {
      case ExternalSourceMode.fileSelection:
        return 'File selection';
      case ExternalSourceMode.addressInput:
        return 'Address input';
      case ExternalSourceMode.playedItems:
        return 'Played items';
      case ExternalSourceMode.bookmarkedItems:
        return 'Bookmarked items';
    }
  }
}
