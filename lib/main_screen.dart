import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../home/home_screen.dart';
import '../report/report_screen.dart';
import '../history/history_screen.dart';
import '../settings/settings_screen.dart';
import '../settings/settings_cubit.dart';
import '../settings/setting_state.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  int _previousIndex = 0;
  
  // Method to safely refresh settings
  void _safeRefreshSettings() {
    if (mounted) {
      try {
        context.read<SettingCubit>().refreshSettings();
      } catch (e) {
        print('Could not refresh settings: $e');
      }
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _previousIndex = _selectedIndex;
      _selectedIndex = index;
    });
    
    // Refresh Home screen when returning to it
    if (index == 0 && _previousIndex != 0) {
      // Small delay to ensure the screen is built
      Future.delayed(const Duration(milliseconds: 100), _safeRefreshSettings);
    }
  }
  
  @override
  void initState() {
    super.initState();
  }
  
  Widget _getPage(int index) {
    switch (index) {
      case 0:
        return HomeScreen();
      case 1:
        return ReportScreen();
      case 2:
        return HistoryScreen();
      case 3:
        return SettingsScreen();
      default:
        return HomeScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SettingCubit(),
      child: BlocListener<SettingCubit, SettingState>(
        listener: (context, state) {
          // If we're on Home screen, force a rebuild
          if (_selectedIndex == 0 && mounted) {
            setState(() {});
          }
        },
        child: Scaffold(
          body: _getPage(_selectedIndex),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: Colors.blue,
            unselectedItemColor: Colors.grey,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.report),
                label: 'Report',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.history),
                label: 'History',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.settings),
                label: 'Setting',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
