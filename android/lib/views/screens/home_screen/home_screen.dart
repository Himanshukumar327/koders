import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controller/auth_controller.dart';
import '../auth_screen/lgoin_screen.dart';
// import '../controllers/auth_controller.dart';
// import 'login_screen.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final user = AuthController.to.firebaseUser.value;
    return Scaffold(
      appBar: AppBar(
        title: const Text("Home"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthController.to.logout();
              Get.offAll(() => LoginScreen());
            },
          )
        ],
      ),
      body: Center(
        child: Text("Welcome ${user?.email ?? ''}"),
      ),
    );
  }
}
