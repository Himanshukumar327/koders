import 'package:android/controller/auth_controller.dart';
import 'package:android/views/screens/home_screen/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SignupScreen extends StatelessWidget {
  final _emailController = TextEditingController();
  final _passController = TextEditingController();

  SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Register")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(controller: _emailController, decoration: const InputDecoration(labelText: "Email")),
            const SizedBox(height: 12),
            TextField(controller: _passController, obscureText: true, decoration: const InputDecoration(labelText: "Password")),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                await AuthController.to.register(_emailController.text.trim(), _passController.text.trim());
                if (AuthController.to.isLoggedIn) {
                  Get.offAll(() => HomeScreen());
                }
              },
              child: const Text("Register"),
            ),
          ],
        ),
      ),
    );
  }
}
