import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/auth_service.dart';
import '../services/app_settings.dart';
import 'change_pin_page.dart';
import 'change_password_page.dart';
import 'login_page.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  static const Color navy = Color(0xFF061A40);
  static const Color gold = Color(0xFFFFD700);

  bool notifications = true;
  bool transactionAlerts = true;
  bool biometricLogin = false;
  bool darkMode = false;
  bool isLoading = true;

  String selectedLanguage = 'English';

  bool get isDark => AppSettings.instance.isDarkMode;

  Color get pageColor =>
      isDark ? const Color(0xFF09162D) : const Color(0xFFF4F6FA);

  Color get cardColor => isDark ? const Color(0xFF102951) : Colors.white;

  Color get textColor => isDark ? Colors.white : const Color(0xFF172B4D);

  Color get secondaryTextColor =>
      isDark ? Colors.white60 : Colors.blueGrey.shade600;

  Color get dividerColor => isDark ? Colors.white12 : Colors.grey.shade200;

  @override
  void initState() {
    super.initState();
    loadSettings();
  }

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      notifications = prefs.getBool('setting_notifications') ?? true;

      transactionAlerts = prefs.getBool('setting_transaction_alerts') ?? true;

      biometricLogin = prefs.getBool('setting_biometric_login') ?? false;

      darkMode = AppSettings.instance.isDarkMode;

      selectedLanguage = prefs.getString('setting_language') ?? 'English';

      isLoading = false;
    });
  }

  Future<void> saveBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<void> saveLanguage(String language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('setting_language', language);

    if (!mounted) return;

    setState(() {
      selectedLanguage = language;
    });

    showMessage('$language selected.');
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: navy,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void openChangePassword() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ChangePasswordPage()),
    );
  }

  void openChangePin() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ChangePinPage()),
    );
  }

  void chooseLanguage() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, updateDialog) {
            return AlertDialog(
              backgroundColor: cardColor,
              title: Text(
                'Choose Language',
                style: TextStyle(color: textColor),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: ['English', 'Amharic', 'Afaan Oromo'].map((language) {
                  return RadioListTile<String>(
                    value: language,
                    groupValue: selectedLanguage,
                    activeColor: gold,
                    title: Text(language, style: TextStyle(color: textColor)),
                    onChanged: (value) {
                      if (value == null) return;

                      updateDialog(() {});
                      Navigator.pop(dialogContext);
                      saveLanguage(value);
                    },
                  );
                }).toList(),
              ),
            );
          },
        );
      },
    );
  }

  void showLogoutConfirmation() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cardColor,
          title: Text('Logout', style: TextStyle(color: textColor)),
          content: Text(
            'Are you sure you want to log out of MyBank?',
            style: TextStyle(color: secondaryTextColor),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: navy,
                foregroundColor: gold,
              ),
              onPressed: () async {
                Navigator.pop(dialogContext);

                await AuthService.logout();

                if (!mounted) return;

                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                  (route) => false,
                );
              },
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 25, bottom: 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: const TextStyle(
            color: gold,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget settingSwitch({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      activeThumbColor: gold,
      activeTrackColor: Colors.amber.withValues(alpha: 0.35),
      inactiveThumbColor: isDark ? Colors.white70 : Colors.blueGrey,
      inactiveTrackColor: isDark ? Colors.white24 : Colors.grey.shade300,
      secondary: const Icon(Icons.settings, color: gold),
      title: Text(
        title,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: secondaryTextColor, fontSize: 12),
      ),
    );
  }

  Widget settingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: iconColor ?? gold),
      title: Text(
        title,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: secondaryTextColor, fontSize: 12),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        color: secondaryTextColor,
        size: 15,
      ),
    );
  }

  Widget settingCard(Widget child) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: isDark ? Colors.white10 : Colors.grey.shade200,
        ),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: child,
    );
  }

  Widget settingDivider() {
    return Divider(color: dividerColor, height: 1, indent: 15, endIndent: 15);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageColor,
      appBar: AppBar(
        backgroundColor: pageColor,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: gold),
        title: Text(
          'Settings',
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: isLoading
            ? const Center(child: CircularProgressIndicator(color: gold))
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Column(
                  children: [
                    // HEADER
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF183B70), Color(0xFF102951)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: gold),
                      ),
                      child: const Row(
                        children: [
                          CircleAvatar(
                            radius: 27,
                            backgroundColor: navy,
                            child: Icon(Icons.settings, color: gold, size: 30),
                          ),
                          SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'App Preferences',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 17,
                                  ),
                                ),
                                SizedBox(height: 5),
                                Text(
                                  'Customize your MyBank experience',
                                  style: TextStyle(
                                    color: Colors.white60,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // NOTIFICATIONS
                    sectionTitle('Notifications'),
                    settingCard(
                      Column(
                        children: [
                          settingSwitch(
                            icon: Icons.notifications_active_outlined,
                            title: 'Push Notifications',
                            subtitle: 'Receive app notifications',
                            value: notifications,
                            onChanged: (value) {
                              setState(() => notifications = value);
                              saveBool('setting_notifications', value);
                            },
                          ),
                          settingDivider(),
                          settingSwitch(
                            icon: Icons.receipt_long,
                            title: 'Transaction Alerts',
                            subtitle: 'Get notified about transactions',
                            value: transactionAlerts,
                            onChanged: (value) {
                              setState(() => transactionAlerts = value);
                              saveBool('setting_transaction_alerts', value);
                            },
                          ),
                        ],
                      ),
                    ),

                    // SECURITY
                    sectionTitle('Security'),
                    settingCard(
                      Column(
                        children: [
                          settingSwitch(
                            icon: Icons.fingerprint,
                            title: 'Biometric Login',
                            subtitle: 'Use fingerprint or face authentication',
                            value: biometricLogin,
                            onChanged: (value) {
                              setState(() => biometricLogin = value);
                              saveBool('setting_biometric_login', value);
                            },
                          ),
                          settingDivider(),
                          settingTile(
                            icon: Icons.lock_outline,
                            title: 'Change Password',
                            subtitle: 'Update your account password',
                            onTap: openChangePassword,
                          ),
                          settingDivider(),
                          settingTile(
                            icon: Icons.pin,
                            title: 'Change PIN',
                            subtitle: 'Update your transaction PIN',
                            onTap: openChangePin,
                          ),
                        ],
                      ),
                    ),

                    // APPEARANCE
                    sectionTitle('Appearance'),
                    settingCard(
                      settingSwitch(
                        icon: Icons.dark_mode_outlined,
                        title: 'Dark Mode',
                        subtitle: 'Use dark appearance',
                        value: darkMode,
                        onChanged: (value) async {
                          setState(() => darkMode = value);

                          await AppSettings.instance.setDarkMode(value);

                          if (!mounted) return;

                          showMessage(
                            value
                                ? 'Dark Mode enabled.'
                                : 'Light Mode enabled.',
                          );
                        },
                      ),
                    ),

                    // LANGUAGE
                    sectionTitle('Language & Region'),
                    settingCard(
                      settingTile(
                        icon: Icons.language,
                        title: 'Language',
                        subtitle: selectedLanguage,
                        onTap: chooseLanguage,
                      ),
                    ),

                    // SUPPORT
                    sectionTitle('Support'),
                    settingCard(
                      Column(
                        children: [
                          settingTile(
                            icon: Icons.help_outline,
                            title: 'Help Center',
                            subtitle: 'Find answers to your questions',
                            onTap: () {
                              showMessage('Help Center coming soon.');
                            },
                          ),
                          settingDivider(),
                          settingTile(
                            icon: Icons.info_outline,
                            title: 'About MyBank',
                            subtitle: 'App version 1.0.0',
                            onTap: () {
                              showAboutDialog(
                                context: context,
                                applicationName: 'MyBank',
                                applicationVersion: '1.0.0',
                                applicationLegalese: '© 2026 MyBank',
                              );
                            },
                          ),
                          settingDivider(),
                          settingTile(
                            icon: Icons.privacy_tip_outlined,
                            title: 'Privacy Policy',
                            subtitle: 'Read our privacy information',
                            onTap: () {
                              showMessage('Privacy Policy coming soon.');
                            },
                          ),
                        ],
                      ),
                    ),

                    // ACCOUNT
                    sectionTitle('Account'),
                    settingCard(
                      settingTile(
                        icon: Icons.logout,
                        title: 'Logout',
                        subtitle: 'Sign out of your MyBank account',
                        iconColor: Colors.redAccent,
                        onTap: showLogoutConfirmation,
                      ),
                    ),

                    const SizedBox(height: 25),

                    Text(
                      'MyBank © 2026',
                      style: TextStyle(color: secondaryTextColor, fontSize: 12),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
      ),
    );
  }
}
