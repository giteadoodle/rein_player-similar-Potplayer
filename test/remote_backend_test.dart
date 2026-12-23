import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/core/remote_backend.dart';
import 'package:rein_player/features/playlist/models/album.dart';

void main() {
  group('RemoteBackend.buildRootUri', () {
    test('builds FTP and secure WebDAV roots with configured ports', () {
      final ftp = RemoteBackend.buildRootUri(Album(
        name: 'FTP',
        location: '',
        remoteProtocol: 'ftp',
        remoteHost: 'media.example/videos',
        remotePort: 2121,
      ));
      final webdav = RemoteBackend.buildRootUri(Album(
        name: 'WebDAV',
        location: '',
        remoteProtocol: 'webdav',
        remoteHost: 'dav.example/library',
        remotePort: 8443,
        remoteUseSsl: true,
      ));

      expect(ftp.toString(), 'ftp://media.example:2121/videos/');
      expect(webdav.toString(), 'https://dav.example:8443/library/');
    });

    test('rejects credentials embedded in the host and invalid ports', () {
      expect(
        () => RemoteBackend.buildRootUri(Album(
          name: 'Remote',
          location: '',
          remoteProtocol: 'http',
          remoteHost: 'https://user:secret@example.com/',
          remotePort: 443,
        )),
        throwsFormatException,
      );
      expect(
        () => RemoteBackend.buildRootUri(Album(
          name: 'Remote',
          location: '',
          remoteProtocol: 'http',
          remoteHost: 'example.com',
          remotePort: 70000,
        )),
        throwsFormatException,
      );
    });
  });
}
