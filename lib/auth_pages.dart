// import 'package:flutter/material.dart';
// import 'package:email_otp/email_otp.dart';
// import 'package:go_run/pages/home_page.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:device_info_plus/device_info_plus.dart';
// import 'package:in_app_purchase/in_app_purchase.dart';

// class LoginPage extends StatefulWidget {
//   const LoginPage({super.key});

//   @override
//   LoginPageState createState() => LoginPageState();
// }

// class LoginPageState extends State<LoginPage> {
//   final _emailController = TextEditingController();
//   final _otpController = TextEditingController();
//   final supabase = Supabase.instance.client;
//   final storage = const FlutterSecureStorage();
//   final deviceInfo = DeviceInfoPlugin();
//   final emailOTP = EmailOTP();
//   bool _isOtpSent = false;
//   bool _isLoading = false;
//   String? _errorMessage;

//   @override
//   void dispose() {
//     _emailController.dispose();
//     _otpController.dispose();
//     super.dispose();
//   }

//   Future<void> _sendOtp() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });

//     try {
//       final email = _emailController.text.trim();
//       if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
//         setState(() {
//           _errorMessage = 'Please enter a valid email address';
//           _isLoading = false;
//         });
//         return;
//       }

//       await EmailOTP.sendOTP(email: email);
//       setState(() {
//         _isOtpSent = true;
//         _isLoading = false;
//       });
//     } catch (e) {
//       setState(() {
//         _errorMessage = 'Failed to send OTP: $e';
//         _isLoading = false;
//       });
//     }
//   }

//   Future<void> _verifyOtpAndLogin() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });

//     try {
//       final email = _emailController.text.trim();
//       final otp = _otpController.text.trim();

//       if (!EmailOTP.verifyOTP(otp: otp)) {
//         setState(() {
//           _errorMessage = 'Invalid OTP';
//           _isLoading = false;
//         });
//         return;
//       }

//       // Get device ID
//       final androidInfo = await deviceInfo.androidInfo;
//       final deviceId = androidInfo.id;

//       // Check if user exists
//       final response = await supabase
//           .from('users')
//           .select()
//           .eq('email', email)
//           .eq('email_verified', true)
//           .maybeSingle();

//       String userId;
//       if (response == null) {
//         // New user with email: Create user with verified email
//         final newUser = await supabase
//             .from('users')
//             .insert({
//               'device_id': deviceId,
//               'email': email,
//               'email_verified': true,
//               'created_at': DateTime.now().toIso8601String(),
//               'trial_start': DateTime.now().toIso8601String(),
//               'trial_end': DateTime.now()
//                   .add(const Duration(days: 7))
//                   .toIso8601String(),
//               'subscription_status': 'trial',
//               'last_sync': DateTime.now().toIso8601String(),
//             })
//             .select('id')
//             .single();
//         userId = newUser['id'].toString();
//       } else {
//         // Existing user: Update device_id to enforce single-device access
//         userId = response['id'].toString();
//         await supabase
//             .from('users')
//             .update({
//               'device_id': deviceId,
//               'last_sync': DateTime.now().toIso8601String(),
//             })
//             .eq('id', userId);
//       }

//       // Store user data locally
//       await storage.write(key: 'user_id', value: userId);
//       await storage.write(key: 'device_id', value: deviceId);
//       await storage.write(key: 'email', value: email);
//       await storage.write(
//         key: 'trial_start',
//         value: DateTime.now().toIso8601String(),
//       );
//       await storage.write(
//         key: 'trial_end',
//         value: DateTime.now().add(const Duration(days: 7)).toIso8601String(),
//       );

//       // Check subscription status
//       final subResponse = await supabase
//           .from('subscriptions')
//           .select()
//           .eq('user_id', userId)
//           .eq('status', 'active')
//           .maybeSingle();

