import 'package:flutter/material.dart';
import 'package:go_run/pages/workout_page.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CountdownPage extends StatefulWidget {
  final AnimationController controller;
  final VoidCallback onComplete;
  final double distance;
  final double duration;
  final double calories;
  final double targetMinSpeed;
  final double targetMaxSpeed;
  final bool isDarkMode;

  const CountdownPage({
    super.key,
    required this.controller,
    required this.onComplete,
    required this.distance,
    required this.duration,
    required this.calories,
    required this.targetMinSpeed,
    required this.targetMaxSpeed,
    required this.isDarkMode,
  });

  @override
  CountdownPageState createState() => CountdownPageState();
}

class CountdownPageState extends State<CountdownPage>
    with TickerProviderStateMixin {
  late Animation<double> _scaleAnimation;
  late AnimationController _countdownController;
  int _countdownValue = 3;
  late FlutterTts _flutterTts;
  bool _isVoiceEnabled = false;
  double _voicePitch = 1.0;
  double _voiceSpeechRate = 0.5;
  double _voiceVolume = 1.0;
  String _voiceCoachName = 'Coach';

  @override
  void initState() {
    super.initState();
    _flutterTts = FlutterTts();
    _loadVoiceSettings();
    _countdownController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000), // 1 second per number
    );

    _scaleAnimation = Tween<double>(begin: 2.0, end: 0.5).animate(
      CurvedAnimation(parent: _countdownController, curve: Curves.easeInOut),
    );

    _startCountdown();
  }

  Future<void> _loadVoiceSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _isVoiceEnabled = prefs.getBool('voiceBroadcast') ?? false;
        _voicePitch = prefs.getDouble('voicePitch') ?? 1.0;
        _voiceSpeechRate = prefs.getDouble('voiceSpeechRate') ?? 0.5;
        _voiceVolume = prefs.getDouble('voiceVolume') ?? 1.0;
        _voiceCoachName = prefs.getString('voiceCoachName') ?? 'Coach';
      });
    }
    await _configureTts();
  }

  Future<void> _configureTts() async {
    try {
      await _flutterTts.setLanguage('en-US');
      await _flutterTts.setPitch(_voicePitch);
      await _flutterTts.setSpeechRate(_voiceSpeechRate);
      await _flutterTts.setVolume(_voiceVolume);
    } catch (e) {
      // Fallback to default settings
      await _flutterTts.setLanguage('en-US');
      await _flutterTts.setPitch(1.0);
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(1.0);
    }
    _flutterTts.setCompletionHandler(() {
      // Handle TTS completion if needed
    });
  }

  void _statusListener(AnimationStatus status) async {
    if (status == AnimationStatus.completed) {
      if (_countdownValue > 1) {
        if (_isVoiceEnabled) {
          await _flutterTts.speak(_countdownValue.toString());
          await _flutterTts.awaitSpeakCompletion(true);
        }
        if (mounted) {
          setState(() {
            _countdownValue--;
          });
        }
        _countdownController.reset();
        _countdownController.forward();
      } else {
        if (_isVoiceEnabled) {
          await _flutterTts.speak('One');
          await _flutterTts.awaitSpeakCompletion(true);
          await _flutterTts.speak(
            'Go! Go! Go! And make your life better with $_voiceCoachName!',
          );
          await _flutterTts.awaitSpeakCompletion(true);
        }
        if (mounted) {
          widget.onComplete();
          await _flutterTts.stop();
          Navigator.pushReplacement(
            // ignore: use_build_context_synchronously
            context,
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) =>
                  WorkoutPage(
                    distance: widget.distance,
                    duration: widget.duration,
                    calories: widget.calories,
                    targetMinSpeed: widget.targetMinSpeed,
                    targetMaxSpeed: widget.targetMaxSpeed,
                    isDarkMode: widget.isDarkMode,
                  ),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    return FadeTransition(opacity: animation, child: child);
                  },
              transitionDuration: const Duration(milliseconds: 500),
            ),
          );
        }
      }
    }
  }

  void _startCountdown() {
    _countdownController.addStatusListener(_statusListener);
    if (_isVoiceEnabled) {
      _flutterTts.speak(_countdownValue.toString());
    }
    _countdownController.forward();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final backgroundColor = widget.isDarkMode ? Colors.black : Colors.white;
    final textColor = widget.isDarkMode ? Colors.black : Colors.white;

    // ignore: deprecated_member_use
    return WillPopScope(
      onWillPop: () async {
        _countdownController.stop();
        await _flutterTts.stop();
        return true; // Allow back navigation
      },
      child: Theme(
        data: widget.isDarkMode ? ThemeData.dark() : ThemeData.light(),
        child: Scaffold(
          backgroundColor: backgroundColor,
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.fromARGB(255, 255, 113, 11),
                  Color.fromARGB(255, 255, 130, 12),
                ],
              ),
            ),
            child: Center(
              child: AnimatedBuilder(
                animation: _scaleAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Text(
                      _countdownValue.toString(),
                      style: TextStyle(
                        fontSize: screenWidth * 1.0,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _countdownController.removeStatusListener(_statusListener);
    _countdownController.stop();
    _countdownController.dispose();
    _flutterTts.stop();
    super.dispose();
  }
}
