import 'package:flutter/material.dart';
import 'package:equatable/equatable.dart';

// This class defines the application state.
// It contains all the settings that need to be managed.
@immutable
class SettingState extends Equatable {
  final String gender;
  final int weight;
  final String wakeUpTime;
  final String bedTime;
  final int dailyGoal;
  final String cupUnits;
  final bool drinkReminderEnabled;
  final String reminderTimeStart;
  final String reminderTimeEnd;
  final String reminderInterval;

  const SettingState({
    required this.gender,
    required this.weight,
    required this.wakeUpTime,
    required this.bedTime,
    required this.dailyGoal,
    required this.cupUnits,
    required this.drinkReminderEnabled,
    required this.reminderTimeStart,
    required this.reminderTimeEnd,
    required this.reminderInterval,
  });

  // A utility method to create a copy of the state with changes.
  SettingState copyWith({
    String? gender,
    int? weight,
    String? wakeUpTime,
    String? bedTime,
    int? dailyGoal,
    String? cupUnits,
    bool? drinkReminderEnabled,
    String? reminderTimeStart,
    String? reminderTimeEnd,
    String? reminderInterval,
  }) {
    return SettingState(
      gender: gender ?? this.gender,
      weight: weight ?? this.weight,
      wakeUpTime: wakeUpTime ?? this.wakeUpTime,
      bedTime: bedTime ?? this.bedTime,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      cupUnits: cupUnits ?? this.cupUnits,
      drinkReminderEnabled: drinkReminderEnabled ?? this.drinkReminderEnabled,
      reminderTimeStart: reminderTimeStart ?? this.reminderTimeStart,
      reminderTimeEnd: reminderTimeEnd ?? this.reminderTimeEnd,
      reminderInterval: reminderInterval ?? this.reminderInterval,
    );
  }

  @override
  List<Object?> get props => [
    gender,
    weight,
    wakeUpTime,
    bedTime,
    dailyGoal,
    cupUnits,
    drinkReminderEnabled,
    reminderTimeStart,
    reminderTimeEnd,
    reminderInterval,
  ];
}
