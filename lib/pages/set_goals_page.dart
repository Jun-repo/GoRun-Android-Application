// ignore_for_file: unrelated_type_equality_checks, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart'; // Add this import
import 'package:go_run/pages/countdown_page.dart';

class SetGoalsPage extends StatefulWidget {
  final String currentDistance;
  final bool isDarkMode;

  const SetGoalsPage({
    super.key,
    required this.currentDistance,
    required this.isDarkMode,
  });

  @override
  SetGoalsPageState createState() => SetGoalsPageState();
}

class SetGoalsPageState extends State<SetGoalsPage>
    with TickerProviderStateMixin {
  double _duration = 0.0;
  double _distance = 0.0;
  double _calories = 0.0;
  double _targetMinSpeed = 0.0;
  double _targetMaxSpeed = 0.0;
  String? _selectedDurationPreset;
  String? _selectedDistancePreset;
  String? _selectedCaloriesPreset;
  String? _selectedPacePreset;
  String _selectedGoal = 'Duration Goal';

  final List<String> durationPresets = ['15 min', '30 min', '60 min'];
  final List<String> distancePresets = [
    '5 km',
    '10 km',
    '15 km',
    'Half Marathon',
    'Full Marathon',
  ];
  final List<String> caloriesPresets = ['100 kcal', '300 kcal', '600 kcal'];
  final List<String> pacePresets = [
    '5-8 km/h', // ~1.4-2.2 m/s (walking)
    '6-9 km/h', // ~1.7-2.5 m/s (light jog)
    '8-12 km/h', // ~2.2-3.3 m/s (running)
  ];
  final List<String> goalOptions = [
    'Duration Goal',
    'Distance Goal',
    'Calories Goal',
    'Target Pace Goal',
  ];

  @override
  void initState() {
    super.initState();
    _distance = double.tryParse(widget.currentDistance) ?? 0.0;
    _selectedDistancePreset = _distance == 10.0 ? '10 km' : null;
    // Set default pace values (6-9 km/h converted to m/s)
    _targetMinSpeed = 6.0 / 3.6; // ~1.67 m/s
    _targetMaxSpeed = 9.0 / 3.6; // ~2.50 m/s
    _updatePacePreset();
  }

  void _updateDurationPreset() {
    _selectedDurationPreset = durationPresets.firstWhere(
      (preset) => preset == '${_duration.toInt()} min',
      orElse: () => '',
    );
  }

  void _updateDistancePreset() {
    _selectedDistancePreset = distancePresets.firstWhere(
      (preset) =>
          preset == '${_distance.toInt()} km' ||
          preset == '${_distance.toStringAsFixed(0)} km' ||
          (preset == 'Half Marathon' && _distance == 21.1) ||
          (preset == 'Full Marathon' && _distance == 42.2),
      orElse: () => '',
    );
  }

  void _updateCaloriesPreset() {
    _selectedCaloriesPreset = caloriesPresets.firstWhere(
      (preset) => preset == '${_calories.toInt()} kcal',
      orElse: () => '',
    );
  }

  void _updatePacePreset() {
    _selectedPacePreset = pacePresets.firstWhere((preset) {
      var range = preset
          .replaceAll(' km/h', '')
          .split('-')
          .map(double.parse)
          .toList();
      return (range[0] == (_targetMinSpeed * 3.6).roundToDouble() &&
          range[1] == (_targetMaxSpeed * 3.6).roundToDouble());
    }, orElse: () => '');
  }

  void _selectDurationPreset(String preset) {
    setState(() {
      _selectedDurationPreset = preset;
      _duration = double.parse(preset.replaceAll(' min', ''));
    });
  }

  void _selectDistancePreset(String preset) {
    setState(() {
      _selectedDistancePreset = preset;
      _distance = double.parse(
        preset
            .replaceAll(' km', '')
            .replaceAll('Half Marathon', '21.1')
            .replaceAll('Full Marathon', '42.2'),
      );
    });
  }

  void _selectCaloriesPreset(String preset) {
    setState(() {
      _selectedCaloriesPreset = preset;
      _calories = double.parse(preset.replaceAll(' kcal', ''));
    });
  }

  void _selectPacePreset(String preset) {
    setState(() {
      _selectedPacePreset = preset;
      var range = preset
          .replaceAll(' km/h', '')
          .split('-')
          .map(double.parse)
          .toList();
      _targetMinSpeed = range[0] / 3.6;
      _targetMaxSpeed = range[1] / 3.6;
    });
  }

  IconData _getGoalIcon(String goal) {
    switch (goal) {
      case 'Duration Goal':
        return Icons.access_time;
      case 'Distance Goal':
        return Icons.location_on;
      case 'Calories Goal':
        return Icons.local_fire_department;
      case 'Target Pace Goal':
        return Icons.speed;
      default:
        return Icons.access_time;
    }
  }

  Future<bool> _checkAndRequestGps() async {
    // Check if location services are enabled
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Show dialog to prompt enabling GPS
      if (mounted) {
        bool? enableGps = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: widget.isDarkMode
                ? const Color.fromARGB(255, 50, 50, 50)
                : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            contentPadding: EdgeInsets.fromLTRB(8, 8, 8, 6),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/location_denied_icon.png',
                  fit: BoxFit.fitWidth,
                ),
                SizedBox(height: 2),
                Text(
                  'Allow your location',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: widget.isDarkMode ? Colors.white : Colors.black,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Please, allow the application access your geolocation',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: widget.isDarkMode
                        ? Colors.grey[500]
                        : Colors.grey[500],
                  ),
                ),
              ],
            ),

            actions: [
              SizedBox(height: 16),
              Center(
                child: TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.orange,
                    padding: EdgeInsets.symmetric(horizontal: 54, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  onPressed: () async {
                    await Geolocator.openLocationSettings();
                    if (mounted) {
                      Navigator.pop(this.context, true);
                    }
                  },
                  child: Text(
                    'ALLOW LOCATION',
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ),
              ),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(
                    'MAYBE LATER',
                    style: TextStyle(
                      color: widget.isDarkMode
                          ? Colors.grey[400]
                          : Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );

        if (enableGps != true) return false;
        serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) return false;
      }
    }

    // Check location permissions
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (mounted) {
          await showDialog(
            context: context,
            builder: (context) => AlertDialog(
              backgroundColor: widget.isDarkMode
                  ? Colors.grey[900]
                  : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              contentPadding: EdgeInsets.fromLTRB(24, 24, 24, 16),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.location_off, size: 48, color: Colors.orange),
                  SizedBox(height: 16),
                  Text(
                    'Permission Required',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: widget.isDarkMode ? Colors.white : Colors.black,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Location permission is required to track your workout.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: widget.isDarkMode
                          ? Colors.grey[400]
                          : Colors.grey[600],
                    ),
                  ),
                ],
              ),
              actions: [
                Center(
                  child: TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.orange,
                      padding: EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'OK',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          );
          return false;
        }
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (mounted) {
        await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: widget.isDarkMode
                ? Colors.grey[900]
                : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            contentPadding: EdgeInsets.fromLTRB(24, 24, 24, 16),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.location_disabled, size: 48, color: Colors.orange),
                SizedBox(height: 16),
                Text(
                  'Permission Denied',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: widget.isDarkMode ? Colors.white : Colors.black,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Please enable location permissions in your app settings.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: widget.isDarkMode
                        ? Colors.grey[400]
                        : Colors.grey[600],
                  ),
                ),
              ],
            ),
            actions: [
              Center(
                child: TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.orange,
                    padding: EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  onPressed: () async {
                    await Geolocator.openAppSettings();
                    if (mounted) {
                      Navigator.pop(this.context);
                    }
                  },
                  child: Text(
                    'Open Settings',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        );
        return false;
      }
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final textColor = widget.isDarkMode ? Colors.white : Colors.grey[900]!;
    final backgroundColor = widget.isDarkMode ? Colors.black : Colors.white;
    final buttonBackgroundColor = widget.isDarkMode
        ? const Color.fromARGB(255, 63, 63, 63).withOpacity(0.4)
        : const Color.fromARGB(255, 209, 209, 209).withOpacity(0.4);

    String valueText;
    String unit;
    List<String> presets;
    String? selectedPreset;
    VoidCallback? onIncrementMin;
    VoidCallback? onDecrementMin;
    VoidCallback? onIncrementMax;
    VoidCallback? onDecrementMax;
    void Function(String) onSelectPreset;

    if (_selectedGoal == 'Duration Goal') {
      valueText = _duration.toInt().toString();
      unit = 'min';
      presets = durationPresets;
      selectedPreset = _selectedDurationPreset;
      onIncrementMin = () => setState(() {
        if (_duration < 240.0) {
          _duration += 1.0;
          _updateDurationPreset();
        }
      });
      onDecrementMin = () => setState(() {
        if (_duration > 0.0) {
          _duration -= 1.0;
          _updateDurationPreset();
        }
      });
      onSelectPreset = _selectDurationPreset;
      onIncrementMax = null;
      onDecrementMax = null;
    } else if (_selectedGoal == 'Distance Goal') {
      valueText = _distance.toStringAsFixed(1);
      unit = 'km';
      presets = distancePresets;
      selectedPreset = _selectedDistancePreset;
      onIncrementMin = () => setState(() {
        if (_distance < 100.0) {
          _distance += 1.0;
          _updateDistancePreset();
        }
      });
      onDecrementMin = () => setState(() {
        if (_distance > 0.0) {
          _distance -= 1.0;
          _updateDistancePreset();
        }
      });
      onSelectPreset = _selectDistancePreset;
      onIncrementMax = null;
      onDecrementMax = null;
    } else if (_selectedGoal == 'Calories Goal') {
      valueText = _calories.toInt().toString();
      unit = 'kcal';
      presets = caloriesPresets;
      selectedPreset = _selectedCaloriesPreset;
      onIncrementMin = () => setState(() {
        if (_calories < 2000.0) {
          _calories += 1.0;
          _updateCaloriesPreset();
        }
      });
      onDecrementMin = () => setState(() {
        if (_calories > 0.0) {
          _calories -= 1.0;
          _updateCaloriesPreset();
        }
      });
      onSelectPreset = _selectCaloriesPreset;
      onIncrementMax = null;
      onDecrementMax = null;
    } else {
      valueText =
          '${(_targetMinSpeed * 3.6).toStringAsFixed(1)}-${(_targetMaxSpeed * 3.6).toStringAsFixed(1)}';
      unit = 'km/h';
      presets = pacePresets;
      selectedPreset = _selectedPacePreset;
      onIncrementMin = () => setState(() {
        if (_targetMinSpeed < _targetMaxSpeed - 0.1) {
          _targetMinSpeed += 0.1;
          _updatePacePreset();
        }
      });
      onDecrementMin = () => setState(() {
        if (_targetMinSpeed > 0.0) {
          _targetMinSpeed -= 0.1;
          _updatePacePreset();
        }
      });
      onIncrementMax = () => setState(() {
        if (_targetMaxSpeed < 10.0) {
          _targetMaxSpeed += 0.1;
          _updatePacePreset();
        }
      });
      onDecrementMax = () => setState(() {
        if (_targetMaxSpeed > _targetMinSpeed + 0.1) {
          _targetMaxSpeed -= 0.1;
          _updatePacePreset();
        }
      });
      onSelectPreset = _selectPacePreset;
    }

    return Theme(
      data: widget.isDarkMode ? ThemeData.dark() : ThemeData.light(),
      child: Scaffold(
        backgroundColor: backgroundColor,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(screenWidth * 0.02),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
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
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text(
                      'Set Goals',
                      style: TextStyle(
                        fontSize: screenWidth * 0.05,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: screenHeight * 0.02),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: goalOptions.map((goal) {
                    final isSelected = goal == _selectedGoal;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedGoal = goal;
                        });
                      },
                      child: Container(
                        width: screenWidth * 0.22,
                        height: screenHeight * 0.12,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? (widget.isDarkMode
                                    ? Colors.orange[900]!.withOpacity(0.3)
                                    : Colors.orange[100])
                              : (widget.isDarkMode
                                    ? Colors.grey[800]!.withOpacity(0.6)
                                    : Colors.grey[200]),
                          borderRadius: BorderRadius.circular(
                            screenWidth * 0.02,
                          ),
                          border: Border.all(
                            color: isSelected
                                ? Colors.orange[700]!
                                : (widget.isDarkMode
                                      ? Colors.grey[400]!
                                      : Colors.grey),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: textColor.withOpacity(0.1),
                              spreadRadius: 1,
                              blurRadius: 3,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _getGoalIcon(goal),
                              size: screenWidth * 0.08,
                              color: isSelected
                                  ? Colors.orange[700]
                                  : (widget.isDarkMode
                                        ? Colors.grey[400]
                                        : Colors.grey[700]),
                            ),
                            SizedBox(height: screenHeight * 0.01),
                            Text(
                              goal,
                              style: TextStyle(
                                fontSize: screenWidth * 0.035,
                                color: isSelected
                                    ? const Color.fromARGB(255, 255, 77, 0)
                                    : (widget.isDarkMode
                                          ? Colors.grey[400]
                                          : Colors.grey[700]),
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                SizedBox(height: screenHeight * 0.06),
                if (_selectedGoal == 'Target Pace Goal') ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Column(
                        children: [
                          GestureDetector(
                            onTap: onIncrementMin,
                            child: CircleAvatar(
                              radius: screenWidth * 0.06,
                              backgroundColor: buttonBackgroundColor,
                              child: Icon(
                                Icons.add_rounded,
                                color: textColor,
                                size: screenWidth * 0.06,
                              ),
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          Text(
                            (_targetMinSpeed * 3.6).toStringAsFixed(1),
                            style: TextStyle(
                              fontSize: screenWidth * 0.2,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          GestureDetector(
                            onTap: onDecrementMin,
                            child: CircleAvatar(
                              radius: screenWidth * 0.06,
                              backgroundColor: buttonBackgroundColor,
                              child: Icon(
                                Icons.remove_rounded,
                                color: textColor,
                                size: screenWidth * 0.06,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(width: screenWidth * 0.02),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          '-',
                          style: TextStyle(
                            fontSize: screenWidth * 0.2,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                      ),
                      Column(
                        children: [
                          GestureDetector(
                            onTap: onIncrementMax,
                            child: CircleAvatar(
                              radius: screenWidth * 0.06,
                              backgroundColor: buttonBackgroundColor,
                              child: Icon(
                                Icons.add_rounded,
                                color: textColor,
                                size: screenWidth * 0.06,
                              ),
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          Text(
                            (_targetMaxSpeed * 3.6).toStringAsFixed(1),
                            style: TextStyle(
                              fontSize: screenWidth * 0.2,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          GestureDetector(
                            onTap: onDecrementMax,
                            child: CircleAvatar(
                              radius: screenWidth * 0.06,
                              backgroundColor: buttonBackgroundColor,
                              child: Icon(
                                Icons.remove_rounded,
                                color: textColor,
                                size: screenWidth * 0.06,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ] else ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: onDecrementMin,
                          child: CircleAvatar(
                            radius: screenWidth * 0.06,
                            backgroundColor: buttonBackgroundColor,
                            child: Icon(
                              Icons.remove_rounded,
                              color: textColor,
                              size: screenWidth * 0.06,
                            ),
                          ),
                        ),
                        SizedBox(width: screenWidth * 0.05),
                        Text(
                          valueText,
                          style: TextStyle(
                            fontSize: screenWidth * 0.2,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                        SizedBox(width: screenWidth * 0.05),
                        GestureDetector(
                          onTap: onIncrementMin,
                          child: CircleAvatar(
                            radius: screenWidth * 0.06,
                            backgroundColor: buttonBackgroundColor,
                            child: Icon(
                              Icons.add_rounded,
                              color: textColor,
                              size: screenWidth * 0.06,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                Text(
                  unit,
                  style: TextStyle(
                    fontSize: screenWidth * 0.04,
                    color: widget.isDarkMode
                        ? Colors.grey[400]
                        : Colors.grey[700],
                    fontWeight: FontWeight.normal,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: screenHeight * 0.05),
                Wrap(
                  spacing: screenWidth * 0.02,
                  runSpacing: screenHeight * 0.005,
                  alignment: WrapAlignment.center,
                  children: presets.map((preset) {
                    final isSelected = selectedPreset == preset;
                    return ElevatedButton(
                      onPressed: () => onSelectPreset(preset),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isSelected
                            ? Colors.orange
                            : (widget.isDarkMode
                                  ? Colors.grey[800]!.withOpacity(0.6)
                                  : Colors.grey[200]),
                        foregroundColor: isSelected ? Colors.white : textColor,
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.08,
                          vertical: screenHeight * 0.02,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            screenWidth * 0.02,
                          ),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        preset,
                        style: TextStyle(
                          fontSize: screenWidth * 0.04,
                          color: isSelected ? Colors.white : textColor,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: () async {
                        // Validate target pace if that's the selected goal
                        if (_selectedGoal == 'Target Pace Goal' &&
                            (_targetMinSpeed <= 0 || _targetMaxSpeed <= 0)) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Please set a valid target pace range',
                              ),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }

                        // Check GPS before proceeding
                        bool isGpsEnabled = await _checkAndRequestGps();
                        if (!isGpsEnabled) {
                          return; // Stop if GPS is not enabled or permission is denied
                        }

                        // Proceed to CountdownPage if GPS is enabled
                        final controller = AnimationController(
                          vsync: this,
                          duration: const Duration(milliseconds: 1000),
                        );
                        if (mounted) {
                          await Navigator.push(
                            this.context,
                            PageRouteBuilder(
                              pageBuilder:
                                  (context, animation, secondaryAnimation) =>
                                      CountdownPage(
                                        controller: controller,
                                        onComplete: () {},
                                        distance: _distance,
                                        duration: _duration,
                                        calories: _calories,
                                        targetMinSpeed: _targetMinSpeed,
                                        targetMaxSpeed: _targetMaxSpeed,
                                        isDarkMode: widget.isDarkMode,
                                      ),

                              transitionsBuilder:
                                  (
                                    context,
                                    animation,
                                    secondaryAnimation,
                                    child,
                                  ) {
                                    return FadeTransition(
                                      opacity: animation,
                                      child: child,
                                    );
                                  },
                              transitionDuration: const Duration(
                                milliseconds: 500,
                              ),
                            ),
                          );
                          controller.dispose();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange[600],
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.095,
                          vertical: screenHeight * 0.04,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            screenWidth * 0.2,
                          ),
                        ),
                      ),
                      child: Text(
                        'Go',
                        style: TextStyle(
                          fontSize: screenWidth * 0.06,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: screenHeight * 0.03),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