//       if (subResponse != null) {
//         // Active subscription: Go to HomePage
//         if (mounted) {
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (_) => const HomePage()),
//           );
//         }
//       } else {
//         // No active subscription: Check trial status
//         final trialEndStr = await storage.read(key: 'trial_end');
//         final trialEnd = trialEndStr != null
//             ? DateTime.parse(trialEndStr)
//             : DateTime.now();
//         if (trialEnd.isBefore(DateTime.now())) {
//           // Trial expired: Go to SubscriptionPage
//           if (mounted) {
//             Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(builder: (_) => const SubscriptionPage()),
//             );
//           }
//         } else {
//           // Trial active: Go to HomePage
//           if (mounted) {
//             Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(builder: (_) => const HomePage()),
//             );
//           }
//         }
//       }
//     } catch (e) {
//       setState(() {
//         _errorMessage = 'Login failed: $e';
//         _isLoading = false;
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Login to GORUN')),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             TextField(
//               controller: _emailController,
//               decoration: InputDecoration(
//                 labelText: 'Gmail Address',
//                 errorText: _errorMessage,
//               ),
//               keyboardType: TextInputType.emailAddress,
//             ),
//             const SizedBox(height: 16),
//             if (_isOtpSent)
//               TextField(
//                 controller: _otpController,
//                 decoration: const InputDecoration(labelText: 'Enter OTP'),
//                 keyboardType: TextInputType.number,
//               ),
//             const SizedBox(height: 16),
//             _isLoading
//                 ? const CircularProgressIndicator()
//                 : ElevatedButton(
//                     onPressed: _isOtpSent ? _verifyOtpAndLogin : _sendOtp,
//                     child: Text(_isOtpSent ? 'Verify OTP' : 'Send OTP'),
//                   ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class SubscriptionPage extends StatefulWidget {
//   const SubscriptionPage({super.key});

//   @override
//   SubscriptionPageState createState() => SubscriptionPageState();
// }

// class SubscriptionPageState extends State<SubscriptionPage> {
//   final InAppPurchase _inAppPurchase = InAppPurchase.instance;
//   final supabase = Supabase.instance.client;
//   final storage = const FlutterSecureStorage();
//   List<ProductDetails> _products = [];
//   bool _isLoading = true;
//   String? _errorMessage;

//   @override
//   void initState() {
//     super.initState();
//     _initStore();
//   }

//   Future<void> _initStore() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });

//     try {
//       final bool available = await _inAppPurchase.isAvailable();
//       if (!available) {
//         setState(() {
//           _errorMessage = 'In-app purchases not available';
//           _isLoading = false;
//         });
//         return;
//       }

//       // Define product IDs for monthly and annual subscriptions
//       const Set<String> productIds = {'monthly_sub', 'annual_sub'};
//       final ProductDetailsResponse response = await _inAppPurchase
//           .queryProductDetails(productIds);

//       if (response.notFoundIDs.isNotEmpty) {
//         setState(() {
//           _errorMessage = 'Some products not found';
//           _isLoading = false;
//         });
//         return;
//       }

//       setState(() {
//         _products = response.productDetails;
//         _isLoading = false;
//       });

//       // Listen for purchases
//       _inAppPurchase.purchaseStream.listen((List<PurchaseDetails> purchases) {
//         _handlePurchaseUpdates(purchases);
//       });
//     } catch (e) {
//       setState(() {
//         _errorMessage = 'Failed to load subscriptions: $e';
//         _isLoading = false;
//       });
//     }
//   }

//   Future<void> _handlePurchaseUpdates(List<PurchaseDetails> purchases) async {
//     for (final purchase in purchases) {
//       if (purchase.status == PurchaseStatus.purchased ||
//           purchase.status == PurchaseStatus.restored) {
//         // Verify purchase with Supabase Edge Function
//         final userId = await storage.read(key: 'user_id');
//         final response = await supabase.functions.invoke(
//           'verify-purchase',
//           body: {
//             'purchase_token': purchase.verificationData.serverVerificationData,
//             'product_id': purchase.productID,
//           },
//         );

