import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'wrapper.dart';
import 'login.dart';
import 'signup.dart';
import 'verifyemail.dart';
import 'forgot.dart';
import 'home.dart';
import 'splash_screen.dart';
import 'onboarding_screen.dart';
import 'gender_select.dart';
import 'age_select.dart';
import 'weight_select.dart';
import 'goal_select.dart';
import 'dashboard_page.dart';
import 'ble_controller.dart';
import 'ble_data_screen.dart';
import 'ble_scanner_page.dart';
import 'pre_workout.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  Get.put(BleController());
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Dumbbells App',
      debugShowCheckedModeBanner: false,
      initialRoute: '/splash', // ✅ Start here first
      routes: {
        '/splash': (context) => SplashScreen(),
        '/onboarding': (context) => OnboardingScreen(),
        '/login': (context) => const Login(),
        '/signup': (context) => const Signup(),
        '/verify': (context) => const VerifyEmailPage(),
        '/forgot': (context) => const Forgot(),
        '/home': (context) => const HomePage(),
        '/gender': (context) => const GenderSelectionPage(),
        '/age': (context) => const AgeSelectionPage(),
        '/weight': (context) => const WeightSelectionPage(),
        '/goal': (context) => const GoalSelectionPage(),
        '/dashboard': (context) => const WorkoutOptionsPage(),
        '/scanner': (context) => const BleScannerPage(),
        '/bledata': (context) => BleDataScreen(device: Get.arguments),
        '/preworkout': (context) => const PreWorkoutVideosPage(),
      },
    );
  }
}
