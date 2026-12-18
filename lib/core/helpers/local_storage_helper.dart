import 'package:halaqa/core/constants.dart';

import 'local_storage.dart';


class LocalStorageHelper {
  LocalStorageHelper._();

static Future<int?>getQuranLastPage()=>LocalStorage.getInt(kLastPageKey);
static Future<void>saveQuranLastPage(int page)=>LocalStorage.saveInt(kLastPageKey, page);
static Future<bool?>getIsTajweedMode()=>LocalStorage.getBool(kIsTajweedModeKey);
static Future<void>saveIsTajweedMode(bool isTajweedMode)=>LocalStorage.saveBool(kIsTajweedModeKey, isTajweedMode);

  static Future<void> clearAll() => LocalStorage.clear();
}
