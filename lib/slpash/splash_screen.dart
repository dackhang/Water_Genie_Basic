import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import '../onboarding/onboarding_screen.dart';
import '../services/setup_service.dart';
import '../main_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _fadeController;
  late AnimationController _waveController;
  late AnimationController _dotsController;
  late AnimationController _floatController;
  late Animation<double> _logoAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _waveAnimation;
  late Animation<double> _dotsAnimation;
  late Animation<double> _floatAnimation;

  @override
  void initState() {
    super.initState();
    
    // Khởi tạo animation controllers
    _logoController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _waveController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );

                   _dotsController = AnimationController(
        duration: const Duration(milliseconds: 3000),
        vsync: this,
      );

    _floatController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    // Tạo animations
    _logoAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _logoController,
      curve: Curves.elasticOut,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    ));

    _waveAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _waveController,
      curve: Curves.easeInOut,
    ));

    _dotsAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _dotsController,
      curve: Curves.easeInOut,
    ));

    _floatAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _floatController,
      curve: Curves.easeInOut,
    ));

    // Bắt đầu animations
    _startAnimations();
  }

  void _startAnimations() async {
    // Bắt đầu wave animation
    _waveController.repeat();
    
    // Bắt đầu logo animation
    _logoController.forward();
    
    // Đợi 1 giây rồi bắt đầu fade animation
    await Future.delayed(const Duration(seconds: 1));
    _fadeController.forward();
    
    // Bắt đầu dots animation
    _dotsController.repeat(reverse: true);
    
    // Bắt đầu float animation
    _floatController.repeat(reverse: true);
    
    // Chuyển hướng sau 3 giây
    Timer(const Duration(seconds: 3), () async {
      // Kiểm tra xem setup đã hoàn thành chưa
      final isSetupCompleted = await SetupService.isSetupCompleted();
      
      Widget nextScreen;
      if (isSetupCompleted) {
        // Nếu đã setup, chuyển thẳng đến MainScreen
        nextScreen = const MainScreen();
      } else {
        // Nếu chưa setup, chuyển đến OnboardingScreen
        nextScreen = const OnboardingScreen();
      }
      
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => nextScreen,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    _fadeController.dispose();
    _waveController.dispose();
    _dotsController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  Widget _buildWaterDropCharacter() {
    return AnimatedBuilder(
      animation: Listenable.merge([_logoAnimation, _floatAnimation]),
      builder: (context, child) {
        // Tính toán hiệu ứng đung đưa
        double scale = _logoAnimation.value;
        double floatScale = 1.0 + (0.05 * _floatAnimation.value); // Thay đổi kích thước 5%
        double rotation = (0.02 * _floatAnimation.value); // Xoay nhẹ 2 độ
        
        return Transform.scale(
          scale: scale * floatScale,
          child: Transform.rotate(
            angle: rotation,
            child: SizedBox(
              width: 200,
              height: 200,
              child: Stack(
                children: [
                 // Nhân vật giọt nước chính (sử dụng PNG)
                   Center(
                     child: Image.asset(
                       'assets/icon/Group_141.png',
                       width: 200,
                       height: 200,
                       fit: BoxFit.contain,
                     ),
                   ),
                  
                   // Chai nước (sử dụng PNG)
                   Positioned(
                     top: 23,
                     left: 25,
                     child: Image.asset(
                       'assets/icon/Group.png',
                       width: 40,
                       height: 50,
                       fit: BoxFit.contain,
                     ),
                   ),
                  // Giọt nước bay ra từ chai
                  ...List.generate(3, (index) {
                    return Positioned(
                      top: 85 + (index * 5),
                      left: 25,
                      child: AnimatedBuilder(
                        animation: _waveAnimation,
                        builder: (context, child) {
                          return Transform.translate(
                            offset: Offset(
                              (10 * _waveAnimation.value),
                              -(5 * _waveAnimation.value),
                            ),
                            child: Container(
                              width: 3,
                              height: 3,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(1.5),
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  }),
                  
                  
                   // Đồng hồ báo thức (sử dụng PNG)
                   Positioned(
                     top: 45,
                     right: 5,
                     child: Image.asset(
                       'assets/icon/20-Alarm_Clock.png',
                       width: 45,
                       height: 45,
                       fit: BoxFit.contain,
                     ),
                   ),
                  
                ],
              ),
            ),
          ),
        );
      },
    );
  }

           Widget _buildLoadingDots() {
      return AnimatedBuilder(
        animation: _dotsAnimation,
        builder: (context, child) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (index) {
              // Tính toán animation cho từng chấm
              double scale = 1.0;
              double opacity = 0.2;
              
              // Chỉ có 1 chấm sáng tại một thời điểm
              double animationValue = _dotsAnimation.value;
              int currentDot = (animationValue * 3).floor();
              
              if (index == currentDot) {
                // Chấm đang active - sáng và to
                double progress = (animationValue * 3 - currentDot);
                scale = 1.0 + (0.4 * progress);
                opacity = 0.2 + (0.8 * progress);
              }
              // Các chấm khác giữ nguyên mờ
              
              return Transform.scale(
                scale: scale,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(opacity),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              );
            }),
          );
        },
      );
    }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1976D2), // Xanh đậm
              Color(0xFF42A5F5), // Xanh trung bình
              Color(0xFF90CAF9), // Xanh nhạt
            ],
          ),
        ),
        child: Stack(
          children: [
            // Hiệu ứng sóng nước ở background
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _waveAnimation,
                builder: (context, child) {
                  return CustomPaint(
                    painter: WavePainter(_waveAnimation.value),
                  );
                },
              ),
            ),
            // Nội dung chính
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Nhân vật giọt nước
                  _buildWaterDropCharacter(),
                  
                  const SizedBox(height: 40),
                  
                  const SizedBox(height: 20),
                  
                  // Loading dots
                  _buildLoadingDots(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Custom painter cho hiệu ứng sóng nước
class WavePainter extends CustomPainter {
  final double animationValue;

  WavePainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..style = PaintingStyle.fill;

    final path = Path();
    
    // Vẽ sóng nước
    for (int i = 0; i < 3; i++) {
      path.reset();
      path.moveTo(0, size.height * 0.7 + (i * 20));
      
      for (double x = 0; x < size.width; x += 10) {
        final y = size.height * 0.7 + 
                  (i * 20) + 
                  (20 * sin((x / size.width * 2 * pi) + (animationValue * 2 * pi) + (i * pi / 3)));
        path.lineTo(x, y);
      }
      
      path.lineTo(size.width, size.height);
      path.lineTo(0, size.height);
      path.close();
      
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
