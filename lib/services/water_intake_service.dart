import 'package:shared_preferences/shared_preferences.dart';

class WaterIntakeService {
  static const String _waterIntakeKey = 'water_intake';
  static const String _lastResetDateKey = 'last_reset_date';
  static const String _historyKey = 'water_history';
  static const String _dailyDataKey = 'daily_data';
  
  // Singleton pattern
  static final WaterIntakeService _instance = WaterIntakeService._internal();
  factory WaterIntakeService() => _instance;
  WaterIntakeService._internal();

  // Current session data
  int _currentWaterIntake = 0;
  List<Map<String, Object>> _historyData = [];
  Map<String, int> _dailyData = {}; // Key: YYYY-MM-DD, Value: total water intake
  
  // Getters
  int get currentWaterIntake => _currentWaterIntake;
  List<Map<String, Object>> get historyData => List.unmodifiable(_historyData);
  Map<String, int> get dailyData => Map.unmodifiable(_dailyData);

  // Initialize service
  Future<void> initialize() async {
    await _loadData();
    await _checkAndResetDaily();
  }

  // Load data from SharedPreferences
  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Load current water intake
    _currentWaterIntake = prefs.getInt(_waterIntakeKey) ?? 0;
    
    // Load history data
    final historyJson = prefs.getStringList(_historyKey) ?? [];
    _historyData = historyJson.map((json) {
      // Simple JSON parsing for history data
      final parts = json.split('|');
      if (parts.length >= 2) {
        return <String, Object>{
          'time': parts[0],
          'amount': int.tryParse(parts[1]) ?? 0,
        };
      }
      return <String, Object>{'time': '', 'amount': 0};
    }).toList();
    
    // Load daily data
    final dailyDataJson = prefs.getStringList(_dailyDataKey) ?? [];
    _dailyData = {};
    for (final entry in dailyDataJson) {
      final parts = entry.split('|');
      if (parts.length >= 2) {
        _dailyData[parts[0]] = int.tryParse(parts[1]) ?? 0;
      }
    }
  }

  // Save data to SharedPreferences
  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Save current water intake
    await prefs.setInt(_waterIntakeKey, _currentWaterIntake);
    
    // Save history data
    final historyJson = _historyData.map((item) {
      return '${item['time']}|${item['amount']}';
    }).toList();
    await prefs.setStringList(_historyKey, historyJson);
    
    // Save daily data
    final dailyDataJson = _dailyData.entries.map((entry) {
      return '${entry.key}|${entry.value}';
    }).toList();
    await prefs.setStringList(_dailyDataKey, dailyDataJson);
  }

  // Check if daily reset is needed
  Future<void> _checkAndResetDaily() async {
    final prefs = await SharedPreferences.getInstance();
    final lastResetDate = prefs.getString(_lastResetDateKey);
    final today = DateTime.now().toIso8601String().split('T')[0]; // YYYY-MM-DD format
    
    if (lastResetDate != today) {
      // Save yesterday's data to daily data
      if (lastResetDate != null && _currentWaterIntake > 0) {
        _dailyData[lastResetDate] = _currentWaterIntake;
      }
      
      // Reset daily data
      _currentWaterIntake = 0;
      _historyData = <Map<String, Object>>[];
      
      // Save reset date
      await prefs.setString(_lastResetDateKey, today);
      await _saveData();
    }
  }

  // Add water intake
  Future<void> addWater(int amount, {int? dailyGoal}) async {
    _currentWaterIntake += amount;
    
    // Cap at daily goal if provided
    if (dailyGoal != null && _currentWaterIntake > dailyGoal) {
      _currentWaterIntake = dailyGoal;
    }
    
    // Add to history
    final now = DateTime.now();
    final timeString = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    
    _historyData.add(<String, Object>{
      'time': timeString,
      'amount': amount,
    });
    
    // Keep only last 10 entries
    if (_historyData.length > 10) {
      _historyData = _historyData.sublist(_historyData.length - 10);
    }
    
    await _saveData();
  }

  // Reset water intake (manual reset)
  Future<void> resetWaterIntake() async {
    _currentWaterIntake = 0;
    _historyData = <Map<String, Object>>[];
    await _saveData();
  }

  // Get today's date for reset checking
  String get todayDate {
    return DateTime.now().toIso8601String().split('T')[0];
  }

  // Force daily reset (for testing or manual reset)
  Future<void> forceDailyReset() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastResetDateKey, todayDate);
    await _checkAndResetDaily();
  }
  
  // Get weekly data for report
  List<Map<String, dynamic>> getWeeklyData(int dailyGoal) {
    final List<Map<String, dynamic>> weekData = [];
    final now = DateTime.now();
    
    // Get the start of the current week (Monday)
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    
    for (int i = 0; i < 7; i++) {
      final date = startOfWeek.add(Duration(days: i));
      final dateString = date.toIso8601String().split('T')[0];
      final dayName = _getDayName(date.weekday);
      
      // Get water intake for this day
      int waterIntake = 0;
      if (dateString == todayDate) {
        // Today's data
        waterIntake = _currentWaterIntake;
      } else {
        // Historical data
        waterIntake = _dailyData[dateString] ?? 0;
      }
      
      // Calculate percentage
      final percentage = dailyGoal > 0 ? (waterIntake / dailyGoal * 100).clamp(0.0, 100.0) : 0.0;
      
      weekData.add({
        'day': dayName,
        'amount': waterIntake / 1000.0, // Convert to L
        'percentage': percentage,
        'date': dateString,
      });
    }
    
    return weekData;
  }
  
  // Get monthly data for report
  List<Map<String, dynamic>> getMonthlyData(int dailyGoal) {
    final List<Map<String, dynamic>> monthData = [];
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    
    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(now.year, now.month, day);
      final dateString = date.toIso8601String().split('T')[0];
      
      // Get water intake for this day
      int waterIntake = 0;
      if (dateString == todayDate) {
        waterIntake = _currentWaterIntake;
      } else {
        waterIntake = _dailyData[dateString] ?? 0;
      }
      
      final percentage = dailyGoal > 0 ? (waterIntake / dailyGoal * 100).clamp(0.0, 100.0) : 0.0;
      
      monthData.add({
        'day': day.toString(),
        'amount': waterIntake / 1000.0,
        'percentage': percentage,
        'date': dateString,
      });
    }
    
    return monthData;
  }
  
  // Helper method to get day name
  String _getDayName(int weekday) {
    switch (weekday) {
      case 1: return 'Mon';
      case 2: return 'Tue';
      case 3: return 'Wed';
      case 4: return 'Thu';
      case 5: return 'Fri';
      case 6: return 'Sat';
      case 7: return 'Sun';
      default: return '';
    }
  }
  
  // Get total water intake for a specific period
  int getTotalWaterIntakeForPeriod(DateTime startDate, DateTime endDate) {
    int total = 0;
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    
    for (DateTime date = start; date.isBefore(end.add(const Duration(days: 1))); date = date.add(const Duration(days: 1))) {
      final dateString = date.toIso8601String().split('T')[0];
      
      if (dateString == todayDate) {
        total += _currentWaterIntake;
      } else {
        total += _dailyData[dateString] ?? 0;
      }
    }
    
    return total;
  }
  
  // Get average daily water intake for a period
  double getAverageDailyWaterIntake(DateTime startDate, DateTime endDate) {
    final total = getTotalWaterIntakeForPeriod(startDate, endDate);
    final days = endDate.difference(startDate).inDays + 1;
    return days > 0 ? total / days : 0.0;
  }
}