//         if (response.status == 200) {
//           // Store purchase in Supabase
//           final expiryDate = purchase.productID.contains('monthly')
//               ? DateTime.now().add(const Duration(days: 30))
//               : DateTime.now().add(const Duration(days: 365));
//           await supabase.from('subscriptions').insert({
//             'user_id': userId,
//             'product_id': purchase.productID,
//             'subscription_type': purchase.productID.contains('monthly')
//                 ? 'monthly'
//                 : 'annual',
//             'purchase_token': purchase.verificationData.serverVerificationData,
//             'purchase_date': DateTime.now().toIso8601String(),
//             'expiry_date': expiryDate.toIso8601String(),
//             'status': 'active',
//             'auto_renew': true,
//           });

//           // Update user subscription status
//           await supabase
//               .from('users')
//               .update({
//                 'subscription_status': 'active',
//                 'subscription_start': DateTime.now().toIso8601String(),
//                 'subscription_end': expiryDate.toIso8601String(),
//                 'last_sync': DateTime.now().toIso8601String(),
//               })
//               .eq('id', userId!);

//           // Complete purchase
//           if (purchase.pendingCompletePurchase) {
//             await _inAppPurchase.completePurchase(purchase);
//           }

//           // Navigate to HomePage
//           if (mounted) {
//             Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(builder: (_) => const HomePage()),
//             );
//           }
//         } else {
//           setState(() {
//             _errorMessage = 'Purchase verification failed';
//           });
//         }
//       } else if (purchase.status == PurchaseStatus.error) {
//         setState(() {
//           _errorMessage = 'Purchase error: ${purchase.error?.message}';
//         });
//       }
//     }
//   }

//   Future<void> _buyProduct(ProductDetails product) async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });

