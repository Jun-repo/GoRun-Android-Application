// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:go_run/pages/edit_goal_page.dart';
import 'package:go_run/utils/database_helper.dart';

class PresetGoalsPage extends StatefulWidget {
  final String description;
  final bool isDarkMode;

  const PresetGoalsPage({
    super.key,
    this.description =
        'Personalize your preset goals by adjusting the stats for each workout type! These presets are designed to streamline your routine, making it effortless to select and apply them to your workout sessions with just a tap.',
    required this.isDarkMode,
  });

  @override
  PresetGoalsPageState createState() => PresetGoalsPageState();
}

class PresetGoalsPageState extends State<PresetGoalsPage> {
  final Map<String, Map<String, dynamic>> _workouts = {
    'Outdoor Walking': {
      'icon': 'assets/icons/walking_icon.png',
      'distance': 0.0,
      'duration': 0.0,
      'calories': 0.0,
      'targetPaceMin': 0.0,
      'targetPaceMax': 0.0,
    },
    'Outdoor Jogging': {
      'icon': 'assets/icons/jogging_icon.png',
      'distance': 0.0,
      'duration': 0.0,
      'calories': 0.0,
      'targetPaceMin': 0.0,
      'targetPaceMax': 0.0,
    },

    'Outdoor Running': {
      'icon': 'assets/icons/running_icon.png',
      'distance': 0.0,
      'duration': 0.0,
      'calories': 0.0,
      'targetPaceMin': 0.0,
      'targetPaceMax': 0.0,
    },
    'Outdoor Cycling': {
      'icon': 'assets/icons/cycling_icon.png',
      'distance': 0.0,
      'duration': 0.0,
      'calories': 0.0,
      'targetPaceMin': 0.0,
      'targetPaceMax': 0.0,
    },
  };

  @override
  void initState() {
    super.initState();
    _loadPresetGoals();
  }

  Future<void> _loadPresetGoals() async {
    final goals = await DatabaseHelper.instance.getPresetGoals();
    setState(() {
      for (var goal in goals) {
        final workoutType = goal['workout_type'];
        if (_workouts.containsKey(workoutType)) {
          _workouts[workoutType] = {
            'icon': _workouts[workoutType]!['icon'],
            'distance': goal['distance'] ?? 0.0,
            'duration': goal['duration'] ?? 0.0,
            'calories': goal['calories'] ?? 0.0,
            'targetPaceMin': goal['target_pace_min'] ?? 0.0,
            'targetPaceMax': goal['target_pace_max'] ?? 0.0,
          };
        }
      }
    });
  }

