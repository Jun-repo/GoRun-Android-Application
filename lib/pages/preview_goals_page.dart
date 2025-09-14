// import 'package:flutter/material.dart';
// import 'package:go_run/pages/home_page.dart';

// class PreviewGoalsPage extends StatelessWidget {
//   final double duration;
//   final double distance;
//   final double calories;

//   const PreviewGoalsPage({
//     super.key,
//     required this.duration,
//     required this.distance,
//     required this.calories,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final screenHeight = MediaQuery.of(context).size.height;

//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: Container(
//         constraints: BoxConstraints.expand(
//           height: screenHeight,
//           width: screenWidth,
//         ),
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             colors: [
//               Color.fromARGB(255, 255, 255, 255),
//               Color.fromARGB(82, 255, 137, 26),
//             ],
//           ),
//         ),
//         child: SafeArea(
//           child: Padding(
//             padding: EdgeInsets.all(screenWidth * 0.04),
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.start,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.start,
//                   children: [
//                     IconButton(
//                       icon: Icon(
//                         Icons.arrow_back_ios_rounded,
//                         color: Colors.black,
//                         size: screenHeight * 0.03,
//                       ),
//                       onPressed: () => Navigator.pop(context),
//                     ),
//                     SizedBox(width: screenWidth * 0.02),
//                     Text(
//                       'Goal Preview',
//                       textAlign: TextAlign.center,
//                       style: TextStyle(
//                         fontSize: screenWidth * 0.07,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.black,
//                       ),
//                     ),
//                   ],
//                 ),
//                 SizedBox(height: screenHeight * 0.08),
//                 Text(
//                   'Your Goals',
//                   style: TextStyle(
//                     fontSize: screenWidth * 0.08,
//                     color: Colors.black,
//                   ),
//                 ),
//                 SizedBox(height: screenHeight * 0.03),
//                 _buildGoalCard(
//                   context,
//                   title: 'Duration',
//                   value: duration == 0.0
//                       ? 'Not Set'
//                       : '${duration.toInt()} min',
//                 ),
//                 SizedBox(height: screenHeight * 0.02),
//                 _buildGoalCard(
//                   context,
//                   title: 'Distance',
//                   value: distance == 0.0
//                       ? 'Not Set'
//                       : distance == 21.1
//                       ? 'Half Marathon'
//                       : distance == 42.2
//                       ? 'Full Marathon'
//                       : '${distance.toInt()} km',
//                 ),
//                 SizedBox(height: screenHeight * 0.02),
//                 _buildGoalCard(
//                   context,
//                   title: 'Calories',
//                   value: calories == 0.0
//                       ? 'Not Set'
//                       : '${calories.toInt()} kcal',
//                 ),
//                 Spacer(),
//                 ElevatedButton(
//                   onPressed: () {
//                     Navigator.popUntil(context, (route) => route.isFirst);
//                     Navigator.pushReplacement(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) =>
//                             HomePage(distance: distance.toStringAsFixed(2)),
//                       ),
//                     );
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.orange[600],
//                     foregroundColor: Colors.white,
//                     padding: EdgeInsets.symmetric(
//                       horizontal: screenWidth * 0.2,
//                       vertical: screenHeight * 0.02,
//                     ),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(screenWidth * 0.03),
//                     ),
//                   ),
//                   child: Text(
//                     'Confirm',
//                     style: TextStyle(fontSize: screenWidth * 0.06),
//                   ),
//                 ),
//                 SizedBox(height: screenHeight * 0.02),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildGoalCard(
//     BuildContext context, {
//     required String title,
//     required String value,
//   }) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     return Container(
//       padding: EdgeInsets.all(screenWidth * 0.04),
//       decoration: BoxDecoration(
//         color: Colors.grey[200],
//         borderRadius: BorderRadius.circular(screenWidth * 0.02),
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(
//             title,
//             style: TextStyle(
//               fontSize: screenWidth * 0.05,
//               fontWeight: FontWeight.bold,
//               color: Colors.black,
//             ),
//           ),
//           Text(
//             value,
//             style: TextStyle(fontSize: screenWidth * 0.05, color: Colors.black),
//           ),
//         ],
//       ),
//     );
//   }
// }
