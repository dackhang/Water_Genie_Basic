import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:water_genie/settings/setting_state.dart';
import '../services/notification_service.dart';

// You need to add 'flutter_bloc' and 'shared_preferences' to pubspec.yaml
// dependencies:
//   flutter_bloc: ^8.1.3
//   shared_preferences: ^2.0.15

class SettingCubit extends Cubit<SettingState> {
  SettingCubit()
      : super(const SettingState(
          gender: 'Male',
          weight: 60,
          wakeUpTime: '07:00',
          bedTime: '23:00',
          dailyGoal: 2500,
          cupUnits: 'ml',
          drinkReminderEnabled: true,
          reminderTimeStart: '07:00',
          reminderTimeEnd: '22:00',
          reminderInterval: '1 Hour',
        )) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Load dữ liệu từ setup service trước, nếu không có thì dùng default
    final setupData = await _loadSetupData();
    
    final newGender = setupData['gender'] ?? prefs.getString('gender') ?? 'Male';
    final newWeight = setupData['weight'] ?? prefs.getInt('weight') ?? 60;
    final newWakeUpTime = setupData['wakeUpTime'] ?? prefs.getString('wakeUpTime') ?? '07:00';
    final newBedTime = setupData['bedTime'] ?? prefs.getString('bedTime') ?? '23:00';
    final newDailyGoal = setupData['dailyGoal'] ?? prefs.getInt('dailyGoal') ?? 2500;
    final newCupUnits = prefs.getString('cupUnits') ?? 'ml';
    final newDrinkReminderEnabled = prefs.getBool('drinkReminderEnabled') ?? true;
    final newReminderTimeStart = prefs.getString('reminderTimeStart') ?? '07:00';
    final newReminderTimeEnd = prefs.getString('reminderTimeEnd') ?? '22:00';
    final newReminderInterval = prefs.getString('reminderInterval') ?? '1 Hour';

    emit(state.copyWith(
      gender: newGender,
      weight: newWeight,
      wakeUpTime: newWakeUpTime,
      bedTime: newBedTime,
      dailyGoal: newDailyGoal,
      cupUnits: newCupUnits,
      drinkReminderEnabled: newDrinkReminderEnabled,
      reminderTimeStart: newReminderTimeStart,
      reminderTimeEnd: newReminderTimeEnd,
      reminderInterval: newReminderInterval,
    ));
  }

  // Load dữ liệu từ setup service
  Future<Map<String, dynamic>> _loadSetupData() async {
    try {
      // Import SetupService nếu cần
      // import '../services/setup_service.dart';
      // return await SetupService.getSetupData();
      
      // Tạm thời load trực tiếp từ SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      return {
        'gender': prefs.getString('gender'),
        'weight': prefs.getInt('weight'),
        'wakeUpTime': prefs.getString('wakeUpTime'),
        'bedTime': prefs.getString('bedTime'),
        'dailyGoal': prefs.getInt('dailyGoal'),
      };
    } catch (e) {
      return {};
    }
  }

  Future<void> _saveSetting(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is String) {
      await prefs.setString(key, value);
    } else if (value is int) {
      await prefs.setInt(key, value);
    } else if (value is bool) {
      await prefs.setBool(key, value);
    }
  }

  // Methods to update the state
  void updatePersonalInfo({
    String? gender,
    int? weight,
    String? wakeUpTime,
    String? bedTime,
  }) {
    final newState = state.copyWith(
      gender: gender,
      weight: weight,
      wakeUpTime: wakeUpTime,
      bedTime: bedTime,
    );
    emit(newState);
    _saveSetting('gender', newState.gender);
    _saveSetting('weight', newState.weight);
    _saveSetting('wakeUpTime', newState.wakeUpTime);
    _saveSetting('bedTime', newState.bedTime);
  }

  void updateDrinkReminder({
    bool? isEnabled,
    String? timeStart,
    String? timeEnd,
    String? interval,
  }) async {
    print('Updating drink reminder settings...');
    print('Current: ${state.reminderTimeStart} - ${state.reminderTimeEnd}, ${state.reminderInterval}');
    print('New: $timeStart - $timeEnd, $interval');
    
    final newState = state.copyWith(
      drinkReminderEnabled: isEnabled,
      reminderTimeStart: timeStart,
      reminderTimeEnd: timeEnd,
      reminderInterval: interval,
    );
    emit(newState);
    _saveSetting('drinkReminderEnabled', newState.drinkReminderEnabled);
    _saveSetting('reminderTimeStart', newState.reminderTimeStart);
    _saveSetting('reminderTimeEnd', newState.reminderTimeEnd);
    _saveSetting('reminderInterval', newState.reminderInterval);

    // Handle notifications
    final notificationService = NotificationService();
    if (newState.drinkReminderEnabled == true) {
      print('Scheduling new notifications...');
      // Schedule notifications without test notification
      await notificationService.scheduleDrinkReminders(
        startTime: newState.reminderTimeStart,
        endTime: newState.reminderTimeEnd,
        interval: newState.reminderInterval,
      );
      print('Notifications scheduled successfully');
    } else {
      print('Cancelling all notifications...');
      // Cancel all notifications
      await notificationService.cancelAllNotifications();
      print('All notifications cancelled');
    }
  }



  void updateDailyGoal(int newGoal) {
    final newState = state.copyWith(dailyGoal: newGoal);
    emit(newState);
    _saveSetting('dailyGoal', newState.dailyGoal);
  }
  
  void updateCupUnits(String newUnit) {
    final newState = state.copyWith(cupUnits: newUnit);
    emit(newState);
    _saveSetting('cupUnits', newState.cupUnits);
  }

  // Method để chuyển đổi daily goal theo đơn vị hiện tại
  String getFormattedDailyGoal() {
    if (state.cupUnits == 'L') {
      // Chuyển từ ml sang L
      final liters = state.dailyGoal / 1000;
      return '${liters.toStringAsFixed(1)} L';
    } else {
      // Giữ nguyên ml
      return '${state.dailyGoal} ml';
    }
  }

  // Method để lấy giá trị daily goal theo đơn vị hiện tại
  double getDailyGoalValue() {
    if (state.cupUnits == 'L') {
      return state.dailyGoal / 1000;
    } else {
      return state.dailyGoal.toDouble();
    }
  }

  // Method để cập nhật daily goal từ giá trị người dùng nhập
  void updateDailyGoalFromInput(double inputValue) {
    int goalInMl;
    if (state.cupUnits == 'L') {
      // Chuyển từ L sang ml
      goalInMl = (inputValue * 1000).round();
    } else {
      // Giữ nguyên ml
      goalInMl = inputValue.round();
    }
    updateDailyGoal(goalInMl);
  }

  // Method debug để kiểm tra giá trị

  // Method để refresh settings từ SharedPreferences
  Future<void> refreshSettings() async {
    await _loadSettings();
  }
}
