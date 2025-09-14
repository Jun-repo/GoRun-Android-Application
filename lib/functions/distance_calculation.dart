// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';

class DistanceCalculation {
  Position? _lastPosition;
  double _totalDistance = 0.0;
  StreamSubscription<Position>? _positionStream;
  final StreamController<bool> _permissionStatusController =
      StreamController<bool>.broadcast();
  // Vibration
  bool _vibrationAlert = true;
  bool _isVoiceEnabled = true;
  // Kalman filter parameters
  final double _processNoise = 0.01;
  final double _measurementNoise = 10.0;
  double _errorCovariance = 1.0;
  double _kalmanGain = 0.0;
  Position? _filteredPosition;
  static const double _kmhToMs = 0.277778;

  // Thresholds for filtering
  static const double _minDistanceThreshold = 3.0;
  static const double _minSpeedThreshold = 0.5;
  static const int _minTimeInterval = 500;

  // Coach voice parameters
  final FlutterTts _tts = FlutterTts();
  DateTime? _lastVoicePrompt;
  DateTime? _lastSpeedFeedbackTime;
  static const int _voiceCooldown = 30000;
  static const double _minTargetSpeed = 2.5;
  static const double _maxTargetSpeed = 3.5;
  bool _isCoolDownPhase = false;
  int _coolDownPromptCount = 0;
  Timer? _coolDownTimer;
  double _voicePitch = 1.0;
  double _voiceSpeechRate = 0.5;
  double _voiceVolume = 1.0;
  String _voiceCoachName = 'Coach';

  // Stationary detection
  static const int _stationaryTimeout = 30000;
  DateTime? _lastMovingTime;
  bool _isStationary = false;
  bool get isStationary => _isStationary;

  // Goal parameters
  final double goalDistance;
  final Duration timeGoal;
  int _stepCount = 0;
  double get cadence {
    if (_lastMovingTime == null || _totalDistance == 0) return 0.0;
    final timeDiff = DateTime.now().difference(_lastMovingTime!).inSeconds;
    if (timeDiff == 0) return 0.0;
    return (_stepCount / (timeDiff / 60.0)).clamp(0, 200);
  }

  // Retry logic
  static const int _maxRetryAttempts = 3;
  int _retryAttempts = 0;
  Timer? _retryTimer;

  // Duration and progress tracking
  DateTime? _startTime;
  double _lastReportedDistance = 0.0;
  double _lastReportedCalories = 0.0;

  Stream<bool> get permissionStatusStream => _permissionStatusController.stream;
  bool get isTracking => _positionStream != null;
  double get currentDistance => _totalDistance;
  Position? get lastPosition => _filteredPosition ?? _lastPosition;

  DistanceCalculation({required this.goalDistance, required this.timeGoal}) {
    checkPermission();
    _initTts();
    _checkVibrationSettings();
  }

  Future<void> _initTts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isVoiceEnabled = prefs.getBool('voiceBroadcast') ?? true;
      _voicePitch = prefs.getDouble('voicePitch') ?? 1.0;
      _voiceSpeechRate = prefs.getDouble('voiceSpeechRate') ?? 0.5;
      _voiceVolume = prefs.getDouble('voiceVolume') ?? 1.0;
      _voiceCoachName = prefs.getString('voiceCoachName') ?? 'Coach';