//     try {
//       final PurchaseParam purchaseParam = PurchaseParam(
//         productDetails: product,
//       );
//       await _inAppPurchase.buyNonConsumable(purchaseParam: purchaseParam);
//     } catch (e) {
//       setState(() {
//         _errorMessage = 'Failed to initiate purchase: $e';
//         _isLoading = false;
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Subscribe to GORUN')),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : Padding(
//               padding: const EdgeInsets.all(16.0),
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const Text(
//                     'Choose Your Subscription Plan',
//                     style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
//                     textAlign: TextAlign.center,
//                   ),
//                   const SizedBox(height: 16),
//                   if (_errorMessage != null)
//                     Text(
//                       _errorMessage!,
//                       style: const TextStyle(color: Colors.red),
//                       textAlign: TextAlign.center,
//                     ),
//                   const SizedBox(height: 16),
//                   ..._products.map(
//                     (product) => Padding(
//                       padding: const EdgeInsets.symmetric(vertical: 8.0),
//                       child: ElevatedButton(
//                         onPressed: () => _buyProduct(product),
//                         child: Text(
//                           '${product.title}: ${product.price} / ${product.id.contains('monthly') ? 'Month' : 'Year'}',
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//     );
//   }
// }

// import 'package:email_otp/email_otp.dart';
// import 'package:flutter/material.dart';
// import 'package:go_run/auth_pages.dart';
// import 'package:go_run/pages/home_page.dart';
// import 'package:go_run/services/notification_service.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:timezone/data/latest.dart' as tz;
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:device_info_plus/device_info_plus.dart';

// final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
//     FlutterLocalNotificationsPlugin();

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Supabase.initialize(
//     url: 'https://hwqogfmpayloarsshsxe.supabase.co',
//     anonKey:
//         'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imh3cW9nZm1wYXlsb2Fyc3Noc3hlIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTQ4NjczMTEsImV4cCI6MjA3MDQ0MzMxMX0.4V2Ar9ZE6ZBkPq4_EMJuEn3SMb1Cd53x9u2zpgpXxNo',
//   );

//   // Gmail OTP configuration
//   EmailOTP.config(
//     appName: 'QNav',
//     otpType: OTPType.numeric,
//     otpLength: 6,
//     emailTheme: EmailTheme.v5,
//   );

//   EmailOTP.setSMTP(
//     host: 'smtp.gmail.com',
//     emailPort: EmailPort.port587,
//     secureType: SecureType.tls,
//     username: 'amasanamadeo.third@gmail.com',
//     password: 'awgrgqeyyknqeijp',
//   );

//   EmailOTP.setTemplate(
//     template: '''
//   <div style="background-color: #f4f4f4; padding: 20px; font-family: Arial, sans-serif;">
//     <div style="background-color: #fff; padding: 20px; border-radius: 10px; box-shadow: 0 0 10px rgba(0, 0, 0, 0.1);">
//       <h1 style="color: #333;">{{appName}}</h1>
//       <p style="color: #333;">Your OTP is <strong>{{otp}}</strong></p>
//       <p style="color: #333;">This OTP is valid for 5 minutes.</p>
//       <p style="color: #333;">Thank you for using our service.</p>
//     </div>
//   </div>
//   ''',
//   );

//   await initAppDefaults();

//   // Force portrait mode
//   SystemChrome.setPreferredOrientations([
//     DeviceOrientation.portraitUp,
//     DeviceOrientation.portraitDown,
//   ]);

//   // Set fullscreen mode
//   SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
//   // Initialize timezone
//   tz.initializeTimeZones();
//   // Initialize Notification Service
//   await NotificationService().init();
//   // Android settings
//   const AndroidInitializationSettings androidInitSettings =
//       AndroidInitializationSettings('@mipmap/ic_launcher');

//   // iOS settings
//   const DarwinInitializationSettings iosInitSettings =
//       DarwinInitializationSettings();

//   // Combine settings
//   const InitializationSettings initSettings = InitializationSettings(
//     android: androidInitSettings,
//     iOS: iosInitSettings,
//   );

//   await flutterLocalNotificationsPlugin.initialize(initSettings);

//   runApp(const GoRunApp());
// }

// Future<void> initAppDefaults() async {
//   final prefs = await SharedPreferences.getInstance();
//   await prefs.setBool(
//     'voiceBroadcast',
//     prefs.getBool('voiceBroadcast') ?? true,
//   );
//   await prefs.setBool(
//     'vibrationAlert',
//     prefs.getBool('vibrationAlert') ?? true,
//   );
// }

// class GoRunApp extends StatelessWidget {
//   const GoRunApp({super.key});

//   // Helper method to set system UI overlay style
//   static void setSystemUIOverlayStyle(BuildContext context) {
//     final brightness = Theme.of(context).brightness;
//     SystemChrome.setSystemUIOverlayStyle(
//       SystemUiOverlayStyle(
//         systemNavigationBarColor: Colors.transparent,
//         systemNavigationBarIconBrightness: brightness == Brightness.dark
//             ? Brightness.light
//             : Brightness.dark,
//         statusBarColor: Colors.transparent,
//         statusBarIconBrightness: brightness == Brightness.dark
//             ? Brightness.light
//             : Brightness.dark,
//         systemNavigationBarContrastEnforced: false,
//         systemStatusBarContrastEnforced: false,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData.light().copyWith(
//         // Your light theme settings
//       ),
//       darkTheme: ThemeData.dark().copyWith(
//         // Your dark theme settings
//       ),
//       themeMode: ThemeMode.system,
//       home:
//           const AuthCheckPage(), // Start with AuthCheckPage to determine user status
//     );
//   }
// }

// // Page to check user status and navigate accordingly
// class AuthCheckPage extends StatefulWidget {
//   const AuthCheckPage({super.key});

//   @override
//   AuthCheckPageState createState() => AuthCheckPageState();
// }

// class AuthCheckPageState extends State<AuthCheckPage> {
//   final supabase = Supabase.instance.client;
//   final storage = const FlutterSecureStorage();
//   final deviceInfo = DeviceInfoPlugin();

//   @override
//   void initState() {
//     super.initState();
//     _checkUserStatus();
//   }

//   Future<void> _checkUserStatus() async {
//     // Get device ID
//     final androidInfo = await deviceInfo.androidInfo;
//     final deviceId = androidInfo.id;

//     // Check local storage for user_id
//     final userId = await storage.read(key: 'user_id');
//     final localDeviceId = await storage.read(key: 'device_id');

//     if (userId == null || localDeviceId == null) {
//       // New user: Create local account and navigate to TrialInfoPage
//       final newUserId = await _createNewUser(deviceId);
//       await storage.write(key: 'user_id', value: newUserId);
//       await storage.write(key: 'device_id', value: deviceId);
//       final trialStart = DateTime.now();
//       final trialEnd = trialStart.add(const Duration(days: 7));
//       await storage.write(
//         key: 'trial_start',
//         value: trialStart.toIso8601String(),
//       );
//       await storage.write(key: 'trial_end', value: trialEnd.toIso8601String());
//       if (mounted) {
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (_) => const TrialInfoPage()),
//         );
//       }
//       return;
//     }

//     // Existing user: Check device_id match and trial/subscription status
//     final response = await supabase
//         .from('users')
//         .select()
//         .eq('id', userId)
//         .eq('device_id', localDeviceId)
//         .maybeSingle();

//     if (response == null) {
//       // Device mismatch: Clear local storage and prompt re-login
//       await storage.deleteAll();
//       if (mounted) {
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (_) => const LoginPage()),
//         );
//       }
//       return;
//     }

