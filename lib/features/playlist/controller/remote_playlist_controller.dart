import 'package:get/get.dart';
import 'package:rein_player/features/playlist/models/album.dart';
import 'package:rein_player/features/playlist/models/playlist_item.dart';

class RemotePlaylistController extends GetxController {
  static RemotePlaylistController get to => Get.find();

  Album? currentAlbum;

  Future<void> loadAlbum(Album album) async {
    currentAlbum = album;
  }

  Future<void> loadRemoteDirectory(String location) async {}

  Future<void> openRemoteItem(PlaylistItem item) async {}
}
