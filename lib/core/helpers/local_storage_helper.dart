import 'local_storage.dart';


class LocalStorageHelper {
  LocalStorageHelper._();


  static Future<void> clearAll() => LocalStorage.clear();
}
