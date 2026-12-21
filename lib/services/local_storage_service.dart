import 'package:hive/hive.dart';

class LocalStorageService {
  Future<void> saveData(String key, dynamic value) async {
    final box = await Hive.openBox('app_data');
    await box.put(key, value);
  }

  Future<dynamic> getData(String key) async {
    final box = await Hive.openBox('app_data');
    return box.get(key);
  }
}
