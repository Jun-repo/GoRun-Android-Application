// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class VoiceCoachSettingsPage extends StatefulWidget {
  final bool isDarkMode;

  const VoiceCoachSettingsPage({super.key, required this.isDarkMode});

  @override
  VoiceCoachSettingsPageState createState() => VoiceCoachSettingsPageState();
}

class VoiceCoachSettingsPageState extends State<VoiceCoachSettingsPage> {
  double _pitch = 1.0;
  double _speechRate = 0.5;
  double _volume = 1.0;
  String _coachName = 'Coach';
  late FlutterTts _flutterTts;
  final TextEditingController _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _flutterTts = FlutterTts();
    _loadSettings();
    _configureTts();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _pitch = prefs.getDouble('voicePitch') ?? 1.0;
      _speechRate = prefs.getDouble('voiceSpeechRate') ?? 0.5;
      _volume = prefs.getDouble('voiceVolume') ?? 1.0;
      _coachName = prefs.getString('voiceCoachName') ?? 'Coach';
      _nameController.text = _coachName;
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('voicePitch', _pitch);
    await prefs.setDouble('voiceSpeechRate', _speechRate);
    await prefs.setDouble('voiceVolume', _volume);
    await prefs.setString(
      'voiceCoachName',
      _coachName.isNotEmpty ? _coachName : 'Coach',
    );
    await _configureTts(); // Update TTS with new settings
  }

  Future<void> _configureTts() async {
    try {
      await _flutterTts.setLanguage('en-US');
      await _flutterTts.setPitch(_pitch);
      await _flutterTts.setSpeechRate(_speechRate);
      await _flutterTts.setVolume(_volume);
    } catch (e) {
      // Fallback to default settings
      await _flutterTts.setLanguage('en-US');
      await _flutterTts.setPitch(1.0);
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(1.0);
    }
  }

  Future<void> _testVoice() async {
    await _flutterTts.stop();
    final name = _coachName.isNotEmpty ? _coachName : 'Coach';
    await _flutterTts.speak('Hi! I\'m $name, your Personalized Voice Coach.');
    await _flutterTts.awaitSpeakCompletion(true);
  }

  @override
  void dispose() {
    _flutterTts.stop();
    _nameController.dispose();
    super.dispose();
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
                      'Voice Coach',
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
                    _buildTextFieldTile(
                      context,
                      title: 'Coach Name',
                      subtitle: 'Enter a name for your voice coach.',
                      controller: _nameController,
                      onChanged: (value) {
                        setState(() {
                          _coachName = value;
                        });
                        _saveSettings();
                      },
                    ),
                    // Change the slider tiles to friendly labels
                    _buildSliderTile(
                      context,
                      title: 'Voice Tone',
                      subtitle: 'Make my voice higher or deeper.',
                      value: _pitch,
                      min: 0.5,
                      max: 2.0,
                      divisions: 15,
                      onChanged: (value) {
                        setState(() {
                          _pitch = value;
                        });
                        _saveSettings();
                      },
                    ),
                    _buildSliderTile(
                      context,
                      title: 'Talking Speed',
                      subtitle: 'Make me talk faster or slower.',
                      value: _speechRate,
                      min: 0.1,
                      max: 1.0,
                      divisions: 9,
                      onChanged: (value) {
                        setState(() {
                          _speechRate = value;
                        });
                        _saveSettings();
                      },
                    ),
                    _buildSliderTile(
                      context,
                      title: 'Loudness',
                      subtitle: 'Make me louder or softer.',
                      value: _volume,
                      min: 0.0,
                      max: 1.0,
                      divisions: 10,
                      onChanged: (value) {
                        setState(() {
                          _volume = value;
                        });
                        _saveSettings();
                      },
                    ),

                    Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: screenWidth * 0.04,
                      ),
                      child: Center(
                        child: ElevatedButton(
                          onPressed: _testVoice,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange[700],
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(
                              horizontal: screenWidth * 0.08,
                              vertical: screenWidth * 0.04,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.0),
                            ),
                          ),
                          child: Text(
                            'Test Voice',
                            style: TextStyle(
                              fontSize: screenWidth * 0.045,
                              fontWeight: FontWeight.w500,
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
        ),
      ),
    );
  }

  Widget _buildTextFieldTile(
    BuildContext context, {
    required String title,
    String? subtitle,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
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
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: 8.0,
          horizontal: screenWidth * 0.04,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: screenWidth * 0.045,
                color: textColor,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (subtitle != null)
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: screenWidth * 0.035,
                  color: widget.isDarkMode
                      ? Colors.grey[400]
                      : Colors.grey[600],
                ),
              ),
            SizedBox(height: screenWidth * 0.02),
            TextField(
              controller: controller,
              onChanged: onChanged,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                  borderSide: BorderSide(color: Colors.grey[400]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                  borderSide: BorderSide(color: Colors.grey[400]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                  borderSide: BorderSide(color: Colors.orange[700]!, width: 2),
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.04,
                  vertical: screenWidth * 0.02,
                ),
              ),
              style: TextStyle(fontSize: screenWidth * 0.04, color: textColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSliderTile(
    BuildContext context, {
    required String title,
    String? subtitle,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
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
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: 8.0,
          horizontal: screenWidth * 0.04,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: screenWidth * 0.045,
                color: textColor,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (subtitle != null)
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: screenWidth * 0.035,
                  color: widget.isDarkMode
                      ? Colors.grey[400]
                      : Colors.grey[600],
                ),
              ),
            Row(
              children: [
                Expanded(
                  child: Slider(
                    value: value,
                    min: min,
                    max: max,
                    divisions: divisions,
                    activeColor: Colors.orange[700],
                    inactiveColor: widget.isDarkMode
                        ? Colors.grey[600]
                        : Colors.grey[300],
                    onChanged: onChanged,
                  ),
                ),
                Text(
                  value.toStringAsFixed(1),
                  style: TextStyle(
                    fontSize: screenWidth * 0.04,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