      await _tts.setLanguage("en-US");
      await _tts.setSpeechRate(_voiceSpeechRate);
      await _tts.setVolume(_voiceVolume);
      await _tts.setPitch(_voicePitch);
      _tts.setErrorHandler((msg) {
        if (kDebugMode) {
          debugPrint("TTS error: $msg");
        }
      });
      if (kDebugMode) {
        debugPrint(
          "TTS initialized with coach: $_voiceCoachName, pitch: $_voicePitch, rate: $_voiceSpeechRate, volume: $_voiceVolume",
        );
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint("TTS initialization failed: $e");
      }
      // Fallback to default settings
      await _tts.setLanguage("en-US");
      await _tts.setSpeechRate(0.5);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
    }
  }

  Future<void> _stopTts() async {
    try {
      await _tts.awaitSpeakCompletion(true);
      await _tts.stop();
      if (kDebugMode) {
        debugPrint("TTS stopped");
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint("Error stopping TTS: $e");
      }
    }
  }

  Future<bool> checkPermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      _permissionStatusController.add(false);
      if (kDebugMode) {
        debugPrint("Location services disabled");
      }
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _permissionStatusController.add(false);
        if (kDebugMode) {
          debugPrint("Location permission denied");
        }
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      _permissionStatusController.add(false);
      if (kDebugMode) {
        debugPrint("Location permission denied forever");
      }
      return false;
    }

    _permissionStatusController.add(true);
    if (kDebugMode) {
      debugPrint("Location permission granted");
    }
    return true;
  }

  Position _applyKalmanFilter(Position newPosition) {
    if (_filteredPosition == null) {
      _filteredPosition = newPosition;
      return newPosition;
    }

    _errorCovariance += _processNoise;
    _kalmanGain = _errorCovariance / (_errorCovariance + _measurementNoise);
    _errorCovariance = (1 - _kalmanGain) * _errorCovariance;

    final filteredLat =
        _filteredPosition!.latitude +
        _kalmanGain * (newPosition.latitude - _filteredPosition!.latitude);
    final filteredLon =
        _filteredPosition!.longitude +
        _kalmanGain * (newPosition.longitude - _filteredPosition!.longitude);
    final filteredAlt =
        _filteredPosition!.altitude +
        _kalmanGain * (newPosition.altitude - _filteredPosition!.altitude);

    return Position(
      latitude: filteredLat,
      longitude: filteredLon,
      altitude: filteredAlt,
      accuracy: newPosition.accuracy,
      heading: newPosition.heading,
      speed: newPosition.speed,
      speedAccuracy: newPosition.speedAccuracy,
      timestamp: newPosition.timestamp,
      altitudeAccuracy: newPosition.altitudeAccuracy,
      headingAccuracy: newPosition.headingAccuracy,
    );
  }

  Future<void> speak(String message, {bool bypassCooldown = false}) async {
    if (!_isVoiceEnabled) return; // Respect voiceBroadcast setting

    final now = DateTime.now();
    if (bypassCooldown ||
        _lastVoicePrompt == null ||
        now.difference(_lastVoicePrompt!).inMilliseconds >= _voiceCooldown) {
      try {
        await _tts.awaitSpeakCompletion(true);
        final personalizedMessage = _voiceCoachName.isNotEmpty
            ? message
            : message;
        await _tts.speak(personalizedMessage);
        _lastVoicePrompt = now;
        if (kDebugMode) {
          debugPrint("Coach $_voiceCoachName: $personalizedMessage");
        }
      } catch (e) {
        if (kDebugMode) {
          debugPrint("TTS error: $e");
        }
      }
    } else {
      if (kDebugMode) {
        debugPrint("Coach voice skipped due to cooldown: $message");
      }
    }
  }

  void _provideSpeedFeedback(double speedMetersPerSecond) {
    if (_isStationary || _isCoolDownPhase) return;

    final now = DateTime.now();
    if (_lastSpeedFeedbackTime != null &&
        now.difference(_lastSpeedFeedbackTime!).inSeconds < 30) {
      return;
    }

    // Convert target speeds to m/s for comparison
    final minSpeedMs = _minTargetSpeed * _kmhToMs; // km/h to m/s
    final maxSpeedMs = _maxTargetSpeed * _kmhToMs;

    if (speedMetersPerSecond < minSpeedMs * 0.8) {
      speak("You're going too slow. Pick up the pace to reach your goal!");
    } else if (speedMetersPerSecond < minSpeedMs) {
      speak("Slightly increase your speed to stay on target");
    } else if (speedMetersPerSecond > maxSpeedMs * 1.2) {
      speak("You're pushing too hard. Slow down to conserve energy");
    } else if (speedMetersPerSecond > maxSpeedMs) {
      speak("Good effort! Ease back slightly to your target pace");
    } else {
      final encouragements = [
        "Perfect pace! Maintain this rhythm",
        "Excellent speed! You're right on target",
        "Great job! This is your ideal running pace",
      ];
      speak(encouragements[DateTime.now().second % 3]);
    }

    _lastSpeedFeedbackTime = now;
  }

  void _provideDurationFeedback() {
    if (_startTime == null || _isStationary || _isCoolDownPhase) return;

    final elapsed = DateTime.now().difference(_startTime!);
    final halfTime = timeGoal.inMilliseconds ~/ 2;
    final fullTime = timeGoal.inMilliseconds;

    if (elapsed.inMilliseconds >= halfTime && _lastVoicePrompt == null) {
      speak("You’re at halftime! Keep it up!");
    }
    if (elapsed.inMilliseconds >= fullTime) {
      speak("Time’s up! Great job!");
    }
  }

  void _provideDistanceFeedback() {
    if (_isStationary || _isCoolDownPhase) return;

    const distanceThreshold = 1.0; // Announce every 1 km
    if (_totalDistance >= _lastReportedDistance + distanceThreshold) {
      final distanceKm = _totalDistance.toStringAsFixed(1);
      speak("You’ve reached $distanceKm kilometers!");
      _lastReportedDistance =
          (_totalDistance ~/ distanceThreshold) * distanceThreshold;
    }

    final distanceProgress = _totalDistance / goalDistance;
    if (distanceProgress >= 0.25 &&
        _lastReportedDistance < 0.25 * goalDistance) {
      speak("25% of your $goalDistance km goal achieved!");
      _lastReportedDistance = 0.25 * goalDistance;
    } else if (distanceProgress >= 0.5 &&
        _lastReportedDistance < 0.5 * goalDistance) {
      speak("Halfway to your $goalDistance km goal!");
      _lastReportedDistance = 0.5 * goalDistance;
    } else if (distanceProgress >= 0.75 &&
        _lastReportedDistance < 0.75 * goalDistance) {
      speak("75% of your $goalDistance km goal achieved!");
      _lastReportedDistance = 0.75 * goalDistance;
    }
  }

  void _provideCaloriesFeedback() {
    if (_isStationary || _isCoolDownPhase) return;

    const calorieThreshold = 50.0; // Announce every 50 kcal
    final currentCalories = _totalDistance * 60.0;
    if (currentCalories >= _lastReportedCalories + calorieThreshold) {
      final calories = currentCalories.toStringAsFixed(0);
      speak("You’ve burned $calories calories!");
      _lastReportedCalories =
          (currentCalories ~/ calorieThreshold) * calorieThreshold;
    }

    final totalCaloriesGoal = goalDistance * 60.0;
    final calorieProgress = currentCalories / totalCaloriesGoal;
    if (calorieProgress >= 0.25 &&
        _lastReportedCalories < 0.25 * totalCaloriesGoal) {
      speak("25% of your calorie goal achieved!");
      _lastReportedCalories = 0.25 * totalCaloriesGoal;
    } else if (calorieProgress >= 0.5 &&
        _lastReportedCalories < 0.5 * totalCaloriesGoal) {
      speak("50% of your calorie goal achieved!");
      _lastReportedCalories = 0.5 * totalCaloriesGoal;
    } else if (calorieProgress >= 0.75 &&
        _lastReportedCalories < 0.75 * totalCaloriesGoal) {
      speak("75% of your calorie goal achieved!");
      _lastReportedCalories = 0.75 * totalCaloriesGoal;
    }
  }

  void _startCoolDownPrompts() {
    _isCoolDownPhase = true;
    _coolDownPromptCount = 0;

    _coolDownTimer?.cancel();
    _coolDownTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (_coolDownPromptCount < 3) {
        speak(
          "Time to cool down. Reduce your pace gradually.",
          bypassCooldown: true,
        );
        _vibrate([300, 300, 300]);
        _coolDownPromptCount++;
      }
      if (_coolDownPromptCount >= 3) {
        timer.cancel();
        _isCoolDownPhase = false;
        _coolDownTimer = null;
      }
    });
  }

  void _scheduleRetry() {
    if (_retryAttempts >= _maxRetryAttempts) {
      if (kDebugMode) {
        debugPrint("Max retry attempts reached. Stopping tracking.");
      }
      stopTracking();
      return;
    }

    _retryTimer?.cancel();
    _retryTimer = Timer(const Duration(seconds: 5), () async {
      if (kDebugMode) {
        debugPrint(
          "Retrying to start position stream (attempt ${_retryAttempts + 1})",
        );
      }
      _retryAttempts++;
      await startTracking();
    });
  }

  void _handleStationaryVibration() async {
    final prefs = await SharedPreferences.getInstance();
    final vibrationEnabled = prefs.getBool('vibrationAlert') ?? true;

    if (vibrationEnabled) {
      Vibration.vibrate(pattern: [500, 1000, 500, 1000]);
    }
  }

  void _handleGoalCompleteVibration() async {
    final prefs = await SharedPreferences.getInstance();
    final vibrationEnabled = prefs.getBool('vibrationAlert') ?? true;

    if (vibrationEnabled) {
      Vibration.vibrate(pattern: [200, 200, 200, 200, 500]);
    }
  }

  bool get vibrationEnabled {
    return _vibrationAlert;
  }

  Future<void> _checkVibrationSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _vibrationAlert = prefs.getBool('vibrationAlert') ?? true;
  }

  Future<void> _vibrate(List<int> pattern) async {
    if (!_vibrationAlert) return;

    try {
      if (await Vibration.hasVibrator()) {
        await Vibration.vibrate(pattern: pattern);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint("Vibration error: $e");
      }
    }
  }

  Future<bool> startTracking() async {
    bool granted = await checkPermission();
    if (!granted) {
      if (kDebugMode) {
        debugPrint("Permission not granted, cannot start tracking");
      }
      return false;
    }

    await _positionStream?.cancel();
    _positionStream = null;
    _retryTimer?.cancel();
    _retryTimer = null;
    _coolDownTimer?.cancel();
    _coolDownTimer = null;

    _lastPosition = null;
    _filteredPosition = null;
    _errorCovariance = 1.0;
    _lastVoicePrompt = null;
    _lastMovingTime = null;
    _isStationary = false;
    _retryAttempts = 0;
    _stepCount = 0;
    _isCoolDownPhase = false;
    _coolDownPromptCount = 0;
    _totalDistance = 0.0;
    _startTime = DateTime.now();
    _lastReportedDistance = 0.0;
    _lastReportedCalories = 0.0;

    await speak("Ready to run! Start at your own pace.", bypassCooldown: true);

    try {
      _positionStream =
          Geolocator.getPositionStream(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.bestForNavigation,
              distanceFilter: 0,
            ),
          ).listen(
            (Position position) {
              _retryAttempts = 0;
              if (position.accuracy > 20.0) {
                if (kDebugMode) {
                  debugPrint(
                    "Skipping position with poor accuracy: ${position.accuracy}m",
                  );
                }
                return;
              }

              final filteredPosition = _applyKalmanFilter(position);
              _filteredPosition = filteredPosition;

              if (_lastPosition == null) {
                _lastPosition = filteredPosition;
                _lastMovingTime = position.timestamp;
                return;
              }

              final timeDiff = position.timestamp
                  .difference(_lastPosition!.timestamp)
                  .inMilliseconds;
              if (timeDiff < _minTimeInterval) return;

              double distanceInMeters = Geolocator.distanceBetween(
                _lastPosition!.latitude,
                _lastPosition!.longitude,
                filteredPosition.latitude,
                filteredPosition.longitude,
              );

              double speed = position.speed > 0
                  ? position.speed
                  : (distanceInMeters / (timeDiff / 1000.0));

              if (speed < _minSpeedThreshold) {
                if (_lastMovingTime == null) {
                  _lastMovingTime = position.timestamp;
                } else if (position.timestamp
                        .difference(_lastMovingTime!)
                        .inMilliseconds >=
                    _stationaryTimeout) {
                  _isStationary = true;
                  if (!_isCoolDownPhase) {
                    speak("Start running! Your timer is counting down.");
                    _handleStationaryVibration();
                  }
                }
              } else {
                _lastMovingTime = position.timestamp;
                _isStationary = false;
                _stepCount += (distanceInMeters / 0.75).round();
              }

              _provideSpeedFeedback(speed);
              _provideDurationFeedback();
              _provideDistanceFeedback();
              _provideCaloriesFeedback();

              if (distanceInMeters >= _minDistanceThreshold &&
                  speed >= _minSpeedThreshold) {
                _totalDistance += distanceInMeters / 1000.0;
                _lastPosition = filteredPosition;

                if (_totalDistance >= goalDistance &&
                    _totalDistance < goalDistance &&
                    !_isCoolDownPhase) {
                  speak("Almost there! You're approaching your distance goal.");
                }

                if (_totalDistance >= goalDistance && !_isStationary) {
                  speak(
                    "Congratulations! You've completed your distance goal!",
                    bypassCooldown: true,
                  );
                  _handleGoalCompleteVibration();
                  _startCoolDownPrompts();
                }
              }
            },
            onError: (error) {
              if (kDebugMode) {
                debugPrint(
                  "Position stream error: $error (${error.runtimeType})",
                );
              }
              if (error is TimeoutException) {
                _scheduleRetry();
              }
            },
          );

      if (kDebugMode) {
        debugPrint("Position stream started");
      }
      return true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint("Failed to start position stream: $e");
      }
      _scheduleRetry();
      return false;
    }
  }

  void stopTracking() async {
    _positionStream?.cancel();
    _positionStream = null;
    _retryTimer?.cancel();
    _retryTimer = null;
    _coolDownTimer?.cancel();
    _coolDownTimer = null;

    if (_totalDistance >= goalDistance) {
      await _vibrate([200, 200, 200, 200, 500]); // Success pattern
    } else {
      await _vibrate([500]); // Single vibration for regular stop
    }
    String goalMessage;
    if (_totalDistance < goalDistance * 0.9) {
      goalMessage =
          "You completed ${_totalDistance.toStringAsFixed(2)} km. "
          "Keep training to reach your $goalDistance km goal!";
    } else if (_totalDistance < goalDistance) {
      goalMessage =
          "Great effort! You were close to your goal. "
          "Next time you'll make it!";
    } else {
      goalMessage = "Amazing! You crushed your $goalDistance km goal!";
    }

    await speak(goalMessage, bypassCooldown: true);
    await Future.delayed(const Duration(seconds: 1));
    await _stopTts();
    if (kDebugMode) {
      debugPrint(
        "Tracking stopped with distance: $_totalDistance km, goal: $goalDistance km",
      );
    }
  }

  void resetDistance() {
    _totalDistance = 0.0;
    _lastPosition = null;
    _filteredPosition = null;
    _errorCovariance = 1.0;
    _lastVoicePrompt = null;
    _retryAttempts = 0;
    _lastMovingTime = null;
    _isStationary = false;
    _stepCount = 0;
    _isCoolDownPhase = false;
    _coolDownPromptCount = 0;
    _coolDownTimer?.cancel();
    _coolDownTimer = null;
    _startTime = null;
    _lastReportedDistance = 0.0;
    _lastReportedCalories = 0.0;
    if (kDebugMode) {
      debugPrint("Distance reset");
    }
  }

  void dispose() {
    try {
      _positionStream?.cancel();
      _positionStream = null;
      _retryTimer?.cancel();
      _retryTimer = null;
      _coolDownTimer?.cancel();
      _coolDownTimer = null;
      _permissionStatusController.close();
      _stopTts();
      if (kDebugMode) {
        debugPrint("DistanceCalculation disposed");
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint("Error disposing DistanceCalculation: $e");
      }
    }
  }
}
