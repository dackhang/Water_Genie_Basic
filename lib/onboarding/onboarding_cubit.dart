import 'package:flutter_bloc/flutter_bloc.dart';

// State cho Onboarding
abstract class OnboardingState {}

class OnboardingInitial extends OnboardingState {}

class OnboardingLoading extends OnboardingState {}

class OnboardingPageChanged extends OnboardingState {
  final int currentPage;
  final int totalPages;
  
  OnboardingPageChanged({
    required this.currentPage,
    required this.totalPages,
  });
}

class OnboardingCompleted extends OnboardingState {}

// Cubit để quản lý Onboarding
class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit() : super(OnboardingInitial());
  
  int _currentPage = 0;
  final int _totalPages = 3; // Số trang onboarding
  
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  
  // Chuyển đến trang tiếp theo
  void nextPage() {
    if (_currentPage < _totalPages - 1) {
      _currentPage++;
      emit(OnboardingPageChanged(
        currentPage: _currentPage,
        totalPages: _totalPages,
      ));
    } else {
      emit(OnboardingCompleted());
    }
  }
  
  // Chuyển đến trang trước
  void previousPage() {
    if (_currentPage > 0) {
      _currentPage--;
      emit(OnboardingPageChanged(
        currentPage: _currentPage,
        totalPages: _totalPages,
      ));
    }
  }
  
  // Bỏ qua onboarding
  void skipOnboarding() {
    emit(OnboardingCompleted());
  }
  
  // Kiểm tra có phải trang cuối không
  bool get isLastPage => _currentPage == _totalPages - 1;
  
  // Kiểm tra có phải trang đầu không
  bool get isFirstPage => _currentPage == 0;
}
