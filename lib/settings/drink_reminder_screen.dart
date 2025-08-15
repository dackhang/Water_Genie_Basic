import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:water_genie/settings/setting_state.dart';
import 'package:water_genie/settings/settings_cubit.dart';


class DrinkReminderScreen extends StatelessWidget {
  const DrinkReminderScreen({super.key});

  // Method để tính toán Next Reminder
  String _calculateNextReminder(String timeStart, String timeEnd, String interval) {
    try {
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
      
      // Helper function để format thời gian còn lại
      String formatTimeLeft(int totalMinutes) {
        if (totalMinutes < 60) {
          return '${totalMinutes} min left';
        } else {
          final hours = totalMinutes ~/ 60;
          final minutes = totalMinutes % 60;
          if (minutes == 0) {
            return '${hours} hour${hours > 1 ? 's' : ''} left';
          } else {
            return '${hours} hour${hours > 1 ? 's' : ''} ${minutes} min left';
          }
        }
      }
      
      // Nếu thời gian hiện tại < start time, next reminder là start time
      if (now.isBefore(startTime)) {
        final diff = startTime.difference(now).inMinutes;
        return '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')} (${formatTimeLeft(diff)})';
      }
      
      // Nếu thời gian hiện tại > end time, next reminder là ngày mai
      if (now.isAfter(endTime)) {
        final tomorrowStart = startTime.add(const Duration(days: 1));
        final diff = tomorrowStart.difference(now).inMinutes;
        return '${tomorrowStart.hour.toString().padLeft(2, '0')}:${tomorrowStart.minute.toString().padLeft(2, '0')} (${formatTimeLeft(diff)})';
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
        
        // Nếu next reminder vượt quá end time, chuyển sang ngày mai
        if (nextReminder.isAfter(endTime)) {
          final tomorrowStart = startTime.add(const Duration(days: 1));
          final diff = tomorrowStart.difference(now).inMinutes;
          return '${tomorrowStart.hour.toString().padLeft(2, '0')}:${tomorrowStart.minute.toString().padLeft(2, '0')} (${formatTimeLeft(diff)})';
        }
      }
      
