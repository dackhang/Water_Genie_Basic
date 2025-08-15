import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Các file màn hình con này được giả định là tồn tại

import 'package:water_genie/settings/drink_reminder_screen.dart';
import 'package:water_genie/settings/my_cups_screen.dart';
import 'package:water_genie/settings/personal_info_screen.dart';
import 'package:water_genie/settings/reset_setup_screen.dart';

// Lớp SettingState và SettingCubit được giả định là được import từ các file riêng.
import 'package:water_genie/settings/setting_state.dart';
import 'package:water_genie/settings/settings_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Setting',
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
                // Card trắng bo tròn chứa các mục settings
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
                      // Personal Info
                      _buildSettingsItem(
                        context: context,
                        icon: Icons.person_outline,
                        title: 'Personal Info',
                        subtitle: '${state.gender}, ${state.weight} kg',
                        onTap: () => _navigateToScreen(context, const PersonalInfoScreen()),
                      ),
                      
                      const Divider(height: 1),
                      
                      // Drink Reminder
                      _buildSettingsItem(
                        context: context,
                        icon: Icons.access_time,
                        title: 'Drink Reminder',
                        subtitle: state.drinkReminderEnabled 
                            ? 'On, ${state.reminderTimeStart} - ${state.reminderTimeEnd}'
                            : 'Off',
                        onTap: () => _navigateToScreen(context, const DrinkReminderScreen()),
                      ),
                      
                      const Divider(height: 1),
                      
                      // Daily Goal - chỉ hiển thị giá trị
                      _buildDailyGoalItem(
                        context: context,
                        onTap: () => _showDailyGoalDialog(context),
                      ),
                      
                      const Divider(height: 1),
                      
                      // My Cups
                      _buildSettingsItem(
                        context: context,
                        icon: Icons.coffee_outlined,
                        title: 'My Cups',
                        subtitle: 'Manage your cups',
                        onTap: () => _navigateToScreen(context, const MyCupsScreen()),
                      ),
                      
                      const Divider(height: 1),
                      
                      // Cup Units
                      _buildSettingsItem(
                        context: context,
                        icon: Icons.format_list_numbered,
                        title: 'Cup Units',
                        subtitle: state.cupUnits,
                        onTap: () => _showCupUnitsDialog(context, state.cupUnits),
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

  Widget _buildSettingsItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    Color? titleColor,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
      leading: Icon(
        icon,
        size: 28,
        color: Colors.grey[600],
      ),
      title: Text(
        title,
        style: TextStyle(
          color: titleColor ?? Colors.black,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: Colors.grey[600],
          fontSize: 14,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        color: Colors.grey,
      ),
      onTap: onTap,
    );
  }

  Widget _buildDailyGoalItem({
    required BuildContext context,
    required VoidCallback onTap,
  }) {
    return BlocBuilder<SettingCubit, SettingState>(
      builder: (context, state) {
        final cubit = context.read<SettingCubit>();
        final formattedGoal = cubit.getFormattedDailyGoal();
        
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
          leading: Icon(
            Icons.local_drink_outlined,
            size: 28,
            color: Colors.grey[600],
          ),
          title: const Text(
            'Daily Goal',
            style: TextStyle(
              color: Colors.black,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          subtitle: const Text(
            'Set your daily water intake goal',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 14,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                formattedGoal,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right,
                color: Colors.grey,
              ),
            ],
          ),
          onTap: onTap,
        );
      },
    );
  }

  void _navigateToScreen(BuildContext context, Widget screen) {
                        Navigator.push(
      context,
                          MaterialPageRoute(
                            builder: (ctx) => BlocProvider.value(
          value: context.read<SettingCubit>(),
          child: screen,
        ),
      ),
    );
  }

    void _showDailyGoalDialog(BuildContext context) {
    final cubit = context.read<SettingCubit>();
    // Luôn lấy giá trị hiện tại bằng ml
    final currentValueInMl = cubit.state.dailyGoal;
    
    final TextEditingController volumeController = TextEditingController(text: currentValueInMl.toString());
    
    showCupertinoDialog(
      context: context,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: const Text(
            'Daily Goal',
            style: TextStyle(color: Colors.black),
          ),
          content: Column(
            children: [
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: CupertinoTextField(
                      controller: volumeController,
                      placeholder: 'Volume',
                      placeholderStyle: const TextStyle(color: Colors.grey),
                      keyboardType: TextInputType.number,
                      autofocus: true,
                      style: const TextStyle(color: Colors.black),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3B9CF7),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'ml',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: <CupertinoDialogAction>[
            CupertinoDialogAction(
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.grey),
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            CupertinoDialogAction(
              isDefaultAction: true,
              child: const Text(
                'OK',
                style: TextStyle(color: Colors.blue),
              ),
              onPressed: () {
                final volume = int.tryParse(volumeController.text.trim()) ?? 0;
                if (volume > 0) {
                  // Luôn lưu bằng ml
                  cubit.updateDailyGoal(volume);
                }
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }





  void _showCupUnitsDialog(BuildContext context, String currentUnit) async {
    final List<String> units = ['ml', 'L'];
    int initialIndex = units.indexOf(currentUnit);
    initialIndex = initialIndex == -1 ? 0 : initialIndex;
    String tempUnit = currentUnit;
    final cubit = context.read<SettingCubit>();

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
                        cubit.updateCupUnits(tempUnit);
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              ),
              Expanded(
                child: CupertinoPicker(
                  itemExtent: 40,
                  magnification: 1.2,
                  scrollController: FixedExtentScrollController(initialItem: initialIndex),
                  onSelectedItemChanged: (index) {
                    tempUnit = units[index];
                  },
                  children: units
                      .map((unit) => Center(
                            child: Text(
                              unit,
                              style: const TextStyle(color: Colors.black),
                            ),
                          ))
                      .toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}


