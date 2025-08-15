import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../main_screen.dart'; // Import MainScreen
import '../services/setup_service.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  static const int _totalSteps = 5;

  // Trạng thái cho từng màn hình
  String _selectedGender = '';
  final TextEditingController _weightController = TextEditingController();
  int _bodyWeight = 0;
  int _wakeUpHour = 7;
  int _wakeUpMinute = 0;
  int _bedHour = 23;
  int _bedMinute = 0;
  int _dailyGoal = 2500; // ml

  // Phương thức chuyển đến trang tiếp theo
  void _nextPage() async {
    if (_currentPage < _totalSteps - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeIn,
      );
    } else {
      // Khi đến màn hình cuối, lưu dữ liệu setup và chuyển đến MainScreen
      await SetupService.saveSetupData(
        gender: _selectedGender,
        weight: _bodyWeight,
        wakeUpHour: _wakeUpHour,
        wakeUpMinute: _wakeUpMinute,
        bedHour: _bedHour,
        bedMinute: _bedMinute,
        dailyGoal: _dailyGoal,
      );
      
      // Chuyển đến màn hình chính của ứng dụng
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainScreen()),
      );
    }
  }

  // Phương thức quay lại trang trước
  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: _currentPage == 0
            ? null // Không hiển thị nút quay lại ở trang đầu
            : IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black),
                onPressed: _previousPage,
              ),
        title: _buildProgressBar(),
      ),
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(), // Vô hiệu hóa vuốt
        onPageChanged: (int page) {
          setState(() {
            _currentPage = page;
          });
        },
        children: [
          _buildGenderPage(),
          _buildWeightPage(),
          _buildWakeUpTimePage(),
          _buildBedTimePage(),
          _buildDailyGoalPage(),
        ],
      ),
    );
  }

  // Widget thanh tiến trình ở AppBar
  Widget _buildProgressBar() {
    return Padding(
      padding: EdgeInsets.only(right: _currentPage == 0 ? 0 : 16.0),
      child: Row(
        children: [
          Expanded(
            child: LinearProgressIndicator(
              value: (_currentPage + 1) / _totalSteps,
              backgroundColor: Colors.grey[300],
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF3B9CF7)),
              minHeight: 8,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${_currentPage + 1}/$_totalSteps',
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  // MARK: - Màn hình 1: Chọn giới tính
  Widget _buildGenderPage() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            "What's your gender?",
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            "Please choose your gender so that app can recommend the right water amount",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildGenderOption('Male', 'male', Icons.male),
              const SizedBox(width: 24),
              _buildGenderOption('Female', 'female', Icons.female),
            ],
          ),
          const SizedBox(height: 32),
          TextButton(
            onPressed: () {
              setState(() {
                _selectedGender = 'prefer_not_to_say';
              });
            },
            child: Text(
              'Prefer not to say',
              style: TextStyle(
                color: _selectedGender == 'prefer_not_to_say'
                    ? const Color(0xFF3B9CF7)
                    : const Color(0xFF6B7280),
                decoration: TextDecoration.underline,
              ),
            ),
          ),
          const Spacer(),
          _buildContinueButton(_selectedGender.isNotEmpty && _selectedGender != 'prefer_not_to_say'),
        ],
      ),
    );
  }

  // Widget tùy chọn giới tính (nam/nữ)
  Widget _buildGenderOption(String label, String value, IconData icon) {
    bool isSelected = _selectedGender == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedGender = value;
        });
      },
      child: Column(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFE8F3FF) : Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? const Color(0xFF3B9CF7) : Colors.grey[300]!,
                width: 2,
              ),
            ),
            child: Icon(
              icon,
              size: 50,
              color: isSelected ? const Color(0xFF3B9CF7) : Colors.black54,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? const Color(0xFF3B9CF7) : const Color(0xFF6B7280),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // MARK: - Màn hình 2: Nhập cân nặng
  Widget _buildWeightPage() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "How much do you weigh?",
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            "Your weight plays a crucial role in determining your hydration needs. Select your weight below",
            textAlign: TextAlign.start,
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 40),
          const Text(
            'Body weight (Unit: Kg)',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _weightController,
            keyboardType: TextInputType.number,
            style: const TextStyle(
              fontSize: 18,
              color: Color(0xFF1F2937),
            ),
            decoration: InputDecoration(
              hintText: 'Weight (kg)',
              hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF3B9CF7)),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            ),
            onChanged: (value) {
              setState(() {
                _bodyWeight = int.tryParse(value) ?? 0;
              });
            },
          ),
          const Spacer(),
          _buildContinueButton(_bodyWeight > 0),
        ],
      ),
    );
  }

  // MARK: - Màn hình 3: Chọn giờ thức dậy
  Widget _buildWakeUpTimePage() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            "What time do you usually wake up?",
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            "Drink water right after waking up will make you feel strong & more energized",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 40),
          _buildTimePicker(
            initialHour: _wakeUpHour,
            initialMinute: _wakeUpMinute,
            onHourChanged: (hour) {
              setState(() => _wakeUpHour = hour);
            },
            onMinuteChanged: (minute) {
              setState(() => _wakeUpMinute = minute);
            },
          ),
          const Spacer(),
          _buildContinueButton(true),
        ],
      ),
    );
  }

  // MARK: - Màn hình 4: Chọn giờ đi ngủ
  Widget _buildBedTimePage() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            "What time do you usually go to bed?",
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            "Your bedtime influences your hydration pattern. Choose your typical bedtime",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 40),
          _buildTimePicker(
            initialHour: _bedHour,
            initialMinute: _bedMinute,
            onHourChanged: (hour) {
              setState(() => _bedHour = hour);
            },
            onMinuteChanged: (minute) {
              setState(() => _bedMinute = minute);
            },
          ),
          const Spacer(),
          _buildContinueButton(true),
        ],
      ),
    );
  }

  // Widget chọn thời gian bằng ListWheelScrollView
  Widget _buildTimePicker({
    required int initialHour,
    required int initialMinute,
    required Function(int hour) onHourChanged,
    required Function(int minute) onMinuteChanged,
  }) {
    final FixedExtentScrollController hourController =
        FixedExtentScrollController(initialItem: initialHour);
    final FixedExtentScrollController minuteController =
        FixedExtentScrollController(initialItem: initialMinute);

    final List<int> hours = List.generate(24, (index) => index);
    final List<int> minutes = List.generate(60, (index) => index);

    return SizedBox(
      height: 200,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: CupertinoPicker(
              scrollController: hourController,
              itemExtent: 50,
              looping: true,
              useMagnifier: true,
              magnification: 1.2,
              onSelectedItemChanged: (index) {
                onHourChanged(hours[index]);
              },
              children: hours.map((hour) {
                return Center(
                  child: Text(
                    hour.toString().padLeft(2, '0'),
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                );
              }).toList(),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              ':',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
            ),
          ),
          Expanded(
            child: CupertinoPicker(
              scrollController: minuteController,
              itemExtent: 50,
              looping: true,
              useMagnifier: true,
              magnification: 1.2,
              onSelectedItemChanged: (index) {
                onMinuteChanged(minutes[index]);
              },
              children: minutes.map((minute) {
                return Center(
                  child: Text(
                    minute.toString().padLeft(2, '0'),
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // MARK: - Màn hình 5: Thiết lập mục tiêu hàng ngày
  Widget _buildDailyGoalPage() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            "Your daily goal is",
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 16),
          const Spacer(),
          SizedBox(
            width: 200,
            height: 250,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.network(
                  'https://placehold.co/100x150/ffffff/000000?text=Water+Glass',
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.local_drink,
                      size: 100,
                      color: Color(0xFF3B9CF7),
                    );
                  },
                ),
                const SizedBox(height: 20),
                Text.rich(
                  TextSpan(
                    text: '$_dailyGoal',
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF3B9CF7),
                    ),
                    children: const [
                      TextSpan(
                        text: ' ml',
                        style: TextStyle(
                          fontSize: 24,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: _showAdjustGoalDialog,
            child: const Text(
              'Adjust',
              style: TextStyle(
                color: Color(0xFF3B9CF7),
                decoration: TextDecoration.underline,
                fontSize: 16,
              ),
            ),
          ),
          const Spacer(),
          _buildStartButton(),
        ],
      ),
    );
  }

  // Widget nút "Continue"
  Widget _buildContinueButton(bool isEnabled) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: isEnabled ? _nextPage : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: isEnabled ? const Color(0xFF3B9CF7) : Colors.grey[400],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 0,
        ),
        child: const Text(
          'Continue',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  // Widget nút "Start"
  Widget _buildStartButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: _nextPage,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF3B9CF7),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 0,
        ),
        child: const Text(
          'Start',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  // Dialog để điều chỉnh mục tiêu
  void _showAdjustGoalDialog() {
    showCupertinoDialog(
      context: context,
      builder: (BuildContext context) {
        int tempGoal = _dailyGoal;
        return CupertinoAlertDialog(
          title: const Text('Adjust goal'),
          content: Column(
            children: [
              const SizedBox(height: 8),
                             Row(
                 children: [
                   Expanded(
                     child: CupertinoTextField(
                       keyboardType: const TextInputType.numberWithOptions(decimal: false, signed: false),
                       autofocus: true,
                       controller: TextEditingController(text: tempGoal.toString()),
                       onChanged: (value) {
                         tempGoal = int.tryParse(value) ?? 0;
                       },
                       decoration: BoxDecoration(
                         color: Colors.white,
                         border: Border.all(color: CupertinoColors.lightBackgroundGray),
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
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            CupertinoDialogAction(
              isDefaultAction: true,
              child: const Text('OK'),
              onPressed: () {
                setState(() {
                  _dailyGoal = tempGoal;
                });
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}
