// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_run/functions/arc_indicator_painter.dart';
import 'package:go_run/functions/distance_calculation.dart';
import 'package:go_run/functions/gps_signal_painter.dart';

class WorkoutPage extends StatefulWidget {
  final double distance;
  final double duration; // minutes
  final double calories;
  final double targetMinSpeed;
  final double targetMaxSpeed;
  final bool isDarkMode;

  const WorkoutPage({
    super.key,
    required this.distance,
    required this.duration,
    required this.calories,
    required this.targetMinSpeed,
    required this.targetMaxSpeed,
    required this.isDarkMode,
  });

  @override
  State<WorkoutPage> createState() => _WorkoutPageState();
}

class _WorkoutPageState extends State<WorkoutPage> {
  bool isMiles = false;
  bool isLocked = false; // Unlock by default
  double get displayTargetMin => isMiles
      ? widget.targetMinSpeed * 3.6 * 0.621371
      : widget.targetMinSpeed * 3.6;

  double get displayTargetMax => isMiles
      ? widget.targetMaxSpeed * 3.6 * 0.621371
      : widget.targetMaxSpeed * 3.6;
  late DistanceCalculation distanceCalc;
  Timer? timer;
  bool isTracking = false;
  Duration remainingDuration = Duration.zero;
  double currentPace = 0.0;
  double currentCalories = 0.0;
  DateTime? startTime;
  double? gpsAccuracy;

  String twoDigits(int n) => n.toString().padLeft(2, '0');

