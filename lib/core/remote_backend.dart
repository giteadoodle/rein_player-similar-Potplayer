class RemoteBackend {
  Future<void> storePassword(String albumId, String password) async {}

  Future<String?> readPassword(String albumId) async => null;

  Future<void> deletePassword(String albumId) async {}
}