      // Tính thời gian còn lại
      final diff = nextReminder.difference(now).inMinutes;
      return '${nextReminder.hour.toString().padLeft(2, '0')}:${nextReminder.minute.toString().padLeft(2, '0')} (${formatTimeLeft(diff)})';
      
    } catch (e) {
      return '11:00 (30 min left)'; // Fallback
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Drink Reminder',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: BlocBuilder<SettingCubit, SettingState>(
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                // Card 1: Reminder Toggle & Next Reminder
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        spreadRadius: 1,
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Reminder Toggle
                      ListTile(
                        title: const Text(
                          'Reminder',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        trailing: CupertinoSwitch(
                          value: state.drinkReminderEnabled,
                          onChanged: (value) {
                            context.read<SettingCubit>().updateDrinkReminder(isEnabled: value);
                          },
                          activeColor: Colors.blue,
                        ),
                      ),
                      
                      if (state.drinkReminderEnabled) ...[
                        const Divider(height: 1),
                        
                        // Next Reminder Info
                        ListTile(
                          title: const Text(
                            'Next Reminder',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          subtitle: Text(
                            _calculateNextReminder(state.reminderTimeStart, state.reminderTimeEnd, state.reminderInterval),
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ]
                    ],
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Card 2: Time & Interval Settings (chỉ hiển thị khi reminder enabled)
                if (state.drinkReminderEnabled)
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          spreadRadius: 1,
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Time Start
                        _buildTimeItem(
                          context: context,
                          title: 'Time Start',
                          time: state.reminderTimeStart,
                          onTimeChanged: (newTime) {
                            context.read<SettingCubit>().updateDrinkReminder(timeStart: newTime);
                          },
                        ),
                        
                        const Divider(height: 1),
                        
                        // Time End
                        _buildTimeItem(
                          context: context,
                          title: 'Time End',
                          time: state.reminderTimeEnd,
                          onTimeChanged: (newTime) {
                            context.read<SettingCubit>().updateDrinkReminder(timeEnd: newTime);
                          },
                        ),
                        
                        const Divider(height: 1),
                        
                        // Interval
                        _buildIntervalItem(
                          context: context,
                          title: 'Interval',
                          interval: state.reminderInterval,
                          onIntervalChanged: (newInterval) {
                            context.read<SettingCubit>().updateDrinkReminder(interval: newInterval);
                          },
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimeItem({
    required BuildContext context,
    required String title,
    required String time,
    required Function(String) onTimeChanged,
  }) {
    return ListTile(
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            time,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 16,
            ),
          ),
          const SizedBox(width: 8),
          const Icon(
            Icons.chevron_right,
            color: Colors.grey,
          ),
        ],
      ),
      onTap: () => _showTimePicker(context, time, onTimeChanged),
    );
  }

  Widget _buildIntervalItem({
    required BuildContext context,
    required String title,
    required String interval,
    required Function(String) onIntervalChanged,
  }) {
    return ListTile(
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            interval,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 16,
            ),
          ),
          const SizedBox(width: 8),
          const Icon(
            Icons.chevron_right,
            color: Colors.grey,
          ),
        ],
      ),
      onTap: () => _showIntervalPicker(context, interval, onIntervalChanged),
    );
  }

  void _showTimePicker(BuildContext context, String currentTime, Function(String) onTimeChanged) async {
    final initialHour = int.parse(currentTime.split(':')[0]);
    final initialMinute = int.parse(currentTime.split(':')[1]);
    int tempHour = initialHour;
    int tempMinute = initialMinute;

    await showCupertinoModalPopup(
      context: context,
      builder: (context) {
        return Container(
          height: 300,
          color: Colors.white,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  border: Border(
                    bottom: BorderSide(color: Colors.grey[300]!),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      child: const Text(
                        'Cancel',
                        style: TextStyle(color: Colors.grey),
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      child: const Text(
                        'OK',
                        style: TextStyle(color: Colors.blue),
                      ),
                      onPressed: () {
                        final newTime = '${tempHour.toString().padLeft(2, '0')}:${tempMinute.toString().padLeft(2, '0')}';
                        onTimeChanged(newTime);
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Row(
                  children: [
                    // Hours picker
                    Expanded(
                      child: CupertinoPicker(
                        itemExtent: 40,
                        magnification: 1.2,
                        scrollController: FixedExtentScrollController(initialItem: initialHour),
                        onSelectedItemChanged: (index) {
                          tempHour = index;
                        },
                        children: List.generate(
                          24,
                          (index) => Center(
                            child: Text(
                              index.toString().padLeft(2, '0'),
                              style: const TextStyle(color: Colors.black),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Separator
                    const Text(
                      ' : ',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    // Minutes picker
                    Expanded(
                      child: CupertinoPicker(
                        itemExtent: 40,
                        magnification: 1.2,
                        scrollController: FixedExtentScrollController(initialItem: initialMinute),
                        onSelectedItemChanged: (index) {
                          tempMinute = index;
                        },
                        children: List.generate(
                          60,
                          (index) => Center(
                            child: Text(
                              index.toString().padLeft(2, '0'),
                              style: const TextStyle(color: Colors.black),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showIntervalPicker(BuildContext context, String currentInterval, Function(String) onIntervalChanged) async {
    // Parse current interval to get hours and minutes
    int currentHours = 0;
    int currentMinutes = 0;
    
    if (currentInterval.contains('hour')) {
      currentHours = int.tryParse(currentInterval.replaceAll('hour', '').replaceAll('s', '')) ?? 1;
    } else if (currentInterval.contains('min')) {
      currentMinutes = int.tryParse(currentInterval.replaceAll('min', '')) ?? 40;
    }
    
    int tempHours = currentHours;
    int tempMinutes = currentMinutes;

    await showCupertinoModalPopup(
      context: context,
      builder: (context) {
        return Container(
          height: 300,
          color: Colors.white,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  border: Border(
                    bottom: BorderSide(color: Colors.grey[300]!),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      child: const Text(
                        'Cancel',
                        style: TextStyle(color: Colors.grey),
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      child: const Text(
                        'OK',
                        style: TextStyle(color: Colors.blue),
                      ),
                      onPressed: () {
                        // Kiểm tra nếu cả hours và minutes đều = 0
                        if (tempHours == 0 && tempMinutes == 0) {
                          // Hiển thị thông báo lỗi
                          showCupertinoDialog(
                            context: context,
                            builder: (context) => CupertinoAlertDialog(
                              title: const Text('Invalid Interval'),
                              content: const Text('Please select at least 10 minutes for the interval.'),
                              actions: [
                                CupertinoDialogAction(
                                  child: const Text('OK'),
                                  onPressed: () => Navigator.pop(context),
                                ),
                              ],
                            ),
                          );
                          return;
                        }
                        
                        // Convert back to interval string
                        String newInterval;
                        if (tempHours > 0) {
                          newInterval = tempHours == 1 ? '1hour' : '${tempHours}hours';
                          if (tempMinutes > 0) {
                            newInterval += ' ${tempMinutes}min';
                          }
                        } else {
                          newInterval = '${tempMinutes}min';
                        }
                        onIntervalChanged(newInterval);
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Row(
                  children: [
                    // Hours picker
                    Expanded(
                      child: CupertinoPicker(
                        itemExtent: 40,
                        magnification: 1.2,
                        scrollController: FixedExtentScrollController(initialItem: currentHours),
                        onSelectedItemChanged: (index) {
                          tempHours = index;
                        },
                        children: List.generate(
                          4,
                          (index) => Center(
                            child: Text(
                              index == 0 ? '0hours' : (index == 1 ? '1hour' : '${index}hours'),
                              style: const TextStyle(color: Colors.black),
                            ),
                          ),
                        ),
                      ),
                    ),
                                         // Minutes picker
                     Expanded(
                       child: CupertinoPicker(
                         itemExtent: 40,
                         magnification: 1.2,
                         scrollController: FixedExtentScrollController(initialItem: currentMinutes ~/ 10),
                         onSelectedItemChanged: (index) {
                           tempMinutes = index * 10;
                         },
                         children: List.generate(
                           6,
                           (index) => Center(
                             child: Text(
                               '${index * 10} min',
                               style: const TextStyle(color: Colors.black),
                             ),
                           ),
                         ),
                       ),
                     ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
