// import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Phần 1: Định nghĩa lớp trạng thái (State)
// Lớp này chứa tất cả các biến cần quản lý trạng thái
class SetupState extends Equatable {
  final String selectedGender;
  final int bodyWeight;
  final int wakeUpHour;
  final int wakeUpMinute;
  final int bedHour;
  final int bedMinute;
  final int dailyGoal;

  const SetupState({
    this.selectedGender = '',
    this.bodyWeight = 0,
    this.wakeUpHour = 7,
    this.wakeUpMinute = 0,
    this.bedHour = 23,
    this.bedMinute = 0,
    this.dailyGoal = 2500,
  });

  // Phương thức copyWith giúp tạo một trạng thái mới không thay đổi trạng thái cũ (immutability)
  SetupState copyWith({
    String? selectedGender,
    int? bodyWeight,
    int? wakeUpHour,
    int? wakeUpMinute,
    int? bedHour,
    int? bedMinute,
    int? dailyGoal,
  }) {
    return SetupState(
      selectedGender: selectedGender ?? this.selectedGender,
      bodyWeight: bodyWeight ?? this.bodyWeight,
      wakeUpHour: wakeUpHour ?? this.wakeUpHour,
      wakeUpMinute: wakeUpMinute ?? this.wakeUpMinute,
      bedHour: bedHour ?? this.bedHour,
      bedMinute: bedMinute ?? this.bedMinute,
      dailyGoal: dailyGoal ?? this.dailyGoal,
    );
  }

  // Equatable giúp so sánh hai trạng thái có bằng nhau hay không
  @override
  List<Object> get props => [
        selectedGender,
        bodyWeight,
        wakeUpHour,
        wakeUpMinute,
        bedHour,
        bedMinute,
        dailyGoal,
      ];
}

// Phần 2: Định nghĩa lớp Cubit
// Lớp này chứa logic để thay đổi trạng thái
class SetupCubit extends Cubit<SetupState> {
  // Khởi tạo Cubit với trạng thái ban đầu
  SetupCubit() : super(const SetupState());

  // Phương thức cập nhật giới tính
  void updateGender(String gender) {
    emit(state.copyWith(selectedGender: gender));
  }

  // Phương thức cập nhật cân nặng
  void updateBodyWeight(int weight) {
    emit(state.copyWith(bodyWeight: weight));
  }

  // Phương thức cập nhật giờ thức dậy
  void updateWakeUpTime(int hour, int minute) {
    emit(state.copyWith(wakeUpHour: hour, wakeUpMinute: minute));
  }

  // Phương thức cập nhật giờ đi ngủ
  void updateBedTime(int hour, int minute) {
    emit(state.copyWith(bedHour: hour, bedMinute: minute));
  }

  // Phương thức cập nhật mục tiêu hàng ngày
  void updateDailyGoal(int goal) {
    emit(state.copyWith(dailyGoal: goal));
  }
}