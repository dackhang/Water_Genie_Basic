import 'package:shared_preferences/shared_preferences.dart';

class SetupService {
  static const String _setupCompletedKey = 'setup_completed';
  static const String _genderKey = 'gender';
  static const String _weightKey = 'weight';
  static const String _wakeUpTimeKey = 'wakeUpTime';
  static const String _bedTimeKey = 'bedTime';
  static const String _dailyGoalKey = 'dailyGoal';

  // Kiểm tra xem setup đã hoàn thành chưa
  static Future<bool> isSetupCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_setupCompletedKey) ?? false;
  }

  // Đánh dấu setup đã hoàn thành
  static Future<void> markSetupCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_setupCompletedKey, true);
  }

  // Lưu dữ liệu setup
  static Future<void> saveSetupData({
    required String gender,
    required int weight,
    required int wakeUpHour,
    required int wakeUpMinute,
    required int bedHour,
    required int bedMinute,
    required int dailyGoal,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Lưu dữ liệu setup
    await prefs.setString(_genderKey, gender);
    await prefs.setInt(_weightKey, weight);
    await prefs.setString(_wakeUpTimeKey, '${wakeUpHour.toString().padLeft(2, '0')}:${wakeUpMinute.toString().padLeft(2, '0')}');
    await prefs.setString(_bedTimeKey, '${bedHour.toString().padLeft(2, '0')}:${bedMinute.toString().padLeft(2, '0')}');
    await prefs.setInt(_dailyGoalKey, dailyGoal);
    
    // Đánh dấu setup hoàn thành
    await markSetupCompleted();
  }

  // Lấy dữ liệu setup đã lưu
  static Future<Map<String, dynamic>> getSetupData() async {
    final prefs = await SharedPreferences.getInstance();
    
    return {
      'gender': prefs.getString(_genderKey) ?? 'Male',
      'weight': prefs.getInt(_weightKey) ?? 60,
      'wakeUpTime': prefs.getString(_wakeUpTimeKey) ?? '07:00',
      'bedTime': prefs.getString(_bedTimeKey) ?? '23:00',
      'dailyGoal': prefs.getInt(_dailyGoalKey) ?? 2500,
    };
  }

  // Reset setup (để test hoặc cho phép setup lại)
  static Future<void> resetSetup() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_setupCompletedKey, false);
  }
}
