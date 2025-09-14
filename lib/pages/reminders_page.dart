import 'dart:core';

import 'package:flutter/material.dart';
import 'package:go_run/models/reminders.dart';
import 'package:go_run/services/notification_service.dart';
import 'package:go_run/utils/reminder_database_helper.dart';

class RemindersPage extends StatefulWidget {
  final bool isDarkMode;
  const RemindersPage({super.key, required this.isDarkMode});

  @override
  State<RemindersPage> createState() => _RemindersPageState();
}

class _RemindersPageState extends State<RemindersPage> {
  late Reminder _currentReminder;
  final NotificationService _notificationService = NotificationService();
  final ReminderDatabaseHelper _dbHelper = ReminderDatabaseHelper.instance;

  @override
  void initState() {
    super.initState();
    // Get current day (0 = Sunday, 1 = Monday, etc.)
    final currentDay = DateTime.now().weekday % 7;
    _currentReminder = Reminder(
      time: const TimeOfDay(hour: 8, minute: 0),
      days: List.generate(7, (index) => index == currentDay),
      repeatWeekly: true, // Always repeat weekly
    );
    _loadReminders();
  }

  Future<void> _loadReminders() async {
    final reminders = await _dbHelper.getReminders();
    if (reminders.isNotEmpty) {
      setState(() {
        _currentReminder = reminders.first;
      });
    }
  }

  Future<void> _pickTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _currentReminder.time,
      builder: (context, child) {
        return Theme(
          data: widget.isDarkMode
              ? ThemeData.dark().copyWith(
                  colorScheme: const ColorScheme.dark(
                    primary: Colors.orange,
                    onPrimary: Colors.white,
                    surface: Color.fromARGB(255, 35, 35, 35),
                    onSurface: Colors.white,
                  ),
                  timePickerTheme: const TimePickerThemeData(
                    dialHandColor: Colors.orange,
                    hourMinuteTextColor: Colors.white,
                    hourMinuteColor: Color.fromARGB(96, 255, 153, 0),
                    dayPeriodColor: Colors.orange,
                    dayPeriodTextColor: Colors.white,
                  ),
                )
              : ThemeData.light().copyWith(
                  colorScheme: const ColorScheme.light(
                    primary: Colors.orange,
                    onPrimary: Colors.black,
                    surface: Colors.white,
                    onSurface: Colors.black,
                  ),
                  timePickerTheme: const TimePickerThemeData(
                    dialHandColor: Colors.orange,
                    hourMinuteTextColor: Colors.black,
                    hourMinuteColor: Color.fromARGB(96, 255, 153, 0),
                    dayPeriodColor: Colors.orange,
                    dayPeriodTextColor: Colors.black,
                  ),
                ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _currentReminder = _currentReminder.copyWith(time: picked);
      });
    }
  }

  // Generate a valid 32-bit integer ID for notifications
  int _generateNotificationId() {
    // Use a simple hash of the current timestamp to keep it within 32-bit range
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return timestamp.hashCode & 0x7FFFFFFF; // Ensure positive 32-bit integer
  }

  Future<void> _saveReminder() async {
    if (_currentReminder.days.every((day) => !day)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one day')),
      );
      return;
    }

    try {
      // Assign a valid notification ID to the reminder
      final reminderWithId = _currentReminder.copyWith(
        id: _currentReminder.id ?? _generateNotificationId(),
      );

      await _notificationService.scheduleReminder(reminderWithId);

      if (mounted) {
        await _loadReminders(); // refresh from DB
        if (mounted) {
          // Show bottom sheet
          showModalBottomSheet(
            context: context,
            backgroundColor: widget.isDarkMode
                ? const Color.fromARGB(255, 48, 48, 48)
                : const Color.fromARGB(255, 200, 200, 200),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            builder: (context) {
              return Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 55,
                      backgroundColor: widget.isDarkMode
                          ? Colors.grey[900]
                          : Colors.white,
                      child: const Icon(
                        Icons.check_rounded,
                        color: Colors.orange,
                        size: 55,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Congratulations!',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: widget.isDarkMode ? Colors.white : Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Your workout reminder has been set successfully.',
                      style: TextStyle(
                        fontSize: 16,
                        color: widget.isDarkMode
                            ? Colors.white70
                            : Colors.black54,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context); // Close bottom sheet
                          Navigator.pop(context); // Navigate back to settings
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text(
                          'Go Back',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(height: 26),
                  ],
                ),
              );
            },
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error saving reminder: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final textColor = widget.isDarkMode ? Colors.white : Colors.black;
    final backgroundColor = widget.isDarkMode ? Colors.black : Colors.white;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(size.width * 0.04),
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
                          onPressed: () => Navigator.pop(context),
                        ),
                        Text(
                          'Workout Reminders',
                          style: TextStyle(
                            fontSize: screenWidth * 0.05,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: size.height * 0.02),
                    // Time Picker
                    ListTile(
                      title: Text('Time', style: TextStyle(color: textColor)),
                      subtitle: Text(
                        _currentReminder.time.format(context),
                        style: const TextStyle(
                          color: Colors.orange,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.access_time,
                        color: Colors.orange,
                      ),
                      onTap: _pickTime,
                    ),
                    SizedBox(height: size.height * 0.02),
                    // Days Selection
                    Text('Select Days', style: TextStyle(color: textColor)),
                    SizedBox(height: size.height * 0.01),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(7, (index) {
                        return ChoiceChip(
                          label: Text(
                            [
                              'Sun',
                              'Mon',
                              'Tue',
                              'Wed',
                              'Thu',
                              'Fri',
                              'Sat',
                            ][index],
                            style: TextStyle(
                              color: _currentReminder.days[index]
                                  ? Colors.white
                                  : textColor,
                              fontSize: 16,
                            ),
                          ),
                          selected: _currentReminder.days[index],
                          selectedColor: Colors.orange,
                          onSelected: (selected) {
                            setState(() {
                              final newDays = List.of(_currentReminder.days);
                              newDays[index] = selected;
                              _currentReminder = _currentReminder.copyWith(
                                days: newDays,
                              );
                            });
                          },
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          labelPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                          ),
                          materialTapTargetSize: MaterialTapTargetSize.padded,
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
            // Save Button and Description fixed at the bottom
            Padding(
              padding: EdgeInsets.all(size.width * 0.04),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saveReminder,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        padding: EdgeInsets.symmetric(
                          vertical: size.height * 0.02,
                        ),
                      ),
                      child: Text(
                        'Set Reminder',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: size.width * 0.05,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: size.height * 0.02),
                  Text(
                    'Select the days you want your workout reminder to repeat every week.',
                    style: TextStyle(
                      color: widget.isDarkMode
                          ? Colors.white70
                          : Colors.black54,
                      fontSize: size.width * 0.03,
                    ),
                  ),
                  SizedBox(height: size.height * 0.03),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
