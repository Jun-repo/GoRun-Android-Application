// ignore_for_file: deprecated_member_use, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_run/pages/countdown_page.dart';
import 'package:go_run/pages/set_goals_page.dart';
import 'package:go_run/pages/settings_page.dart';
import 'package:go_run/pages/preset_goals_page.dart';
import 'package:go_run/utils/database_helper.dart';
import 'package:async/async.dart';

class HomePage extends StatefulWidget {
  final String distance;

  const HomePage({super.key, this.distance = '0.00'});

  @override
  HomePageState createState() => HomePageState();
}

class HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  String _selectedWorkout = 'Outdoor Running'; // Default workout type
  late String _distance;
  late PageController _pageController;
  late AnimationController _animationController;
  Duration timeGoalRemaining = Duration.zero;
  double calories = 0.0;
  double currentSpeed = 0.0;
  double targetMinSpeed = 0.0;
  double targetMaxSpeed = 0.0;
  bool _isDarkMode = false;
  late Map<String, Map<String, dynamic>> _presetGoals;
  bool _showGoalsBubble = true;
  CancelableOperation? _presetGoalsOperation;

  final List<Map<String, String>> _workouts = [
    {
      'name': 'Outdoor Walking',
      'image': 'assets/images/walking_illustration.png',
      'icon': 'assets/icons/walking_icon.png',
    },
    {
      'name': 'Outdoor Jogging',
      'image': 'assets/images/jogging_illustration.png',
      'icon': 'assets/icons/jogging_icon.png',
    },
    {
      'name': 'Outdoor Running',
      'image': 'assets/images/running_illustration.png',
      'icon': 'assets/icons/running_icon.png',
    },
    {
      'name': 'Outdoor Cycling',
      'image': 'assets/images/cycling_illustration.png',
      'icon': 'assets/icons/cycling_icon.png',
    },
  ];

  @override
  void initState() {
    super.initState();
    _distance = widget.distance;
    _pageController = PageController(
      initialPage: _workouts.indexWhere((w) => w['name'] == _selectedWorkout),
    );
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _presetGoals = {
      for (var workout in _workouts)
        workout['name']!: {
          'distance': 0.0,
          'duration': 0.0,
          'calories': 0.0,
          'targetMinSpeed': 0.0,
          'targetMaxSpeed': 0.0,
        },
    };
    _loadPresetGoals();
    _animationController.forward();
    _pageController.addListener(_handlePageChange);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadPresetGoals();
  }

  void _handlePageChange() {
    int nextPage = _pageController.page!.round();
    String nextWorkout = _workouts[nextPage]['name']!;
    if (nextWorkout != _selectedWorkout) {
      _toggleWorkout(nextWorkout);
    }
  }

  Future<void> _loadPresetGoals() async {
    _presetGoalsOperation = CancelableOperation.fromFuture(
      DatabaseHelper.instance.getPresetGoals(),
    );
    final goals = await _presetGoalsOperation?.value;
    if (mounted && goals != null) {
      setState(() {
        for (var goal in goals) {
          final workoutType = goal['workout_type'];
          if (_presetGoals.containsKey(workoutType)) {
            _presetGoals[workoutType] = {
              'distance': goal['distance'] ?? 0.0,
              'duration': goal['duration'] ?? 0.0,
              'calories': goal['calories'] ?? 0.0,
              'targetMinSpeed': goal['target_pace_min'] ?? 0.0,
              'targetMaxSpeed': goal['target_pace_max'] ?? 0.0,
            };
          }
        }
        _updateDisplayedGoals();
      });
    }
  }

  void _toggleWorkout(String workoutType) {
    if (mounted) {
      setState(() {
        _selectedWorkout = workoutType;
        final index = _workouts.indexWhere((w) => w['name'] == workoutType);
        _pageController.jumpToPage(index);
        _updateDisplayedGoals();
      });
    }
  }

  void _updateDisplayedGoals() {
    final preset =
        _presetGoals[_selectedWorkout] ??
        {
          'distance': 0.0,
          'duration': 0.0,
          'calories': 0.0,
          'targetMinSpeed': 0.0,
          'targetMaxSpeed': 0.0,
        };
    if (mounted) {
      setState(() {
        _distance = (preset['distance'] ?? 0.0).toStringAsFixed(2);
        timeGoalRemaining = Duration(
          minutes: (preset['duration'] ?? 0.0).toInt(),
        );
        calories = preset['calories'] ?? 0.0;
        targetMinSpeed = preset['targetMinSpeed'] ?? 0.0;
        targetMaxSpeed = preset['targetMaxSpeed'] ?? 0.0;
      });
    }
  }

  void _navigateToSetGoals() async {
    final result = await Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            SetGoalsPage(currentDistance: _distance, isDarkMode: _isDarkMode),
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
    if (result != null && result is Map && mounted) {
      setState(() {
        _distance = result['distance'] ?? _distance;
        timeGoalRemaining = Duration(
          minutes: (result['duration'] as double?)?.toInt() ?? 0,
        );
        calories = result['calories'] ?? 0.0;
        targetMinSpeed = result['targetMinSpeed'] ?? targetMinSpeed;
        targetMaxSpeed = result['targetMaxSpeed'] ?? targetMaxSpeed;
      });
      _loadPresetGoals();
    }
  }

  void _navigateToPresetGoals() async {
    final result = await Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            PresetGoalsPage(isDarkMode: _isDarkMode),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(0.0, 1.0);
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

    if (result != null &&
        result is Map<String, Map<String, dynamic>> &&
        mounted) {
      setState(() {
        _presetGoals = result;
        _updateDisplayedGoals();
        _loadPresetGoals();
      });
    }
  }

  void _toggleDarkMode() {
    if (mounted) {
      setState(() {
        _isDarkMode = !_isDarkMode;
        // Update system UI when theme changes
        WidgetsBinding.instance.addPostFrameCallback((_) {
          SystemChrome.setSystemUIOverlayStyle(
            _isDarkMode
                ? SystemUiOverlayStyle.light.copyWith(
                    systemNavigationBarColor: Colors.black,
                    systemNavigationBarIconBrightness: Brightness.light,
                    statusBarColor: Colors.transparent,
                  )
                : SystemUiOverlayStyle.dark.copyWith(
                    systemNavigationBarColor: Colors.white,
                    systemNavigationBarIconBrightness: Brightness.dark,
                    statusBarColor: Colors.transparent,
                  ),
          );
        });
      });
    }
  }

  // Inside HomePageState class
  void _onCenterButtonPressed() async {
    final currentPreset =
        _presetGoals[_selectedWorkout] ??
        {
          'distance': 0.0,
          'duration': 0.0,
          'calories': 0.0,
          'targetMinSpeed': 0.0,
          'targetMaxSpeed': 0.0,
        };

    // Check if goals are set
    if (currentPreset['distance'] == 0.0 &&
        currentPreset['duration'] == 0.0 &&
        currentPreset['calories'] == 0.0 &&
        currentPreset['targetMinSpeed'] == 0.0 &&
        currentPreset['targetMaxSpeed'] == 0.0) {
      _showGoalWarning();
      return;
    }

    // Check GPS status and permissions
    bool isGpsEnabled = await _checkAndRequestGps();
    if (!isGpsEnabled) {
      return; // Stop if GPS is not enabled or permission is denied
    }

    // Proceed to start workout if GPS is enabled
    _startWorkoutWithPreset();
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
            backgroundColor: _isDarkMode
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
                    color: _isDarkMode ? Colors.white : Colors.black,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Please, allow the application access your geolocation',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: _isDarkMode ? Colors.grey[500] : Colors.grey[500],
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
                      color: _isDarkMode ? Colors.grey[400] : Colors.grey[600],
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
              backgroundColor: _isDarkMode ? Colors.grey[900] : Colors.white,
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
                      color: _isDarkMode ? Colors.white : Colors.black,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Location permission is required to track your workout.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: _isDarkMode ? Colors.grey[400] : Colors.grey[600],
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
            backgroundColor: _isDarkMode ? Colors.grey[900] : Colors.white,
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
                    color: _isDarkMode ? Colors.white : Colors.black,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Please enable location permissions in your app settings.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: _isDarkMode ? Colors.grey[400] : Colors.grey[600],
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

  void _showGoalWarning() {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled:
          true, // Allows the sheet to take up more space if needed
      builder: (context) {
        return Container(
          margin: EdgeInsets.only(
            left: screenWidth * 0.05,
            right: screenWidth * 0.05,
            top: screenHeight * 0.05,
            bottom: screenHeight * 0.07,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.05, // 5% of screen width
            vertical: screenHeight * 0.03, // 3% of screen height
          ),
          decoration: BoxDecoration(
            color: _isDarkMode ? Colors.grey[900] : Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.warning_amber_rounded,
                size: screenHeight * 0.06, // 6% of screen height
                color: Colors.orange,
              ),
              SizedBox(height: screenHeight * 0.02),
              Text(
                'Goals Not Set',
                style: TextStyle(
                  fontSize: screenHeight * 0.025, // 2.5% of screen height
                  fontWeight: FontWeight.bold,
                  color: _isDarkMode ? Colors.white : Colors.black,
                ),
              ),
              SizedBox(height: screenHeight * 0.01),
              Text(
                'Please set your goals in Preset Goals first',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: screenHeight * 0.018, // 1.8% of screen height
                  color: _isDarkMode ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
              SizedBox(height: screenHeight * 0.03),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _navigateToPresetGoals();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  minimumSize: Size(
                    double.infinity,
                    screenHeight * 0.06, // 6% of screen height
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: Text(
                  'Go to Preset Goals',
                  style: TextStyle(
                    fontSize: screenHeight * 0.02, // 2% of screen height
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.015),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Cancel',
                  style: TextStyle(
                    fontSize: screenHeight * 0.018, // 1.8% of screen height
                    color: _isDarkMode ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _startWorkoutWithPreset() {
    final preset =
        _presetGoals[_selectedWorkout] ??
        {
          'distance': 0.0,
          'duration': 0.0,
          'calories': 0.0,
          'targetMinSpeed': 0.0,
          'targetMaxSpeed': 0.0,
        };
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CountdownPage(
          controller: _animationController,
          onComplete: () {
            DatabaseHelper.instance.insertWorkoutHistory({
              'workout_type': _selectedWorkout,
              'distance': preset['distance'] ?? 0.0,
              'duration': preset['duration'] ?? 0.0,
              'calories': preset['calories'] ?? 0.0,
              'target_pace_min': preset['targetMinSpeed'] ?? 0.0,
              'target_pace_max': preset['targetMaxSpeed'] ?? 0.0,
              'timestamp': DateTime.now().toIso8601String(),
            });
          },
          distance: preset['distance'] ?? 0.0,
          duration: preset['duration'] ?? 0.0,
          calories: preset['calories'] ?? 0.0,
          targetMinSpeed: (preset['targetMinSpeed'] ?? 0.0) / 3.6,
          targetMaxSpeed: (preset['targetMaxSpeed'] ?? 0.0) / 3.6,
          isDarkMode: _isDarkMode,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _presetGoalsOperation?.cancel();
    _pageController.removeListener(_handlePageChange);
    _pageController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Widget formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String hours = twoDigits(duration.inHours);
    String minutes = twoDigits(duration.inMinutes % 60);
    String seconds = twoDigits(duration.inSeconds % 60);

    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final textColor = _isDarkMode ? Colors.white : Colors.grey[900]!;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.06,
        vertical: screenHeight * 0.015,
      ),
      decoration: BoxDecoration(
        color: _isDarkMode
            ? Colors.black.withOpacity(0.5)
            : Colors.white.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: textColor.withOpacity(0.1),
            blurRadius: 2,
            offset: const Offset(0, 2),
          ),
        ],
        image: DecorationImage(
          image: const AssetImage('assets/icons/duration.png'),
          fit: BoxFit.contain,
          alignment: Alignment.centerLeft,
          opacity: 0.2,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(width: screenWidth * 0.2),
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  SizedBox(
                    width: screenWidth * 0.15,
                    child: Text(
                      'HOUR',
                      textAlign: TextAlign.start,
                      style: TextStyle(
                        fontSize: screenWidth * 0.03,
                        fontWeight: FontWeight.w500,
                        color: textColor.withOpacity(0.7),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: screenWidth * 0.15,
                    child: Text(
                      'MIN',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: screenWidth * 0.03,
                        fontWeight: FontWeight.w500,
                        color: textColor.withOpacity(0.7),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: screenWidth * 0.15,
                    child: Text(
                      'SEC',
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        fontSize: screenWidth * 0.03,
                        fontWeight: FontWeight.w500,
                        color: textColor.withOpacity(0.7),
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  SizedBox(
                    width: screenWidth * 0.15,
                    child: Text(
                      hours,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: screenWidth * 0.1,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                  ),
                  Text(
                    ':',
                    style: TextStyle(
                      fontSize: screenWidth * 0.1,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  SizedBox(
                    width: screenWidth * 0.15,
                    child: Text(
                      minutes,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: screenWidth * 0.1,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                  ),
                  Text(
                    ':',
                    style: TextStyle(
                      fontSize: screenWidth * 0.1,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  SizedBox(
                    width: screenWidth * 0.15,
                    child: Text(
                      seconds,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: screenWidth * 0.1,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget statCard(String title, String value) {
    final screenWidth = MediaQuery.of(context).size.width;
    final textColor = _isDarkMode ? Colors.white : Colors.grey[900]!;

    return Container(
      padding: EdgeInsets.all(screenWidth * 0.03),
      decoration: BoxDecoration(
        color: _isDarkMode
            ? Colors.grey[800]!.withOpacity(0.6)
            : Colors.white.withOpacity(0.6),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: textColor.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: screenWidth * 0.03,
              color: textColor.withOpacity(0.7),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: screenWidth * 0.04,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Theme(
      data: _isDarkMode ? ThemeData.dark() : ThemeData.light(),
      child: Scaffold(
        backgroundColor: _isDarkMode ? Colors.white : Colors.white,
        body: Container(
          constraints: BoxConstraints.expand(
            height: screenHeight,
            width: screenWidth,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: _isDarkMode
                  ? [Colors.black, const Color.fromARGB(148, 206, 93, 0)]
                  : [Colors.white, const Color.fromARGB(82, 255, 137, 26)],
            ),
          ),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.all(screenWidth * 0.03),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: screenHeight * 0.035),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Image.asset(
                            'assets/icons/icons.png',
                            width: screenWidth * 0.13,
                            height: screenWidth * 0.13,
                          ),
                          SizedBox(width: screenWidth * 0.01),
                          Text(
                            'Gorun',
                            style: TextStyle(
                              fontSize: screenWidth * 0.05,
                              fontWeight: FontWeight.bold,
                              color: _isDarkMode
                                  ? Colors.white.withOpacity(0.5)
                                  : Colors.black.withOpacity(0.5),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: _navigateToPresetGoals,
                            child: Container(
                              padding: EdgeInsets.all(screenWidth * 0.02),
                              decoration: BoxDecoration(
                                color: _isDarkMode
                                    ? Colors.grey[800]!.withOpacity(0.6)
                                    : Colors.white.withOpacity(0.6),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Image.asset(
                                    _isDarkMode
                                        ? 'assets/icons/preset_goal_light.png'
                                        : 'assets/icons/preset_goal_dark.png',
                                    width: screenWidth * 0.04,
                                    height: screenWidth * 0.04,
                                  ),
                                  SizedBox(width: screenWidth * 0.01),
                                  Text(
                                    'Preset Goals',
                                    style: TextStyle(
                                      fontSize: screenWidth * 0.03,
                                      color: _isDarkMode
                                          ? Colors.grey[400]
                                          : Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: _toggleDarkMode,
                            icon: Image.asset(
                              _isDarkMode
                                  ? 'assets/icons/light_mode.png'
                                  : 'assets/icons/dark_mode.png',
                              width: screenWidth * 0.04,
                              height: screenWidth * 0.04,
                              color: _isDarkMode ? Colors.white : Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.035),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    style: TextStyle(
                      fontSize: screenWidth * 0.12,
                      fontWeight: FontWeight.bold,
                      color: _isDarkMode ? Colors.white : Colors.black,
                    ),
                    child: Text('$_distance km'),
                  ),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    style: TextStyle(
                      color: _isDarkMode ? Colors.grey[400] : Colors.grey[800],
                      fontSize: screenWidth * 0.04,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Text(
                        '$_selectedWorkout >',
                        style: TextStyle(
                          color: _isDarkMode ? Colors.white : Colors.black,
                          fontSize: screenWidth * 0.04,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Center(child: formatDuration(timeGoalRemaining)),
                  SizedBox(
                    height: screenHeight * 0.35,
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _workouts.length,
                      itemBuilder: (context, index) {
                        return Stack(
                          children: [
                            Center(
                              child: Image.asset(
                                _workouts[index]['image']!,
                                width: double.infinity,
                                fit: BoxFit.fitWidth,
                              ),
                            ),
                            Positioned(
                              top: screenHeight * 0.02,
                              left: screenWidth * 0.04,
                              right: screenWidth * 0.04,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  statCard(
                                    'Calories',
                                    '${calories.toStringAsFixed(0)} kcal',
                                  ),
                                  statCard(
                                    'Target Pace',
                                    '$targetMinSpeed-$targetMaxSpeed km/h',
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(_workouts.length, (index) {
                      final workoutType = _workouts[index]['name']!;
                      return GestureDetector(
                        onTap: () => _toggleWorkout(workoutType),
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                          style: TextStyle(
                            color: _selectedWorkout == workoutType
                                ? (_isDarkMode
                                      ? const Color.fromARGB(255, 0, 0, 0)
                                      : Colors.orange[800])
                                : (_isDarkMode
                                      ? const Color.fromARGB(255, 239, 239, 239)
                                      : const Color.fromARGB(255, 22, 22, 22)),
                            fontWeight: _selectedWorkout == workoutType
                                ? FontWeight.bold
                                : FontWeight.normal,
                            fontSize: _selectedWorkout == workoutType
                                ? screenWidth * 0.06
                                : screenWidth * 0.04,
                          ),
                          child: Text(workoutType.split(' ').last),
                        ),
                      );
                    }),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.005,
                      vertical: screenHeight * 0.03,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            IconButton(
                              onPressed: () {
                                if (mounted) {
                                  setState(() {
                                    _showGoalsBubble = false;
                                  });
                                  _navigateToSetGoals();
                                }
                              },
                              icon: CircleAvatar(
                                radius: screenWidth * 0.06,
                                backgroundColor: _isDarkMode
                                    ? Colors.grey[800]!.withOpacity(0.6)
                                    : const Color.fromARGB(113, 255, 255, 255),
                                child: Image.asset(
                                  'assets/icons/goals.png',
                                  width: screenWidth * 0.07,
                                  height: screenWidth * 0.07,
                                  color: _isDarkMode
                                      ? Colors.white
                                      : Colors.black,
                                ),
                              ),
                            ),
                            if (_showGoalsBubble) _buildSpeechBubble(),
                          ],
                        ),
                        IconButton(
                          onPressed: _onCenterButtonPressed,
                          icon: CircleAvatar(
                            radius: screenWidth * 0.14,
                            backgroundColor: _isDarkMode
                                ? Colors.orange[400]
                                : Colors.orange[600],
                            child: Image.asset(
                              _workouts.firstWhere(
                                (w) => w['name'] == _selectedWorkout,
                              )['icon']!,
                              width: screenWidth * 0.13,
                              height: screenWidth * 0.13,
                              color: _isDarkMode ? Colors.black : Colors.white,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () async {
                            await Navigator.push(
                              context,
                              PageRouteBuilder(
                                pageBuilder:
                                    (context, animation, secondaryAnimation) =>
                                        SettingsPage(isDarkMode: _isDarkMode),
                                transitionsBuilder:
                                    (
                                      context,
                                      animation,
                                      secondaryAnimation,
                                      child,
                                    ) {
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
                                transitionDuration: const Duration(
                                  milliseconds: 700,
                                ),
                              ),
                            );
                          },
                          icon: CircleAvatar(
                            radius: screenWidth * 0.06,
                            backgroundColor: _isDarkMode
                                ? Colors.grey[800]!.withOpacity(0.6)
                                : const Color.fromARGB(113, 255, 255, 255),
                            child: Image.asset(
                              'assets/icons/settings.png',
                              width: screenWidth * 0.07,
                              height: screenWidth * 0.07,
                              color: _isDarkMode ? Colors.white : Colors.black,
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
        ),
      ),
    );
  }

  Widget _buildSpeechBubble() {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Positioned(
      top: -screenHeight * 0.05,
      left: screenWidth * 0.01,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.03,
              vertical: screenWidth * 0.02,
            ),
            decoration: BoxDecoration(
              color: _isDarkMode ? Colors.grey[800] : Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              'Set Goals!',
              style: TextStyle(
                fontSize: screenWidth * 0.035,
                fontWeight: FontWeight.normal,
                color: _isDarkMode
                    ? const Color.fromARGB(255, 135, 135, 135)
                    : const Color.fromARGB(255, 135, 135, 135),
              ),
            ),
          ),
          Transform.translate(
            offset: Offset(screenWidth * -0.04, 0),
            child: CustomPaint(
              size: Size(screenWidth * 0.06, screenWidth * 0.03),
              painter: _TrianglePainter(
                color: _isDarkMode ? Colors.grey[800]! : Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrianglePainter extends CustomPainter {
  final Color color;

  _TrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path();
    path.moveTo(0, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width / 2, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