  void _navigateToEditGoal(BuildContext context, String workoutType) async {
    final result = await Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => EditGoalPage(
          workoutType: workoutType,
          initialDistance: _workouts[workoutType]!['distance'],
          initialDuration: _workouts[workoutType]!['duration'].toDouble(),
          initialCalories: _workouts[workoutType]!['calories'].toDouble(),
          initialTargetMinPace: _workouts[workoutType]!['targetPaceMin'],
          initialTargetMaxPace: _workouts[workoutType]!['targetPaceMax'],
          isDarkMode: widget.isDarkMode,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOutCubic;
          final tween = Tween(
            begin: begin,
            end: end,
          ).chain(CurveTween(curve: curve));
          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 700),
      ),
    );

    if (result != null && result is Map) {
      setState(() {
        _workouts[workoutType] = {
          'icon': _workouts[workoutType]!['icon'],
          'distance': result['distance'] ?? _workouts[workoutType]!['distance'],
          'duration':
              result['duration']?.toDouble() ??
              _workouts[workoutType]!['duration'],
          'calories':
              result['calories']?.toDouble() ??
              _workouts[workoutType]!['calories'],
          'targetPaceMin':
              result['targetMinPace'] ??
              _workouts[workoutType]!['targetPaceMin'],
          'targetPaceMax':
              result['targetMaxPace'] ??
              _workouts[workoutType]!['targetPaceMax'],
        };
      });

      await DatabaseHelper.instance.updatePresetGoal({
        'workout_type': workoutType,
        'distance': _workouts[workoutType]!['distance'],
        'duration': _workouts[workoutType]!['duration'],
        'calories': _workouts[workoutType]!['calories'],
        'target_pace_min': _workouts[workoutType]!['targetPaceMin'],
        'target_pace_max': _workouts[workoutType]!['targetPaceMax'],
      });

      // Return updated workouts to HomePage
      if (mounted) {
        Navigator.pop(this.context, _workouts);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final textColor = widget.isDarkMode ? Colors.white : Colors.grey[900]!;
    final backgroundColor = widget.isDarkMode ? Colors.black : Colors.white;
    final cardBackgroundColor = widget.isDarkMode
        ? Colors.grey[800]!.withOpacity(0.6)
        : Colors.white.withOpacity(0.9);

    return Theme(
      data: widget.isDarkMode ? ThemeData.dark() : ThemeData.light(),
      child: Scaffold(
        backgroundColor: backgroundColor,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(screenWidth * 0.04),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.arrow_back_ios_rounded,
                        color: textColor,
                        size: screenWidth * 0.05,
                      ),
                      onPressed: () => Navigator.pop(context, _workouts),
                    ),
                    Text(
                      'Preset Goals',
                      style: TextStyle(
                        fontSize: screenWidth * 0.05,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(width: 48), // Placeholder for symmetry
                  ],
                ),
                SizedBox(height: screenHeight * 0.03),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: _workouts.keys.map((workoutType) {
                        return Column(
                          children: [
                            _buildGoalCard(
                              context,
                              _workouts[workoutType]!['icon'],
                              workoutType,
                              'assets/icons/distance.png',
                              '${_workouts[workoutType]!['distance'].toStringAsFixed(1)} km',
                              'assets/icons/duration.png',
                              '${_workouts[workoutType]!['duration'].toInt()} min',
                              'assets/icons/calories.png',
                              '${_workouts[workoutType]!['calories'].toInt()} kcal',
                              'assets/icons/target_pace.png',
                              '${(_workouts[workoutType]!['targetPaceMin']).toStringAsFixed(1)}-${(_workouts[workoutType]!['targetPaceMax']).toStringAsFixed(1)} km/h',
                              textColor,
                              cardBackgroundColor,
                              () => _navigateToEditGoal(context, workoutType),
                            ),
                            SizedBox(height: screenHeight * 0.015),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                    top: screenHeight * 0.02,
                    left: screenWidth * 0.04,
                    right: screenWidth * 0.04,
                  ),
                  child: Text(
                    widget.description,
                    style: TextStyle(
                      fontSize: screenWidth * 0.030,
                      color: widget.isDarkMode
                          ? Colors.grey[400]
                          : Colors.grey[500],
                      height: 1.5,
                    ),
                    textAlign: TextAlign.start,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGoalCard(
    BuildContext context,
    String workoutIcon,
    String workoutType,
    String distanceIcon,
    String distanceValue,
    String durationIcon,
    String durationValue,
    String caloriesIcon,
    String caloriesValue,
    String targetPaceIcon,
    String targetPaceValue,
    Color textColor,
    Color cardBackgroundColor,
    VoidCallback onEdit,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2.0),
      decoration: BoxDecoration(
        color: cardBackgroundColor,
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
          vertical: screenWidth * 0.04,
          horizontal: screenWidth * 0.06,
        ),
        child: Stack(
          children: [
            Positioned(
              top: -13,
              right: -10,
              child: IconButton(
                icon: Image.asset(
                  'assets/icons/edit_icon.png',
                  width: screenWidth * 0.06,
                  height: screenWidth * 0.06,
                  color: widget.isDarkMode ? Colors.white : Colors.grey[700],
                ),
                onPressed: onEdit,
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset(
                  workoutIcon,
                  width: screenWidth * 0.12,
                  height: screenWidth * 0.12,
                  color: widget.isDarkMode
                      ? Colors.white
                      : const Color.fromARGB(255, 82, 82, 82),
                ),
                SizedBox(width: screenWidth * 0.04),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        workoutType,
                        style: TextStyle(
                          fontSize: screenWidth * 0.05,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Image.asset(
                                    distanceIcon,
                                    width: screenWidth * 0.04,
                                    height: screenWidth * 0.04,
                                  ),
                                  SizedBox(width: screenWidth * 0.01),
                                  Text(
                                    distanceValue,
                                    style: TextStyle(
                                      fontSize: screenWidth * 0.035,
                                      color: widget.isDarkMode
                                          ? Colors.grey[400]
                                          : Colors.grey[700],
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: screenHeight * 0.005),
                              Row(
                                children: [
                                  Image.asset(
                                    durationIcon,
                                    width: screenWidth * 0.04,
                                    height: screenWidth * 0.04,
                                  ),
                                  SizedBox(width: screenWidth * 0.01),
                                  Text(
                                    durationValue,
                                    style: TextStyle(
                                      fontSize: screenWidth * 0.035,
                                      color: widget.isDarkMode
                                          ? Colors.grey[400]
                                          : Colors.grey[700],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Image.asset(
                                    caloriesIcon,
                                    width: screenWidth * 0.04,
                                    height: screenWidth * 0.04,
                                  ),
                                  SizedBox(width: screenWidth * 0.01),
                                  Text(
                                    caloriesValue,
                                    style: TextStyle(
                                      fontSize: screenWidth * 0.035,
                                      color: widget.isDarkMode
                                          ? Colors.grey[400]
                                          : Colors.grey[700],
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: screenHeight * 0.005),
                              Row(
                                children: [
                                  Image.asset(
                                    targetPaceIcon,
                                    width: screenWidth * 0.04,
                                    height: screenWidth * 0.04,
                                  ),
                                  SizedBox(width: screenWidth * 0.01),
                                  Text(
                                    targetPaceValue,
                                    style: TextStyle(
                                      fontSize: screenWidth * 0.035,
                                      color: widget.isDarkMode
                                          ? Colors.grey[400]
                                          : Colors.grey[700],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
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
