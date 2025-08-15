import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:water_genie/settings/settings_cubit.dart';
import 'package:water_genie/settings/setting_state.dart';

class PersonalInfoScreen extends StatelessWidget {
  const PersonalInfoScreen({super.key});

  Future<void> _showGenderDialog(BuildContext context, String currentGender) async {
    final String? selectedGender = await showCupertinoModalPopup(
      context: context,
      builder: (context) {
        return CupertinoActionSheet(
          title: const Text(
            'Gender',
            style: TextStyle(color: Colors.black),
          ),
          actions: <CupertinoActionSheetAction>[
            CupertinoActionSheetAction(
              child: const Text(
                'Male',
                style: TextStyle(color: Colors.black),
              ),
              onPressed: () => Navigator.pop(context, 'Male'),
            ),
            CupertinoActionSheetAction(
              child: const Text(
                'Female',
                style: TextStyle(color: Colors.black),
              ),
              onPressed: () => Navigator.pop(context, 'Female'),
            ),
            CupertinoActionSheetAction(
              child: const Text(
                'Others',
                style: TextStyle(color: Colors.black),
              ),
              onPressed: () => Navigator.pop(context, 'Others'),
            ),
          ],
          cancelButton: CupertinoActionSheetAction(
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.grey),
            ),
            onPressed: () => Navigator.pop(context),
          ),
        );
      },
    );

    if (selectedGender != null) {
      context.read<SettingCubit>().updatePersonalInfo(gender: selectedGender);
    }
  }

  Future<void> _showWeightDialog(BuildContext context, int currentWeight) async {
    final cubit = context.read<SettingCubit>();
    final TextEditingController weightController = TextEditingController(text: currentWeight.toString());
    
    showCupertinoDialog(
      context: context,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: const Text(
            'Weight',
            style: TextStyle(color: Colors.black),
          ),
          content: Column(
            children: [
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: CupertinoTextField(
                      controller: weightController,
                      placeholder: 'Weight',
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
                      'kg',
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
                final weight = int.tryParse(weightController.text.trim()) ?? 60;
                if (weight > 0) {
                  cubit.updatePersonalInfo(weight: weight);
                }
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _showTimePickerDialog(BuildContext context, String initialTime, Function(String) onTimeChanged) async {
    final initialHour = int.parse(initialTime.split(':')[0]);
    final initialMinute = int.parse(initialTime.split(':')[1]);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Personal Info',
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
                // Card trắng bo tròn chứa các mục personal info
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
                      _buildInfoItem(
                        context: context,
                        title: 'Gender',
                        value: state.gender,
                        onTap: () => _showGenderDialog(context, state.gender),
                      ),
                      const Divider(height: 1),
                      _buildInfoItem(
                        context: context,
                        title: 'Weight',
                        value: '${state.weight} kg',
                        onTap: () => _showWeightDialog(context, state.weight),
                      ),
                      const Divider(height: 1),
                      _buildInfoItem(
                        context: context,
                        title: 'Wake-up Time',
                        value: state.wakeUpTime,
                        onTap: () => _showTimePickerDialog(context, state.wakeUpTime, (time) {
                          context.read<SettingCubit>().updatePersonalInfo(wakeUpTime: time);
                        }),
                      ),
                      const Divider(height: 1),
                      _buildInfoItem(
                        context: context,
                        title: 'Bedtime',
                        value: state.bedTime,
                        onTap: () => _showTimePickerDialog(context, state.bedTime, (time) {
                          context.read<SettingCubit>().updatePersonalInfo(bedTime: time);
                        }),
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

  Widget _buildInfoItem({
    required BuildContext context,
    required String title,
    required String value,
    required VoidCallback onTap,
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
            value,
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
      onTap: onTap,
    );
  }
}


