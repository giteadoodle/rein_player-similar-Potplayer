import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_dialog.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/playlist/controller/album_controller.dart';
import 'package:rein_player/features/playlist/models/album.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class EditFavoritesModal extends StatelessWidget {
  const EditFavoritesModal({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AlbumController.to;
    return Dialog(
      backgroundColor: RpColors.gray_900,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 520),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Edit Favorites',
                      style: TextStyle(
                        color: RpColors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: Get.back,
                    icon: const Icon(Icons.close, color: RpColors.white),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Obx(() {
                  final favorites = controller.albums
                      .where((album) =>
                          album.type == AlbumType.favoriteItem ||
                          album.type == AlbumType.favoriteFolder)
                      .toList();
                  if (favorites.isEmpty) {
                    return const Center(
                      child: Text(
                        'No favorites have been saved.',
                        style: TextStyle(color: RpColors.white_300),
                      ),
                    );
                  }
                  return ListView.builder(
                    itemCount: favorites.length,
                    itemBuilder: (context, index) {
                      final favorite = favorites[index];
                      final isFolder =
                          favorite.type == AlbumType.favoriteFolder;
                      return ListTile(
                        leading: Icon(
                          isFolder ? Icons.folder : Icons.video_file,
                          color: RpColors.accent,
                        ),
                        title: Text(
                          favorite.name,
                          style: const TextStyle(color: RpColors.white),
                        ),
                        subtitle: Text(
                          favorite.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: RpColors.white_300),
                        ),
                        onTap: () async {
                          final albumIndex = controller.albums.indexWhere(
                            (album) => album.id == favorite.id,
                          );
                          await controller.updateSelectedAlbumIndex(albumIndex);
                          if (context.mounted) Navigator.pop(context);
                        },
                        trailing: Wrap(
                          spacing: 4,
                          children: [
                            IconButton(
                              tooltip: 'Rename',
                              icon: const Icon(Icons.edit,
                                  color: RpColors.white_300),
                              onPressed: () =>
                                  _renameFavorite(context, favorite),
                            ),
                            IconButton(
                              tooltip: LocaleKeys.delete.tr,
                              icon: const Icon(Icons.delete_outline,
                                  color: RpColors.red),
                              onPressed: () =>
                                  _removeFavorite(context, favorite),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                }),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: Get.back,
                  child: Text(
                    LocaleKeys.close.tr,
                    style: const TextStyle(color: RpColors.accent),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _renameFavorite(BuildContext context, Album favorite) async {
    final nameController = TextEditingController(text: favorite.name);
    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: RpColors.gray_900,
        title: const Text(
          'Rename Favorite',
          style: TextStyle(color: RpColors.white),
        ),
        content: TextField(
          controller: nameController,
          autofocus: true,
          style: const TextStyle(color: RpColors.white),
          decoration: const InputDecoration(labelText: 'Name'),
          onSubmitted: (value) => Navigator.pop(dialogContext, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(LocaleKeys.cancel.tr),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, nameController.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    nameController.dispose();
    if (newName == null) return;
    if (newName.trim().isEmpty) {
      RpSnackbar.error(message: 'Favorite name cannot be empty.');
      return;
    }
    await AlbumController.to.renameFavorite(favorite, newName);
  }

  Future<void> _removeFavorite(BuildContext context, Album favorite) async {
    final confirmed = await RpDialog.showConfirmation(
      context: context,
      title: 'Remove Favorite',
      message: 'Remove "${favorite.name}" from favorites?',
      confirmText: LocaleKeys.delete.tr,
    );
    if (confirmed != true) return;
    await AlbumController.to.removeAlbumFromList(favorite);
  }
}
