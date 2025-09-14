// ignore_for_file: deprecated_member_use

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_run/pages/reminders_page.dart';
import 'package:go_run/pages/voice_coach_selection_page.dart';
import 'package:go_run/pages/donation_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';

class SettingsPage extends StatefulWidget {
  final bool isDarkMode;

  const SettingsPage({super.key, required this.isDarkMode});

  @override
  SettingsPageState createState() => SettingsPageState();
}

class SettingsPageState extends State<SettingsPage> {
  bool voiceBroadcast = false;
  bool vibrationAlert = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      voiceBroadcast = prefs.getBool('voiceBroadcast') ?? true;
      vibrationAlert = prefs.getBool('vibrationAlert') ?? true;
    });
  }

  Future<void> _saveSettings(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
    setState(() {
      if (key == 'vibrationAlert') {
        vibrationAlert = value;
      } else if (key == 'voiceBroadcast') {
        voiceBroadcast = value;
      }
    });
  }

  Widget _buildVibrationTile(BuildContext context) {
    return _buildSettingTile(
      context,
      title: 'Vibration Alerts',
      subtitle: vibrationAlert
          ? 'Vibration alerts are enabled'
          : 'Vibration alerts are disabled',
      value: vibrationAlert,
      onChanged: (value) async {
        await _saveSettings('vibrationAlert', value);
        // Provide immediate feedback if enabling
        if (value) {
          try {
            if (await Vibration.hasVibrator()) {
              Vibration.vibrate(duration: 100);
            }
          } catch (e) {
            if (kDebugMode) {
              debugPrint("Vibration test failed: $e");
            }
          }
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final textColor = widget.isDarkMode ? Colors.white : Colors.grey[900]!;
    final backgroundColor = widget.isDarkMode ? Colors.black : Colors.white;

    return Theme(
      data: widget.isDarkMode ? ThemeData.dark() : ThemeData.light(),
      child: Scaffold(
        backgroundColor: backgroundColor,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.all(screenWidth * 0.04),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.arrow_back_ios_rounded,
                        color: textColor,
                        size: screenWidth * 0.05,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text(
                      'Settings',
                      style: TextStyle(
                        fontSize: screenWidth * 0.05,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(width: 48), // Placeholder for symmetry
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
                  children: [
                    _buildSettingTile(
                      context,
                      title: 'Voice Broadcast',
                      subtitle:
                          'Enable voice coach for countdown and workout updates.',
                      value: voiceBroadcast,
                      onChanged: (value) =>
                          _saveSettings('voiceBroadcast', value),
                    ),
                    if (voiceBroadcast)
                      _buildSettingTile(
                        context,
                        title: 'Voice Coach Settings',
                        subtitle:
                            'Customize your voice coach\'s pitch, speed, and volume.',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => VoiceCoachSettingsPage(
                              isDarkMode: widget.isDarkMode,
                            ),
                          ),
                        ),
                      ),
                    _buildVibrationTile(context),
                    _buildSettingTile(
                      context,
                      title: 'Set Reminders',
                      subtitle: 'Set reminders for routine schedule workouts.',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                RemindersPage(isDarkMode: widget.isDarkMode),
                          ),
                        );
                      },
                    ),
                    _buildSettingTile(
                      context,
                      title: 'Donate to Support Development',
                      subtitle:
                          'Help keep the app running and support development.',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                DonationPage(isDarkMode: widget.isDarkMode),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingTile(
    BuildContext context, {
    required String title,
    String? subtitle,
    bool? value,
    ValueChanged<bool>? onChanged,
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final textColor = widget.isDarkMode ? Colors.white : Colors.grey[900]!;
    final tileBackgroundColor = widget.isDarkMode
        ? Colors.grey[800]!.withOpacity(0.6)
        : Colors.white.withOpacity(0.9);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4.0),
      decoration: BoxDecoration(
        color: tileBackgroundColor,
        borderRadius: BorderRadius.circular(12.0),
        boxShadow: [
          BoxShadow(
            color: textColor.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(
          vertical: 8.0,
          horizontal: screenWidth * 0.04,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: screenWidth * 0.045,
            color: textColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: subtitle != null
            ? Text(
                subtitle,
                style: TextStyle(
                  fontSize: screenWidth * 0.035,
                  color: widget.isDarkMode
                      ? Colors.grey[400]
                      : Colors.grey[600],
                ),
              )
            : null,
        trailing:
            trailing ??
            (value != null
                ? Switch(
                    value: value,
                    onChanged: onChanged,
                    activeColor: Colors.orange[700],
                  )
                : Icon(
                    Icons.chevron_right,
                    color: widget.isDarkMode ? Colors.grey[400] : Colors.grey,
                  )),
        onTap: onTap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
      ),
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}
