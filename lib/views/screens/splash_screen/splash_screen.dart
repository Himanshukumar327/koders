import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:koders/admin/views/screens/admin_home_screen.dart';
import 'package:koders/controller/auth_controller.dart';
import 'package:koders/theme.dart';
import 'package:koders/views/screens/auth_screen/lgoin_screen.dart';
import 'package:koders/views/screens/home_screen/home_screen.dart';

class SplashScreen extends StatefulWidget {
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnim;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _opacityAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _controller.forward();

    Future.delayed(const Duration(seconds: 3), () async {
      if (AuthController.to.firebaseUser.value != null) {
        // ✅ User is logged in → check role
        final role = await AuthController.to.getUserRole();
        if (role == 'admin') {
          Get.offAll(() => AdminHomeScreen()); // replace with your Admin screen
        } else {
          Get.offAll(() => HomeScreen()); // default to home
        }
      } else {
        // ✅ Not logged in → still go to HomeScreen
        Get.offAll(() => HomeScreen());
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Soft light gray background for neutral look
      backgroundColor: const Color(0xFFF7F7F7),

      body: Center(
        child: FadeTransition(
          opacity: _opacityAnim,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon with soft pastel blue background circle
              Container(
                decoration: BoxDecoration(
                  color: Colors.teal.shade100,
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(20),
                child: Hero(tag: "splash",child: Icon(Icons.event_available, size: 80, color: Colors.teal.shade700)),
              ),
              const SizedBox(height: 24),

              Text(
                "EventEase",
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: Colors.teal.shade700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Book Events Easily",
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.teal.shade600,
                ),
              ),

              const SizedBox(height: 24),

              // Subtle Circular Progress Indicator with matching color
              CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.teal.shade400),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