//     // Check trial and subscription status
//     final trialStartStr = await storage.read(key: 'trial_start');
//     final trialEndStr = await storage.read(key: 'trial_end');
//     final trialStart = trialStartStr != null
//         ? DateTime.parse(trialStartStr)
//         : null;
//     final trialEnd = trialEndStr != null ? DateTime.parse(trialEndStr) : null;
//     final now = DateTime.now();

//     // Check subscription status
//     final subResponse = await supabase
//         .from('subscriptions')
//         .select()
//         .eq('user_id', userId)
//         .eq('status', 'active')
//         .maybeSingle();

//     if (subResponse != null) {
//       // Active subscription: Go to HomePage
//       if (mounted) {
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (_) => const HomePage()),
//         );
//       }
//       return;
//     }

//     if (trialStart != null && trialEnd != null) {
//       final daysUsed = now.difference(trialStart).inDays;
//       if (now.isBefore(trialEnd) && daysUsed >= 6) {
//         // Trial has 6+ days used: Show TrialReminderPage
//         if (mounted) {
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(
//               builder: (_) => TrialReminderPage(trialEnd: trialEnd),
//             ),
//           );
//         }
//       } else if (now.isBefore(trialEnd)) {
//         // Trial has < 6 days used: Go to HomePage
//         if (mounted) {
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (_) => const HomePage()),
//           );
//         }
//       } else {
//         // Trial expired: Go to SubscriptionPage
//         if (mounted) {
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (_) => const SubscriptionPage()),
//           );
//         }
//       }
//     } else {
//       // Fallback: Go to HomePage (e.g., if trial data is missing)
//       if (mounted) {
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (_) => const HomePage()),
//         );
//       }
//     }
//   }

//   Future<String> _createNewUser(String deviceId) async {
//     final response = await supabase
//         .from('users')
//         .insert({
//           'device_id': deviceId,
//           'created_at': DateTime.now().toIso8601String(),
//           'trial_start': DateTime.now().toIso8601String(),
//           'trial_end': DateTime.now()
//               .add(const Duration(days: 7))
//               .toIso8601String(),
//           'subscription_status': 'trial',
//           'last_sync': DateTime.now().toIso8601String(),
//         })
//         .select('id')
//         .single();
//     return response['id'].toString();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return const Scaffold(body: Center(child: CircularProgressIndicator()));
//   }
// }

