import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../settings/setting_state.dart';
import '../settings/settings_cubit.dart';
import '../settings/settings_screen.dart';
import '../screens/cup_size_screen.dart';
import '../services/water_intake_service.dart';
import '../screens/daily_goal_achieved_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WaterIntakeService _waterService = WaterIntakeService();
  int cupSize = 200;
  bool _isDrinking = false; // Thêm state để quản lý hiệu ứng drinking
  Timer? _reminderTimer; // Timer để cập nhật next reminder
  
  @override
  void initState() {
    super.initState();
    _initializeWaterService();
    
    // Start timer to update next reminder every minute
    _startReminderTimer();
    
    // Listen to app lifecycle changes
    SystemChannels.lifecycle.setMessageHandler((msg) async {
      if (msg == AppLifecycleState.resumed.toString()) {
        // Refresh data when app comes back to foreground
        await _refreshData();
        context.read<SettingCubit>().refreshSettings();
      }
      return null;
    });
  }
  
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refresh settings when dependencies change (like when returning from settings)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SettingCubit>().refreshSettings();
    });
  }
  
  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Refresh when widget is updated
    context.read<SettingCubit>().refreshSettings();
  }
  
  @override
  void dispose() {
    _reminderTimer?.cancel();
    super.dispose();
  }
  
  void _startReminderTimer() {
    _reminderTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      if (mounted) {
        setState(() {
          // Force rebuild to update next reminder time
        });
      }
    });
  }
  
  // Method để refresh data khi cần thiết
  Future<void> _refreshData() async {
    await _waterService.initialize();
    if (mounted) {
      setState(() {});
    }
  }
  
  // Method để force refresh settings
  void _forceRefreshSettings() {
    context.read<SettingCubit>().refreshSettings();
    setState(() {});
  }
  
  Future<void> _initializeWaterService() async {
    await _waterService.initialize();
    setState(() {
      // Trigger rebuild after loading data
    });
  }

  String getNextReminderTime(SettingState settingsState) {
    try {
      // Nếu reminder không được bật, trả về thời gian mặc định
      if (!settingsState.drinkReminderEnabled) {
        return '10:00';
      }
      
      // Sử dụng cùng logic với Drink Reminder Screen
      final timeStart = settingsState.reminderTimeStart;
      final timeEnd = settingsState.reminderTimeEnd;
      final interval = settingsState.reminderInterval;
      
      // Parse thời gian hiện tại
      final now = DateTime.now();
      
      // Parse interval để lấy phút
      int intervalMinutes = 0;
      if (interval.toLowerCase().contains('hour')) {
        final hours = int.tryParse(interval.toLowerCase().replaceAll('hour', '').replaceAll('s', '').trim()) ?? 0;
        intervalMinutes = hours * 60;
      }
      if (interval.toLowerCase().contains('min')) {
        final minutes = int.tryParse(interval.toLowerCase().replaceAll('min', '').trim()) ?? 0;
        intervalMinutes += minutes;
      }
      
      // Đảm bảo interval tối thiểu là 10 phút
      if (intervalMinutes < 10) {
        intervalMinutes = 10;
      }
      
      // Parse time start và end
      final startParts = timeStart.split(':');
      final endParts = timeEnd.split(':');
      final startHour = int.parse(startParts[0]);
      final startMinute = int.parse(startParts[1]);
      final endHour = int.parse(endParts[0]);
      final endMinute = int.parse(endParts[1]);
      
      // Tính thời gian bắt đầu và kết thúc trong ngày
      final startTime = DateTime(now.year, now.month, now.day, startHour, startMinute);
      final endTime = DateTime(now.year, now.month, now.day, endHour, endMinute);
      
      // Nếu thời gian hiện tại < start time, next reminder là start time
      if (now.isBefore(startTime)) {
        return '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}';
      }
      
      // Nếu thời gian hiện tại > end time, next reminder là ngày mai
      if (now.isAfter(endTime)) {
        final tomorrowStart = startTime.add(const Duration(days: 1));
        return '${tomorrowStart.hour.toString().padLeft(2, '0')}:${tomorrowStart.minute.toString().padLeft(2, '0')}';
      }
      
      // Tính next reminder trong khoảng thời gian hiện tại
      DateTime nextReminder = startTime;
      
      // Nếu thời gian hiện tại đã vượt quá start time, tính từ start time + interval
      if (now.isAfter(startTime)) {
        // Tính số lần interval đã trôi qua từ start time
        final minutesSinceStart = now.difference(startTime).inMinutes;
        final intervalsPassed = (minutesSinceStart / intervalMinutes).floor();
        
        // Tính thời điểm reminder tiếp theo
        nextReminder = startTime.add(Duration(minutes: (intervalsPassed + 1) * intervalMinutes));
      }
      
      // Nếu next reminder vượt quá end time, chuyển sang ngày mai
      if (nextReminder.isAfter(endTime)) {
        final tomorrowStart = startTime.add(const Duration(days: 1));
        return '${tomorrowStart.hour.toString().padLeft(2, '0')}:${tomorrowStart.minute.toString().padLeft(2, '0')}';
      }
      
      return '${nextReminder.hour.toString().padLeft(2, '0')}:${nextReminder.minute.toString().padLeft(2, '0')}';
      
    } catch (e) {
      return '10:00'; // Fallback
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingCubit, SettingState>(
      builder: (context, settingsState) {
        final dailyGoal = settingsState.dailyGoal;
        final progress = dailyGoal > 0 ? (_waterService.currentWaterIntake / dailyGoal).clamp(0.0, 1.0) : 0.0;
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: Column(
          children: [
            // Header with app title
            _buildHeader(),
            
            // Main Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    
                    // Next Reminder Card
                    _buildNextReminderCard(),
                    
                    const SizedBox(height: 20),
                    
                    // Main Water Card
                    _buildMainWaterCard(progress, dailyGoal),
                    
                    const SizedBox(height: 20),
                    

                    
                    // History Section
                    _buildHistorySection(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
      },
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          // App Title - left aligned
          Text(
            'Water Genie',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF3B9CF7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNextReminderCard() {
    // Lấy settings state để đảm bảo rebuild khi settings thay đổi
    final settingsState = context.watch<SettingCubit>().state;
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey[300]!,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Clock icon
          Image.asset(
            'assets/home/alarm-clock.png',
            width: 16,
            height: 16,
          ),
          const SizedBox(width: 8),
          // Text
          const Text(
            'Next Reminder: ',
            style: TextStyle(
              fontSize: 14,
              color: Colors.black,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            getNextReminderTime(settingsState),
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          // Edit button
          GestureDetector(
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SettingsScreen(),
                ),
              );
              // Refresh settings when returning from settings screen
              context.read<SettingCubit>().refreshSettings();
            },
            child: Container(
              padding: const EdgeInsets.all(4),
              child: Image.asset(
                'assets/home/edit.png',
                width: 14,
                height: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainWaterCard(double progress, int dailyGoal) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Progress Ring
          Stack(
            alignment: Alignment.center,
            children: [
              // Background Ring
              Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey[200],
                ),
              ),
              
              // Progress Fill
              SizedBox(
                width: 200,
                height: 200,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 15,
                  backgroundColor: Colors.grey[300],
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF3B9CF7)),
                ),
              ),
              
              // Center Content
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Emoji based on progress
                  if (progress == 0.0)
                    Image.asset(
                      'assets/home/zzz.png',
                      width: 24,
                      height: 24,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.nightlight_round,
                          size: 24,
                          color: Colors.orange,
                        );
                      },
                    )
                  else if (progress >= 1.0)
                    Image.asset(
                      'assets/home/🥳.png',
                      width: 24,
                      height: 24,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.celebration,
                          size: 24,
                          color: Colors.yellow,
                        );
                      },
                    )
                  else if (progress >= 0.25)
                    Image.asset(
                      'assets/home/😁.png',
                      width: 24,
                      height: 24,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.sentiment_satisfied,
                          size: 24,
                          color: Colors.green,
                        );
                      },
                    )
                  else
                    Image.asset(
                      'assets/home/😃.png',
                      width: 24,
                      height: 24,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.sentiment_neutral,
                          size: 24,
                          color: Colors.blue,
                        );
                      },
                    ),
                  const SizedBox(height: 8),
                  Text(
                    '${(progress * 100).toInt()}%',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_waterService.currentWaterIntake} / $dailyGoal mL',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          
          const SizedBox(height: 40),
          
          // Action Buttons
          Row(
            children: [
              // Main Drink Button
              Expanded(
                child: GestureDetector(
                  onTap: _isDrinking ? null : _drinkWater,
                  child: Container(
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: _isDrinking 
                          ? [Colors.grey[400]!, Colors.grey[500]!]
                          : [const Color(0xFF64B5F6), const Color(0xFF3B9CF7)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: (_isDrinking ? Colors.grey[400]! : const Color(0xFF3B9CF7)).withOpacity(0.3),
                          spreadRadius: 1,
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Water glass icon with dot inside
                        Container(
                          width: 24,
                          height: 24,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              const Icon(
                                Icons.local_drink,
                                color: Colors.white,
                                size: 22,
                              ),
                              Positioned(
                                bottom: 4,
                                child: Container(
                                  width: 4,
                                  height: 4,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _isDrinking ? 'Drinking...' : 'Drink ($cupSize mL)',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        // Loading spinner khi đang drinking
                        if (_isDrinking) ...[
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              
              const SizedBox(width: 12),
              
              // Cup Size Button
              GestureDetector(
                onTap: _showCupSizeDialog,
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.grey[300]!,
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        spreadRadius: 1,
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Water glass icon with blue dot inside
                      Container(
                        width: 24,
                        height: 24,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            const Icon(
                              Icons.local_drink,
                              color: Color(0xFF3B9CF7),
                              size: 22,
                            ),
                            Positioned(
                              bottom: 4,
                              child: Container(
                                width: 4,
                                height: 4,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF3B9CF7),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Refresh icon at bottom right
                      Positioned(
                        bottom: 4,
                        right: 4,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.refresh,
                            size: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHistorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'History',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            GestureDetector(
              onTap: () {
                _showFullHistory();
              },
              child: Row(
                children: [
                  const Text(
                    'View all',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF3B9CF7),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Image.asset(
                    'assets/home/arrow-right-01-sharp.png',
                    width: 16,
                    height: 16,
                  ),
                ],
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 16),
        
        // History Content
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 1,
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: _waterService.historyData.isEmpty 
            ? _buildEmptyState()
            : _buildHistoryList(),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Column(
      children: [
        // Use existing image asset
        Image.asset(
          'assets/home/Frame.png',
          width: 120,
          height: 120,
        ),
        const SizedBox(height: 16),
        const Text(
          'You have no history of water intake today',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildHistoryList() {
    // Chỉ hiển thị 3 lần uống nước gần nhất
    final recentHistory = _waterService.historyData.take(3).toList();
    
    return Column(
      children: [
        // History Entries (tối đa 3)
        ...recentHistory.map((entry) => _buildHistoryEntry(entry)).toList(),
        
        // Hiển thị thông báo nếu có nhiều hơn 3 entries
        if (_waterService.historyData.length > 3)
          Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${_waterService.historyData.length - 3} more entries',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 12,
                  color: Colors.grey,
                ),
              ],
            ),
          ),
      ],
    );
  }

  void _showFullHistory() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.grey, width: 0.5),
                ),
              ),
              child: Row(
                children: [
                  const Text(
                    'Full History',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.close,
                      color: Colors.grey,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),
            
            // History List
            Expanded(
              child: _waterService.historyData.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: _waterService.historyData.length,
                    itemBuilder: (context, index) {
                      return _buildHistoryEntry(_waterService.historyData[index]);
                    },
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryEntry(Map<String, dynamic> entry) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          // Water icon
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF3B9CF7).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.local_drink,
              color: Color(0xFF3B9CF7),
              size: 20,
            ),
          ),
          
          const SizedBox(width: 12),
          
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Water text
                const Text(
                  'Water',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                Text(
                  entry['time'],
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          
          // Amount
          Text(
            '${entry['amount']}mL',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          
          const SizedBox(width: 8),
          
          // More options
          Icon(
            Icons.more_vert,
            color: Colors.grey[400],
            size: 20,
          ),
        ],
      ),
    );
  }

  void _drinkWater() async {
    // Bắt đầu hiệu ứng drinking
    setState(() {
      _isDrinking = true;
    });
    
    // Đợi 1.5 giây để hiển thị hiệu ứng
    await Future.delayed(const Duration(milliseconds: 1500));
    
    final settingsState = context.read<SettingCubit>().state;
    final dailyGoal = settingsState.dailyGoal;
    final previousIntake = _waterService.currentWaterIntake;
    await _waterService.addWater(cupSize, dailyGoal: dailyGoal);
    
    setState(() {
      // Trigger rebuild after adding water
    });
    
    // Kết thúc hiệu ứng drinking
    setState(() {
      _isDrinking = false;
    });
    
    // Check if goal was just achieved
    final currentIntake = _waterService.currentWaterIntake;
    final wasGoalAchieved = previousIntake < dailyGoal && currentIntake >= dailyGoal;
    
    if (wasGoalAchieved) {
      // Show Daily Goal Achieved screen
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const DailyGoalAchievedScreen(),
        ),
      );
    } else {
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Added $cupSize mL of water!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  void _showCupSizeDialog() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CupSizeScreen(
          currentCupSize: cupSize,
          onCupSizeChanged: (newCupSize) {
            setState(() {
              cupSize = newCupSize;
            });
          },
        ),
      ),
    );
  }
}


