import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:koders/theme.dart';
import 'package:koders/views/screens/splash_screen/splash_screen.dart';

import 'controller/auth_controller.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  Get.put(AuthController()); // AuthController inject कर दिया
  runApp(const EventEaseApp());
}

class EventEaseApp extends StatelessWidget {
  const EventEaseApp({super.key});
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'EventEase',
      theme: AppTheme.lightTheme,
      home: SplashScreen(),
      // getPages: [
      //   GetPage(name: '/login', page: () => LoginScreen()),
      //   GetPage(name: '/register', page: () => RegisterScreen()),
      //   GetPage(name: '/home', page: () => HomeScreen()),
      // ],
    );
  }
}