// // Page for new users to explain the 7-day trial
// class TrialInfoPage extends StatelessWidget {
//   const TrialInfoPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Welcome to GoRun')),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             const Text(
//               'Enjoy a 7-Day Free Trial!',
//               style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
//               textAlign: TextAlign.center,
//             ),
//             const SizedBox(height: 16),
//             const Text(
//               'Explore all features of GoRun for 7 days. You’ll be reminded after 6 days to subscribe to continue using the app.',
//               style: TextStyle(fontSize: 16),
//               textAlign: TextAlign.center,
//             ),
//             const SizedBox(height: 32),
//             ElevatedButton(
//               onPressed: () async {
//                 // Show agreement dialog
//                 final agreed = await showDialog<bool>(
//                   context: context,
//                   builder: (context) => AlertDialog(
//                     title: const Text('User Agreement'),
//                     content: const SingleChildScrollView(
//                       child: Text(
//                         'By continuing, you agree to our Terms of Service and Privacy Policy.\n\n'
//                         'Terms of Service:\n'
//                         '- You are granted a 7-day free trial.\n'
//                         '- After the trial, a subscription is required.\n'
//                         '- Your data will be stored securely.\n\n'
//                         'Privacy Policy:\n'
//                         '- We collect minimal data for app functionality.\n'
//                         '- Your email and device ID are used for account management.\n'
//                         '- Data is synced to our secure servers when online.',
//                       ),
//                     ),
//                     actions: [
//                       TextButton(
//                         onPressed: () => Navigator.pop(context, false),
//                         child: const Text('Decline'),
//                       ),
//                       TextButton(
//                         onPressed: () => Navigator.pop(context, true),
//                         child: const Text('Accept'),
//                       ),
//                     ],
//                   ),
//                 );

//                 if (agreed == true) {
//                   // Navigate to HomePage
//                   Navigator.pushReplacement(
//                     // ignore: use_build_context_synchronously
//                     context,
//                     MaterialPageRoute(builder: (_) => const HomePage()),
//                   );
//                   // Schedule notification for day 6
//                   final trialStartStr = await const FlutterSecureStorage().read(
//                     key: 'trial_start',
//                   );
//                   if (trialStartStr != null) {
//                     final trialStart = DateTime.parse(trialStartStr);
//                     final reminderDate = trialStart.add(
//                       const Duration(days: 6),
//                     );
//                     await NotificationService().scheduleTrialNotification(
//                       id: 1,
//                       title: 'Trial Reminder',
//                       body:
//                           'Your 7-day free trial ends soon! Subscribe to continue using GORUN.',
//                       scheduledDate: reminderDate,
//                     );
//                   }
//                 }
//               },
//               child: const Text('Start Free Trial'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // Page for existing users with 6+ days trial used
// class TrialReminderPage extends StatelessWidget {
//   final DateTime trialEnd;

//   const TrialReminderPage({super.key, required this.trialEnd});

//   @override
//   Widget build(BuildContext context) {
//     final now = DateTime.now();
//     final remainingTime = trialEnd.difference(now);
//     final remainingDays = remainingTime.inDays;
//     final remainingHours = remainingTime.inHours % 24;

//     return Scaffold(
//       appBar: AppBar(title: const Text('Trial Reminder')),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             const Text(
//               'Your Free Trial is Almost Over!',
//               style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
//               textAlign: TextAlign.center,
//             ),
//             const SizedBox(height: 16),
//             Text(
//               remainingTime.isNegative
//                   ? 'Your trial has expired.'
//                   : 'Remaining: $remainingDays days, $remainingHours hours',
//               style: const TextStyle(fontSize: 16),
//               textAlign: TextAlign.center,
//             ),
//             const SizedBox(height: 32),
//             ElevatedButton(
//               onPressed: () {
//                 if (remainingTime.isNegative) {
//                   // Trial expired: Go to SubscriptionPage
//                   Navigator.pushReplacement(
//                     context,
//                     MaterialPageRoute(builder: (_) => const SubscriptionPage()),
//                   );
//                 } else {
//                   // Trial active: Go to HomePage
//                   Navigator.pushReplacement(
//                     context,
//                     MaterialPageRoute(builder: (_) => const HomePage()),
//                   );
//                 }
//               },
//               child: Text(
//                 remainingTime.isNegative ? 'Subscribe Now' : 'Continue to App',
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
