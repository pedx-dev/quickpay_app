// lib/auth/login_page.dart
import 'package:flutter/cupertino.dart';
import 'package:hive/hive.dart';
import 'package:local_auth/local_auth.dart';
import '../homepage.dart';
import 'signup_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final LocalAuthentication auth = LocalAuthentication();
  String msg = "";
  bool hidePassword = true;
  bool _isBiometricAvailable = false;
  bool _biometricsEnabled = false;
  bool _hasFaceID = false;

  final databaseBox = Hive.box("database");
  final walletBox = Hive.box("walletBox");

  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();

  @override
  void initState() {
    super.initState();
    _checkSettings();
  }

  Future<void> _checkSettings() async {
    // Check if biometrics are enabled in settings
    final biometricsEnabled = databaseBox.get("biometrics") ?? false;

    // Check if device supports biometrics
    final bool canAuthenticateWithBiometrics = await auth.canCheckBiometrics;
    final bool isDeviceSupported = await auth.isDeviceSupported();
    final bool isAvailable = canAuthenticateWithBiometrics || isDeviceSupported;

    // Detect if Face ID is available
    bool hasFaceID = false;
    if (isAvailable) {
      final List<BiometricType> availableBiometrics =
          await auth.getAvailableBiometrics();
      hasFaceID = availableBiometrics.contains(BiometricType.face);
    }

    setState(() {
      _biometricsEnabled = biometricsEnabled;
      _isBiometricAvailable = isAvailable;
      _hasFaceID = hasFaceID;
    });

    // Auto-login with biometrics if enabled
    if (biometricsEnabled && isAvailable && mounted) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          _authenticateWithBiometrics();
        }
      });
    }
  }

  Future<void> _authenticateWithBiometrics() async {
    try {
      final bool didAuthenticate = await auth.authenticate(
        localizedReason: _hasFaceID
            ? 'Use Face ID to log in to QuickPay'
            : 'Use Touch ID to log in to QuickPay',
        options: const AuthenticationOptions(
          biometricOnly: false, // allow passcode fallback on iOS
          stickyAuth: true,
        ),
      );

      if (didAuthenticate) {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            CupertinoPageRoute(builder: (context) => const HomePage()),
          );
        }
      } else {
        setState(() {
          msg = "Authentication cancelled";
        });
      }
    } catch (e) {
      setState(() {
        msg = "Biometric error: ${e.toString()}";
      });
    }
  }

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 80),
                const Text(
                  'Login',
                  style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Welcome back to QuickPay',
                  style: TextStyle(fontSize: 16, color: CupertinoColors.systemGrey),
                ),
                const SizedBox(height: 40),
                CupertinoTextField(
                  controller: _username,
                  placeholder: "Username",
                  prefix: const Padding(
                    padding: EdgeInsets.only(left: 8.0),
                    child: Icon(CupertinoIcons.person),
                  ),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: CupertinoColors.systemGrey6,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 16),
                CupertinoTextField(
                  controller: _password,
                  placeholder: "Password",
                  prefix: const Padding(
                    padding: EdgeInsets.only(left: 8.0),
                    child: Icon(CupertinoIcons.padlock),
                  ),
                  padding: const EdgeInsets.all(16),
                  obscureText: hidePassword,
                  decoration: BoxDecoration(
                    color: CupertinoColors.systemGrey6,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  suffix: CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: Icon(hidePassword ? CupertinoIcons.eye : CupertinoIcons.eye_slash),
                    onPressed: () {
                      setState(() {
                        hidePassword = !hidePassword;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 24),
                Center(
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: CupertinoButton.filled(
                          child: const Text('Sign In'),
                          onPressed: () {
                            if (_username.text.trim() == databaseBox.get("username") &&
                                _password.text.trim() == databaseBox.get("password")) {
                              setState(() {
                                msg = "";
                              });
                              Navigator.pushReplacement(
                                context,
                                CupertinoPageRoute(builder: (context) => const HomePage()),
                              );
                            } else {
                              setState(() {
                                msg = "Invalid username or password";
                              });
                            }
                          },
                        ),
                      ),

                      // Biometric Login Button - ONLY SHOW IF ENABLED IN SETTINGS
                      if (_biometricsEnabled && _isBiometricAvailable) ...[
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(color: CupertinoColors.systemGrey5),
                              bottom: BorderSide(color: CupertinoColors.systemGrey5),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: CupertinoButton(
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  onPressed: _authenticateWithBiometrics,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        _hasFaceID
                                            ? CupertinoIcons.person_crop_circle
                                            : CupertinoIcons.circle_grid_hex_fill,
                                        size: 24,
                                        color: CupertinoColors.activeBlue,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        _hasFaceID
                                            ? 'Login with Face ID'
                                            : 'Login with Touch ID',
                                        style: const TextStyle(
                                          color: CupertinoColors.activeBlue,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 16),
                      CupertinoButton(
                        padding: EdgeInsets.zero,
                        child: const Text('Reset All Data',
                          style: TextStyle(
                            color: CupertinoColors.destructiveRed,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        onPressed: () async {
                          // If biometrics is enabled, verify first before showing reset dialog
                          if (_biometricsEnabled && _isBiometricAvailable) {
                            try {
                              final bool verified = await auth.authenticate(
                                localizedReason: _hasFaceID
                                    ? 'Verify with Face ID to reset all data'
                                    : 'Verify with Touch ID to reset all data',
                                options: const AuthenticationOptions(
                                  biometricOnly: false,
                                  stickyAuth: true,
                                ),
                              );
                              if (!verified) return; // cancelled or failed, stop
                            } catch (e) {
                              setState(() {
                                msg = "Biometric error: ${e.toString()}";
                              });
                              return;
                            }
                          }

                          // Show confirmation dialog
                          if (!mounted) return;
                          showCupertinoDialog(
                            context: context,
                            builder: (dialogContext) {
                              return CupertinoAlertDialog(
                                title: const Text("Reset All Data"),
                                content: const Text(
                                    "Are you sure you want to delete ALL data?\n\n"
                                        "• Username & Password\n"
                                        "• Biometric settings\n"
                                        "• Notification settings\n"
                                        "• Wallet balance (reset to ₱1,000)\n\n"
                                        "This action cannot be undone."
                                ),
                                actions: [
                                  CupertinoDialogAction(
                                    child: const Text('Cancel'),
                                    onPressed: () {
                                      Navigator.pop(dialogContext);
                                    },
                                  ),
                                  CupertinoDialogAction(
                                    isDestructiveAction: true,
                                    child: const Text('Reset Everything'),
                                    onPressed: () async {
                                      Navigator.pop(dialogContext);

                                      // Reset all data
                                      await databaseBox.delete("username");
                                      await databaseBox.delete("password");
                                      await databaseBox.delete("biometrics");
                                      await walletBox.put("balance", 1000.00);
                                      await walletBox.put("biometricEnabled", false);
                                      await walletBox.put("notificationsEnabled", true);

                                      if (mounted) {
                                        Navigator.pushReplacement(
                                          context,
                                          CupertinoPageRoute(builder: (context) => const SignupPage()),
                                        );
                                      }
                                    },
                                  ),
                                ],
                              );
                            },
                          );
                        },
                      ),
                      if (msg.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 16.0),
                          child: Text(
                            msg,
                            style: const TextStyle(color: CupertinoColors.destructiveRed),
                            textAlign: TextAlign.center,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}