  @override
  void initState() {
    super.initState();
    // Lock to landscape orientation
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeRight,
      DeviceOrientation.landscapeLeft,
    ]);
    remainingDuration = Duration(minutes: widget.duration.toInt());
    distanceCalc = DistanceCalculation(
      goalDistance: widget.distance,
      timeGoal: Duration(minutes: widget.duration.toInt()),
    );
    startTracking();
  }

  Future<void> startTracking() async {
    bool started = await distanceCalc.startTracking();
    if (started) {
      setState(() {
        isTracking = true;
        startTime = DateTime.now();
      });
      timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted || !isTracking) return;
        setState(() {
          final elapsed = DateTime.now().difference(startTime!);
          remainingDuration = distanceCalc.timeGoal - elapsed;
          if (remainingDuration.isNegative) {
            remainingDuration = Duration.zero;
          }
          currentPace = distanceCalc.lastPosition?.speed ?? 0.0;
          currentCalories =
              distanceCalc.currentDistance *
              60.0; // Simple calculation: 60 kcal per km
          gpsAccuracy = distanceCalc.lastPosition?.accuracy;
        });
      });
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    distanceCalc.dispose();
    // Restore portrait orientation for the rest of the app
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  Widget _buildGpsStrengthIndicator(double? accuracy) {
    return CustomPaint(
      size: Size(20, 150), // Width and height for vertical indicator
      painter: GpsSignalPainter(
        accuracy: accuracy,
        isDarkMode: widget.isDarkMode,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final bgColor = widget.isDarkMode ? Colors.black : Colors.white;
    final textColor = widget.isDarkMode ? Colors.white : Colors.black;

    // Distance conversion
    double displayDistance = isMiles
        ? distanceCalc.currentDistance * 0.621371
        : distanceCalc.currentDistance;

    // Pace conversion
    double displayPaceValue = isMiles
        ? currentPace *
              2.23694 // m/s to mph
        : currentPace * 3.6; // m/s to km/h
    String paceUnit = isMiles ? "MI/H Speed" : "mph KM/H Speed";

    // Duration breakdown (countdown)
    String hours = twoDigits(remainingDuration.inHours);
    String minutes = twoDigits(remainingDuration.inMinutes % 60);
    String seconds = twoDigits(remainingDuration.inSeconds % 60);

    return PopScope(
      canPop: !isLocked, // Prevent back navigation when locked
      child: Scaffold(
        backgroundColor: bgColor,
        body: SafeArea(
          child: Stack(
            children: [
              // Pace Indicator (Centered)
              Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Curved Pace Indicator
                    CustomPaint(
                      size: Size(screenHeight * 0.8, screenHeight * 0.8),
                      painter: ArcIndicatorPainter(
                        minPace: displayTargetMin,
                        maxPace: displayTargetMax,
                        currentPace: displayPaceValue,
                        isDarkMode: widget.isDarkMode,
                        isMiles: isMiles,
                      ),
                    ),
                    // Center Pace Display and Buttons
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          displayPaceValue.toStringAsFixed(1),
                          style: TextStyle(
                            fontSize: screenHeight * 0.2,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                            fontFamily: 'DS-DIGI',
                          ),
                        ),
                        Text(
                          paceUnit,
                          style: TextStyle(
                            fontSize: screenHeight * 0.04,
                            fontWeight: FontWeight.w400,
                            color: textColor.withOpacity(0.7),
                          ),
                        ),
                        SizedBox(height: screenHeight * 0.05),
                        // Calories Display
                        Text(
                          "${currentCalories.toStringAsFixed(0)} kcal",
                          style: TextStyle(
                            fontSize: screenHeight * 0.05,
                            fontWeight: FontWeight.w800,
                            color: textColor.withOpacity(0.7),
                          ),
                        ),
                        SizedBox(height: screenHeight * 0.05),
                        // Control Buttons (Pause, Lock, Exit)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Pause Button
                            CircleAvatar(
                              radius: screenHeight * 0.05,
                              backgroundColor: isLocked
                                  ? Colors.grey.withOpacity(0.1)
                                  : Colors.grey.withOpacity(0.3),
                              child: IconButton(
                                icon: Icon(
                                  isTracking ? Icons.pause : Icons.play_arrow,
                                  color: textColor,
                                  size: screenHeight * 0.05,
                                ),
                                onPressed: isLocked
                                    ? null
                                    : () {
                                        setState(() {
                                          isTracking = !isTracking;
                                          if (isTracking) {
                                            startTracking();
                                          } else {
                                            timer?.cancel();
                                          }
                                        });
                                      },
                              ),
                            ),
                            SizedBox(width: screenWidth * 0.02),
                            // Lock Button
                            CircleAvatar(
                              radius: screenHeight * 0.05,
                              backgroundColor: Colors.grey.withOpacity(0.3),
                              child: IconButton(
                                icon: Icon(
                                  isLocked ? Icons.lock : Icons.lock_open,
                                  color: textColor,
                                  size: screenHeight * 0.05,
                                ),
                                onPressed: () {
                                  setState(() {
                                    isLocked = !isLocked;
                                  });
                                },
                              ),
                            ),
                            SizedBox(width: screenWidth * 0.02),
                            // Exit Button
                            CircleAvatar(
                              radius: screenHeight * 0.05,
                              backgroundColor: isLocked
                                  ? Colors.grey.withOpacity(0.1)
                                  : Colors.grey.withOpacity(0.3),
                              child: IconButton(
                                icon: Icon(
                                  Icons.close,
                                  color: textColor,
                                  size: screenHeight * 0.05,
                                ),
                                onPressed: isLocked
                                    ? null
                                    : () {
                                        // Implement exit functionality
                                        Navigator.of(context).pop();
                                      },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // GPS Signal Bar (Top Right)
              Positioned(
                top: screenHeight * 0.00,
                right: screenWidth * 0.04,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _buildGpsStrengthIndicator(gpsAccuracy),
                    Padding(
                      padding: const EdgeInsets.only(
                        top: 4,
                        bottom: 8,
                        right: 8,
                        left: 8,
                      ),
                      child: Text(
                        'GPS',
                        style: TextStyle(
                          fontSize: screenHeight * 0.03,
                          fontWeight: FontWeight.w400,
                          color: textColor.withOpacity(0.3),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Duration + Goals (Top Left)
              Positioned(
                top: screenHeight * 0.02,
                left: screenWidth * 0.02,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Existing duration labels & timer
                    Row(
                      children: [
                        SizedBox(
                          width: screenWidth * 0.06,
                          child: Text(
                            'HOUR',
                            textAlign: TextAlign.start,
                            style: TextStyle(
                              fontSize: screenHeight * 0.04,
                              fontWeight: FontWeight.w500,
                              color: textColor.withOpacity(0.7),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: screenWidth * 0.06,
                          child: Text(
                            'MIN',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: screenHeight * 0.04,
                              fontWeight: FontWeight.w500,
                              color: textColor.withOpacity(0.7),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: screenWidth * 0.06,
                          child: Text(
                            'SEC',
                            textAlign: TextAlign.end,
                            style: TextStyle(
                              fontSize: screenHeight * 0.04,
                              fontWeight: FontWeight.w500,
                              color: textColor.withOpacity(0.7),
                            ),
                          ),
                        ),
                      ],
                    ),
                    // Time values
                    Row(
                      children: [
                        SizedBox(
                          width: screenWidth * 0.07,
                          child: Text(
                            hours,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: screenHeight * 0.1,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                              fontFamily: 'DS-DIGI',
                            ),
                          ),
                        ),
                        Text(
                          ':',
                          style: TextStyle(
                            fontSize: screenHeight * 0.1,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                            fontFamily: 'DS-DIGI',
                          ),
                        ),
                        SizedBox(
                          width: screenWidth * 0.07,
                          child: Text(
                            minutes,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: screenHeight * 0.1,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                              fontFamily: 'DS-DIGI',
                            ),
                          ),
                        ),
                        Text(
                          ':',
                          style: TextStyle(
                            fontSize: screenHeight * 0.1,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                            fontFamily: 'DS-DIGI',
                          ),
                        ),
                        SizedBox(
                          width: screenWidth * 0.07,
                          child: Text(
                            seconds,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: screenHeight * 0.1,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                              fontFamily: 'DS-DIGI',
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: screenHeight * 0.1),
                    // 🔥Goals Section 🔥
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        // Distance
                        Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Distance:",
                              style: TextStyle(
                                fontSize: screenHeight * 0.03,
                                fontWeight: FontWeight.w400,
                                color: textColor.withOpacity(0.3),
                              ),
                            ),
                            Text(
                              "${(isMiles ? widget.distance * 0.621371 : widget.distance).toStringAsFixed(2)} ${isMiles ? 'mi' : 'km'}",
                              style: TextStyle(
                                fontSize: screenHeight * 0.08,
                                fontWeight: FontWeight.w500,
                                color: textColor,
                                fontFamily: 'DS-DIGI',
                              ),
                            ),
                          ],
                        ),
                        // Duration
                        Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Duration:",
                              style: TextStyle(
                                fontSize: screenHeight * 0.03,
                                fontWeight: FontWeight.w400,
                                color: textColor.withOpacity(0.3),
                              ),
                            ),
                            Text(
                              "${widget.duration} mins",
                              style: TextStyle(
                                fontSize: screenHeight * 0.08,
                                fontWeight: FontWeight.w500,
                                color: textColor,
                                fontFamily: 'DS-DIGI',
                              ),
                            ),
                          ],
                        ),
                        // Calories
                        Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Calories:",
                              style: TextStyle(
                                fontSize: screenHeight * 0.03,
                                fontWeight: FontWeight.w400,
                                color: textColor.withOpacity(0.3),
                              ),
                            ),
                            Text(
                              "${widget.calories.toStringAsFixed(0)} kcal",
                              style: TextStyle(
                                fontSize: screenHeight * 0.08,
                                fontWeight: FontWeight.w500,
                                color: textColor,
                                fontFamily: 'DS-DIGI',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Distance (Bottom Right)
              Positioned(
                bottom: screenHeight * 0.08,
                right: screenWidth * 0.04,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      displayDistance.toStringAsFixed(2),
                      style: TextStyle(
                        fontSize: screenHeight * 0.25,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                        fontFamily: 'DS-DIGI',
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        GestureDetector(
                          onTap: () => setState(() => isMiles = true),
                          child: Text(
                            "MILES",
                            style: TextStyle(
                              fontSize: screenHeight * 0.04,
                              fontWeight: FontWeight.bold,
                              color: isMiles
                                  ? Colors.orange
                                  : textColor.withOpacity(0.5),
                            ),
                          ),
                        ),
                        SizedBox(width: screenWidth * 0.02),
                        GestureDetector(
                          onTap: () => setState(() => isMiles = false),
                          child: Text(
                            "KILOMETER",
                            style: TextStyle(
                              fontSize: screenHeight * 0.04,
                              fontWeight: FontWeight.bold,
                              color: !isMiles
                                  ? Colors.orange
                                  : textColor.withOpacity(0.5),
                            ),
                          ),
                        ),
                      ],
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
}
