import 'package:flutter/material.dart';
import 'dart:math' as math;

class DailyGoalAchievedScreen extends StatefulWidget {
  const DailyGoalAchievedScreen({super.key});

  @override
  State<DailyGoalAchievedScreen> createState() => _DailyGoalAchievedScreenState();
}

class _DailyGoalAchievedScreenState extends State<DailyGoalAchievedScreen>
    with TickerProviderStateMixin {
  late AnimationController _confettiController;
  late AnimationController _cupController;
  late Animation<double> _cupAnimation;
  late Animation<double> _confettiAnimation;

  @override
  void initState() {
    super.initState();
    
    // Confetti animation
    _confettiController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    
    // Cup animation
    _cupController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    _cupAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _cupController,
      curve: Curves.elasticOut,
    ));
    
    _confettiAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _confettiController,
      curve: Curves.easeInOut,
    ));
    
    // Start animations
    _cupController.forward();
    _confettiController.repeat();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _cupController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
                     // Confetti background
           ...List.generate(100, (index) => _buildConfetti(index)),
          
                     // Main content
           SafeArea(
             child: Column(
               children: [
                 const SizedBox(height: 80),
                 
                 // Cup with animation
                 AnimatedBuilder(
                   animation: _cupAnimation,
                   builder: (context, child) {
                     return Transform.scale(
                       scale: _cupAnimation.value,
                       child: _buildCup(),
                     );
                   },
                 ),
                 
                 const SizedBox(height: 50),
                 
                 // Title
                 const Text(
                   'Daily Goal Achieved!',
                   style: TextStyle(
                     fontSize: 36,
                     fontWeight: FontWeight.bold,
                     color: Colors.black,
                     letterSpacing: -0.5,
                   ),
                   textAlign: TextAlign.center,
                 ),
                 
                 const SizedBox(height: 20),
                 
                 // Description
                 Padding(
                   padding: const EdgeInsets.symmetric(horizontal: 50),
                   child: RichText(
                     textAlign: TextAlign.center,
                     text: TextSpan(
                       style: TextStyle(
                         fontSize: 20,
                         color: Colors.grey[600],
                         height: 1.4,
                         fontWeight: FontWeight.w400,
                       ),
                       children: [
                         const TextSpan(text: 'Earn this award '),
                                                   const TextSpan(text: 'every '),
                         const TextSpan(text: 'time you reach your daily water intake target!'),
                       ],
                     ),
                   ),
                 ),
                 
                                   const SizedBox(height: 60),
                  
                  // Back to Home button
                  Padding(
                    padding: const EdgeInsets.only(left: 40, right: 40, bottom: 60),
                    child: SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3B9CF7),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(50),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Back to Home',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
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
  }

  Widget _buildCup() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Background group1.png
        Image.asset(
          'assets/home/group1.png',
          width: 300,
          height: 300,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              width: 149.7,
              height: 252.08,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFFFF200), // Bright yellow
                    Color(0xFFFFD700), // Gold
                    Color(0xFFFF8C00), // Dark orange
                  ],
                  stops: [0.0, 0.5, 1.0],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFD700).withOpacity(0.6),
                    blurRadius: 40,
                    spreadRadius: 15,
                    offset: const Offset(0, 0),
                  ),
                  BoxShadow(
                    color: const Color(0xFFFFD700).withOpacity(0.3),
                    blurRadius: 60,
                    spreadRadius: 20,
                    offset: const Offset(0, 0),
                  ),
                ],
              ),
              child: const Icon(
                Icons.emoji_events,
                size: 80,
                color: Colors.white,
              ),
            );
          },
        ),
        // Foreground cup.png
        Image.asset(
          'assets/home/cup.png',
          width: 149.7,
          height: 252.08,
          errorBuilder: (context, error, stackTrace) {
            return const SizedBox.shrink();
          },
        ),
      ],
    );
  }

  Widget _buildConfetti(int index) {
    final random = math.Random(index);
    final confettiImages = [
      'assets/home/layers/Vector.png',
      'assets/home/layers/Vector-1.png',
      'assets/home/layers/Vector-2.png',
      'assets/home/layers/Vector-3.png',
      'assets/home/layers/Vector-4.png',
      'assets/home/layers/Vector-5.png',
      'assets/home/layers/Vector-6.png',
      'assets/home/layers/Vector-7.png',
      'assets/home/layers/Vector-8.png',
      'assets/home/layers/Vector-9.png',
      'assets/home/layers/Vector-10.png',
      'assets/home/layers/Vector-11.png',
      'assets/home/layers/Vector-12.png',
      'assets/home/layers/Vector-13.png',
      'assets/home/layers/Vector-14.png',
      'assets/home/layers/Vector-15.png',
      'assets/home/layers/Vector-16.png',
      'assets/home/layers/Vector-17.png',
      'assets/home/layers/Vector-18.png',
      'assets/home/layers/Vector-19.png',
      'assets/home/layers/Vector-20.png',
      'assets/home/layers/Vector-21.png',
      'assets/home/layers/Vector-22.png',
      'assets/home/layers/Vector-23.png',
      'assets/home/layers/Vector-24.png',
      'assets/home/layers/Vector-25.png',
      'assets/home/layers/Vector-26.png',
      'assets/home/layers/Vector-27.png',
      'assets/home/layers/Vector-28.png',
      'assets/home/layers/Vector-29.png',
      'assets/home/layers/Vector-30.png',
      'assets/home/layers/Vector-31.png',
      'assets/home/layers/Vector-32.png',
      'assets/home/layers/Vector-33.png',
      'assets/home/layers/Vector-34.png',
    ];
    
    return AnimatedBuilder(
      animation: _confettiAnimation,
      builder: (context, child) {
        final screenWidth = MediaQuery.of(context).size.width;
        final screenHeight = MediaQuery.of(context).size.height;
        
        final x = random.nextDouble() * screenWidth;
        final y = (random.nextDouble() * screenHeight * 0.9) + (screenHeight * 0.05);
        final scale = 0.3 + random.nextDouble() * 0.7;
        final rotation = random.nextDouble() * 360;
        
        return Positioned(
          left: x,
          top: y - (_confettiAnimation.value * 50),
          child: Transform.rotate(
            angle: rotation * math.pi / 180,
            child: Transform.scale(
              scale: scale,
              child: Image.asset(
                confettiImages[random.nextInt(confettiImages.length)],
                width: 8,
                height: 8,
                errorBuilder: (context, error, stackTrace) {
                  // Fallback to colored circle if image fails
                  final colors = [
                    const Color(0xFFFF4500), // Red
                    const Color(0xFFFFA500), // Orange
                    const Color(0xFFFFD700), // Gold
                    const Color(0xFFE91E63), // Pink
                    const Color(0xFFFF6347), // Tomato
                    const Color(0xFFFFB6C1), // Light pink
                  ];
                  return Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: colors[random.nextInt(colors.length)],
                      shape: BoxShape.circle,
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
