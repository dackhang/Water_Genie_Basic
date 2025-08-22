# Water Genie

A comprehensive Flutter application designed to help users track and manage their daily water intake with intelligent reminders and detailed analytics.

## 🚀 Features

### Core Functionality
* **Daily Water Tracking:** Log water consumption in real-time with customizable cup sizes
* **Personalized Goals:** Set custom daily hydration targets based on personal preferences
* **Smart Reminders:** Receive intelligent notifications with customizable scheduling
* **Progress Visualization:** View detailed statistics with interactive charts and reports
* **Historical Data:** Track your hydration patterns over time with comprehensive history

### Advanced Features
* **Cross-Platform Support:** Works seamlessly on Android, iOS, Web, Windows, and macOS
* **Customizable Units:** Choose between milliliters (ml) and liters (L)
* **Goal Achievement:** Celebrate when you reach your daily hydration targets
* **Onboarding Experience:** User-friendly setup process for new users
* **Responsive Design:** Beautiful Material Design interface with smooth animations

## 🛠️ Technologies Used

* **Framework:** Flutter 3.8.1+
* **Language:** Dart
* **State Management:** Flutter BLoC (Business Logic Component)
* **Local Storage:** SharedPreferences
* **Notifications:** Flutter Local Notifications
* **Charts:** FL Chart
* **Time Management:** Timezone package
* **Icons:** Flutter Launcher Icons

## 🚀 Getting Started

### Prerequisites
* Flutter SDK (3.8.1 or higher)
* Dart SDK
* Android Studio / VS Code
* Android Emulator or Physical Device

### Installation

1. **Clone the repository**
   ```bash
   cd water_genie
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the application**
   ```bash
   flutter run
   ```

### Platform-Specific Setup

#### Android
* Minimum SDK: 21
* Permissions: Notifications, Vibration, Boot Completed

#### iOS
* iOS 11.0 or higher
* Permissions: Notifications, Badge, Sound

#### Web
* Modern web browsers (Chrome, Firefox, Safari, Edge)

#### Desktop
* Windows 10/11, macOS 10.14+, Linux

## 🔧 Configuration

### Notification Settings
The app allows users to configure:
* Reminder start and end times
* Notification intervals (hourly, custom minutes)
* Notification sound and vibration preferences

### Data Storage
* Water intake data is stored locally using SharedPreferences
* Historical data is automatically managed and reset daily
* User preferences and settings are persisted across app sessions

## 🤝 Contributing

We welcome contributions to make Water Genie even better!

### Reporting Issues
* Feel free to **open an issue** if you find a bug or have a feature request
* Please provide detailed information about the issue, including:
  * Device/OS version
  * Flutter version
  * Steps to reproduce
  * Expected vs actual behavior

## 📊 Features in Detail

### Water Tracking
- Real-time water intake logging
- Customizable cup sizes
- Visual progress indicators
- Daily goal tracking

### Smart Notifications
- Customizable reminder schedules
- Timezone-aware notifications
- Multiple notification intervals
- Background notification support

### Analytics & Reports
- Daily, weekly, and monthly statistics
- Interactive charts and graphs
- Progress visualization
- Achievement tracking

## 📄 License

This project is licensed under the [MIT License](https://opensource.org/licenses/MIT) - see the [LICENSE](LICENSE) file for details.
