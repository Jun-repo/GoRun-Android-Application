import 'package:flutter/material.dart';

class EditGoalPage extends StatefulWidget {
  final String workoutType;
  final double initialDistance;
  final double initialDuration;
  final double initialCalories;
  final double initialTargetMinPace;
  final double initialTargetMaxPace;
  final bool isDarkMode;

  const EditGoalPage({
    super.key,
    required this.workoutType,
    required this.initialDistance,
    required this.initialDuration,
    required this.initialCalories,
    required this.initialTargetMinPace,
    required this.initialTargetMaxPace,
    required this.isDarkMode,
  });

  @override
  EditGoalPageState createState() => EditGoalPageState();
}

class EditGoalPageState extends State<EditGoalPage> {
  late double _distance;
  late double _calories;
  late double _duration;
  late double _targetMinPace;
  late double _targetMaxPace;

  @override
  void initState() {
    super.initState();
    _distance = widget.initialDistance;
    _calories = widget.initialCalories;
    _duration = widget.initialDuration;
    _targetMinPace = widget.initialTargetMinPace;
    _targetMaxPace = widget.initialTargetMaxPace;
  }

  void _saveChanges() {
    if (_targetMinPace > _targetMaxPace) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Cannot save: Minimum pace must be less than or equal to maximum pace',
          ),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    Navigator.pop(context, {
      'distance': _distance,
      'calories': _calories,
      'duration': _duration,
      'targetMinPace': _targetMinPace,
      'targetMaxPace': _targetMaxPace,
    });
  }

  void _cancelChanges() {
    Navigator.pop(context);
  }

  Future<void> _showNumberPickerDialog({
    required String title,
    required String unit,
    required double currentValue,
    required double min,
    required double max,
    required double step,
    required ValueChanged<double> onChanged,
  }) async {
    double tempValue = currentValue;
    final int itemCount = ((max - min) / step).round() + 1;
    final int initialIndex = ((currentValue - min) / step).round();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final screenHeight = MediaQuery.of(context).size.height;
        final screenWidth = MediaQuery.of(context).size.width;
        final scrollController = FixedExtentScrollController(
          initialItem: initialIndex,
        );

        return Container(
          margin: EdgeInsets.only(
            left: screenWidth * 0.05,
            right: screenWidth * 0.05,
            top: screenHeight * 0.05,
            bottom: screenHeight * 0.07, // Extra bottom margin
          ),
          decoration: BoxDecoration(
            color: widget.isDarkMode ? Colors.grey[900] : Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                // ignore: deprecated_member_use
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.all(screenWidth * 0.04),
                child: Text(
                  'Select $title',
                  style: TextStyle(
                    fontSize: screenHeight * 0.025,
                    fontWeight: FontWeight.bold,
                    color: widget.isDarkMode ? Colors.white : Colors.black,
                  ),
                ),
              ),
              const Divider(height: 1),
              SizedBox(
                height: screenHeight * 0.3, // 30% of screen height
                child: Stack(
                  children: [
                    Center(
                      child: Container(
                        height: screenHeight * 0.06,
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(
                              color: widget.isDarkMode
                                  ? Colors.grey[700]!
                                  : Colors.grey[300]!,
                              width: 1,
                            ),
                            bottom: BorderSide(
                              color: widget.isDarkMode
                                  ? Colors.grey[700]!
                                  : Colors.grey[300]!,
                              width: 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: screenWidth * 0.5 + screenWidth * 0.04,
                      top: screenHeight * 0.12,
                      child: Text(
                        unit,
                        style: TextStyle(
                          fontSize: screenHeight * 0.02,
                          color: widget.isDarkMode
                              ? Colors.grey[400]
                              : Colors.grey[600],
                        ),
                      ),
                    ),
                    Center(
                      child: SizedBox(
                        width: screenWidth * 0.5,
                        child: ListWheelScrollView.useDelegate(
                          controller: scrollController,
                          itemExtent: screenHeight * 0.06,
                          diameterRatio: 1.5,
                          physics: const FixedExtentScrollPhysics(),
                          onSelectedItemChanged: (index) {
                            tempValue = min + (index * step);
                          },
                          childDelegate: ListWheelChildBuilderDelegate(
                            childCount: itemCount,
                            builder: (context, index) {
                              final value = min + (index * step);
                              final isSelected = value == currentValue;
                              return Center(
                                child: Text(
                                  value.toStringAsFixed(step < 1 ? 1 : 0),
                                  style: TextStyle(
                                    fontSize: isSelected
                                        ? screenHeight * 0.03
                                        : screenHeight * 0.025,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    color: isSelected
                                        ? Colors.orange
                                        : widget.isDarkMode
                                        ? Colors.grey[400]
                                        : Colors.grey[600],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Padding(
                padding: EdgeInsets.all(screenWidth * 0.04),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: screenHeight * 0.02,
                          color: widget.isDarkMode
                              ? Colors.grey[400]
                              : Colors.grey[600],
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        onChanged(tempValue);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        minimumSize: Size(
                          screenWidth * 0.3,
                          screenHeight * 0.06,
                        ),
                      ),
                      child: Text(
                        'Confirm',
                        style: TextStyle(fontSize: screenHeight * 0.02),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final textColor = widget.isDarkMode ? Colors.white : Colors.grey.shade900;
    final backgroundColor = widget.isDarkMode ? Colors.black : Colors.white;
    final cardColor = widget.isDarkMode
        ? Colors.grey.shade800
        : Colors.grey.shade200;

    return Theme(
      data: widget.isDarkMode ? ThemeData.dark() : ThemeData.light(),
      child: Scaffold(
        backgroundColor: backgroundColor,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.arrow_back_ios_rounded,
                        color: textColor,
                        size: screenWidth * 0.05,
                      ),
                      onPressed: _cancelChanges,
                    ),
                    Text(
                      'Target Setting',
                      style: TextStyle(
                        fontSize: screenWidth * 0.05,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildSettingCard(
                  icon: Icons.alt_route,
                  title: 'Distance',
                  value: '${_distance.toStringAsFixed(1)} km',
                  onTap: () => _showNumberPickerDialog(
                    title: 'Distance',
                    unit: 'km',
                    currentValue: _distance,
                    min: 0.0,
                    max: 100.0,
                    step: 0.5,
                    onChanged: (value) => setState(() => _distance = value),
                  ),
                  cardColor: cardColor,
                  textColor: textColor,
                ),
                const SizedBox(height: 16),
                _buildSettingCard(
                  icon: Icons.local_fire_department,
                  title: 'Calories',
                  value: '${_calories.toInt()} kcal',
                  onTap: () => _showNumberPickerDialog(
                    title: 'Calories',
                    unit: 'kcal',
                    currentValue: _calories,
                    min: 0.0,
                    max: 2000.0,
                    step: 10.0,
                    onChanged: (value) => setState(() => _calories = value),
                  ),
                  cardColor: cardColor,
                  textColor: textColor,
                ),
                const Divider(height: 40, thickness: 1),
                _buildSettingCard(
                  icon: Icons.timer,
                  title: 'Workout Duration',
                  value: '${_duration.toInt()} min',
                  onTap: () => _showNumberPickerDialog(
                    title: 'Duration',
                    unit: 'min',
                    currentValue: _duration,
                    min: 0.0,
                    max: 240.0,
                    step: 1.0,
                    onChanged: (value) => setState(() => _duration = value),
                  ),
                  cardColor: cardColor,
                  textColor: textColor,
                ),
                const SizedBox(height: 16),
                _buildSettingCard(
                  icon: Icons.speed,
                  title: 'Target Pace',
                  value:
                      '${_targetMinPace.toStringAsFixed(1)}-${_targetMaxPace.toStringAsFixed(1)} km/h',
                  onTap: () => _showPacePickerDialog(),
                  cardColor: cardColor,
                  textColor: textColor,
                ),
                // const SizedBox(height: 10),
                // Padding(
                //   padding: const EdgeInsets.symmetric(horizontal: 8.0),
                //   child: Text(
                //     'Based on WHO suggestions, it is recommended to do moderate-to-high-intensity exercise 5 times a week, 30 minutes each time.',
                //     style: TextStyle(
                //       color: widget.isDarkMode
                //           ? Colors.grey[400]
                //           : Colors.grey[600],
                //       fontSize: 12,
                //     ),
                //   ),
                // ),
                // TextButton(
                //   onPressed: () {},
                //   child: Text(
                //     'Learn more',
                //     style: TextStyle(color: Colors.orange, fontSize: 12),
                //   ),
                // ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: ElevatedButton(
                          onPressed: _cancelChanges,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: cardColor,
                            foregroundColor: textColor,
                            minimumSize: const Size(150, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text('Cancel'),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: ElevatedButton(
                          onPressed: _saveChanges,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(150, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text('Save'),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showPacePickerDialog() async {
    double tempMinPace = _targetMinPace;
    double tempMaxPace = _targetMaxPace;
    const double minPace = 0.0;
    const double maxPace = 20.0;
    const double step = 0.5;
    final int itemCount = ((maxPace - minPace) / step).round() + 1;
    bool hasShownWarning = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final screenHeight = MediaQuery.of(context).size.height;
        final screenWidth = MediaQuery.of(context).size.width;
        final minScrollController = FixedExtentScrollController(
          initialItem: ((tempMinPace - minPace) / step).round(),
        );
        final maxScrollController = FixedExtentScrollController(
          initialItem: ((tempMaxPace - minPace) / step).round(),
        );

        return Container(
          margin: EdgeInsets.only(
            left: screenWidth * 0.05,
            right: screenWidth * 0.05,
            top: screenHeight * 0.05,
            bottom: screenHeight * 0.07,
          ),
          decoration: BoxDecoration(
            color: widget.isDarkMode ? Colors.grey[900] : Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                // ignore: deprecated_member_use
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.all(screenWidth * 0.04),
                child: Text(
                  'Select Target Pace',
                  style: TextStyle(
                    fontSize: screenHeight * 0.025,
                    fontWeight: FontWeight.bold,
                    color: widget.isDarkMode ? Colors.white : Colors.black,
                  ),
                ),
              ),
              const Divider(height: 1),
              SizedBox(
                height: screenHeight * 0.3,
                child: Row(
                  children: [
                    Expanded(
                      child: _buildPacePicker(
                        controller: minScrollController,
                        unit: 'km/h',
                        currentValue: tempMinPace,
                        minPace: minPace,
                        maxPace: maxPace,
                        step: step,
                        itemCount: itemCount,
                        onChanged: (value) {
                          tempMinPace = value;
                          if (tempMinPace > tempMaxPace && !hasShownWarning) {
                            hasShownWarning = true;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Minimum pace should be ≤ maximum pace',
                                  style: TextStyle(
                                    fontSize: screenHeight * 0.018,
                                  ),
                                ),
                                duration: const Duration(seconds: 2),
                                behavior: SnackBarBehavior.floating,
                                margin: EdgeInsets.only(
                                  bottom: screenHeight * 0.1,
                                  left: screenWidth * 0.05,
                                  right: screenWidth * 0.05,
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                    Text(
                      '-',
                      style: TextStyle(
                        fontSize: screenHeight * 0.03,
                        color: widget.isDarkMode ? Colors.white : Colors.black,
                      ),
                    ),
                    Expanded(
                      child: _buildPacePicker(
                        controller: maxScrollController,
                        unit: 'km/h',
                        currentValue: tempMaxPace,
                        minPace: minPace,
                        maxPace: maxPace,
                        step: step,
                        itemCount: itemCount,
                        onChanged: (value) {
                          tempMaxPace = value;
                          if (tempMaxPace < tempMinPace && !hasShownWarning) {
                            hasShownWarning = true;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Maximum pace should be ≥ minimum pace',
                                  style: TextStyle(
                                    fontSize: screenHeight * 0.018,
                                  ),
                                ),
                                duration: const Duration(seconds: 2),
                                behavior: SnackBarBehavior.floating,
                                margin: EdgeInsets.only(
                                  bottom: screenHeight * 0.1,
                                  left: screenWidth * 0.05,
                                  right: screenWidth * 0.05,
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Padding(
                padding: EdgeInsets.all(screenWidth * 0.04),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: screenHeight * 0.02,
                          color: widget.isDarkMode
                              ? Colors.grey[400]
                              : Colors.grey[600],
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        if (tempMinPace <= tempMaxPace) {
                          setState(() {
                            _targetMinPace = tempMinPace;
                            _targetMaxPace = tempMaxPace;
                          });
                          Navigator.pop(context);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Please make sure min pace ≤ max pace',
                                style: TextStyle(
                                  fontSize: screenHeight * 0.018,
                                ),
                              ),
                              duration: const Duration(seconds: 2),
                              behavior: SnackBarBehavior.floating,
                              margin: EdgeInsets.only(
                                bottom: screenHeight * 0.1,
                                left: screenWidth * 0.05,
                                right: screenWidth * 0.05,
                              ),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        minimumSize: Size(
                          screenWidth * 0.3,
                          screenHeight * 0.06,
                        ),
                      ),
                      child: Text(
                        'Confirm',
                        style: TextStyle(fontSize: screenHeight * 0.02),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPacePicker({
    required FixedExtentScrollController controller,
    required String unit,
    required double currentValue,
    required double minPace,
    required double maxPace,
    required double step,
    required int itemCount,
    required ValueChanged<double> onChanged,
  }) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Stack(
      children: [
        Center(
          child: Container(
            height: screenHeight * 0.06,
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: widget.isDarkMode
                      ? Colors.grey[700]!
                      : Colors.grey[300]!,
                  width: 1,
                ),
                bottom: BorderSide(
                  color: widget.isDarkMode
                      ? Colors.grey[700]!
                      : Colors.grey[300]!,
                  width: 1,
                ),
              ),
            ),
          ),
        ),
        Positioned(
          right: 15,
          top: screenHeight * 0.12,
          child: Text(
            unit,
            style: TextStyle(
              fontSize: screenHeight * 0.02,
              color: widget.isDarkMode ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
        ),
        ListWheelScrollView.useDelegate(
          controller: controller,
          itemExtent: screenHeight * 0.06,
          diameterRatio: 1.5,
          physics: const FixedExtentScrollPhysics(),
          onSelectedItemChanged: (index) {
            final value = (minPace + (index * step)).clamp(minPace, maxPace);
            onChanged(value);
          },
          childDelegate: ListWheelChildBuilderDelegate(
            childCount: itemCount,
            builder: (context, index) {
              final value = minPace + (index * step);
              final isSelected = (value - currentValue).abs() < step / 2;
              return Center(
                child: Text(
                  value.toStringAsFixed(1),
                  style: TextStyle(
                    fontSize: isSelected
                        ? screenHeight * 0.03
                        : screenHeight * 0.025,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: isSelected
                        ? Colors.orange
                        : widget.isDarkMode
                        ? Colors.grey[400]
                        : Colors.grey[600],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSettingCard({
    required IconData icon,
    required String title,
    required String value,
    required VoidCallback onTap,
    required Color cardColor,
    required Color textColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.orange, size: 28),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: textColor, fontSize: 16)),
                Text(
                  value,
                  style: TextStyle(
                    color: Colors.orange,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Icon(Icons.chevron_right, color: textColor),
          ],
        ),
      ),
    );
  }
}
