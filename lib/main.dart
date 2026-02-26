// main.dart
import 'package:flutter/cupertino.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:local_auth/local_auth.dart';
import 'splash_screen.dart';
import 'homepage.dart'; // Import the homepage

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();
  await Hive.openBox('walletBox');
  await Hive.openBox('database'); // For auth system

  runApp(const WalletApp());
}

class WalletApp extends StatelessWidget {
  const WalletApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: darkModeNotifier,
      builder: (context, isDarkMode, child) {
        return CupertinoApp(
          title: 'QuickPay Wallet',
          debugShowCheckedModeBanner: false,
          theme: CupertinoThemeData(
            brightness: isDarkMode ? Brightness.dark : Brightness.light,
            primaryColor: CupertinoColors.systemPurple,
            scaffoldBackgroundColor: isDarkMode
                ? CupertinoColors.darkBackgroundGray
                : CupertinoColors.systemGroupedBackground,
            barBackgroundColor: isDarkMode
                ? CupertinoColors.darkBackgroundGray
                : CupertinoColors.systemGroupedBackground,
            textTheme: CupertinoTextThemeData(
              navTitleTextStyle: TextStyle(
                color: isDarkMode
                    ? CupertinoColors.white
                    : CupertinoColors.label,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
              textStyle: TextStyle(
                color: isDarkMode
                    ? CupertinoColors.white
                    : CupertinoColors.label,
              ),
            ),
          ),
          home: const SplashScreen(),
        );
      },
    );
  }
}