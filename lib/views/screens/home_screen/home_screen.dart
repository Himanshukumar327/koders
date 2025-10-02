import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:koders/controller/auth_controller.dart';
import 'package:koders/controller/event_controller/event_controller.dart';
import 'package:koders/model/event_model.dart';
import 'package:koders/views/event_screen/event_details_screen.dart';
import 'package:koders/views/event_screen/my_booking_screen.dart';
import 'package:koders/views/screens/auth_screen/lgoin_screen.dart';

class HomeScreen extends StatelessWidget {
  final eventController = Get.put(EventController());
  HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthController.to.firebaseUser.value;
    return Scaffold(
      appBar: AppBar(
        title: Text("Events",
          style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w500,
              fontSize: 24
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final user = AuthController.to.firebaseUser.value;

              if (user == null) {
                // 🔴 user login nahi hai → sidha login screen bhejo
                Get.offAll(() => LoginScreen());
                return;
              }

              // ✅ user login hai → logout confirm dialog dikhाओ
              final shouldLogout = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('Logout', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                  content: Text('Are you sure you want to logout?', style: GoogleFonts.poppins()),
                  actions: [
                    TextButton(
                      child: Text('Cancel', style: GoogleFonts.poppins()),
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      child: Text('Logout', style: GoogleFonts.poppins(color: Colors.white)),
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
                  ],
                ),
              );

              if (shouldLogout == true) {
                AuthController.to.logout();
                Get.offAll(() => LoginScreen());
              }
            },
          ),

        ],
      ),
      body: StreamBuilder<List<EventModel>>(
        stream: eventController.eventsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final events = snapshot.data ?? [];

          if (events.isEmpty) {
            return const Center(child: Text("No events found"));
          }

          return ListView.builder(
            physics: const BouncingScrollPhysics(),
            itemCount: events.length,
            itemBuilder: (ctx, i) {
              final e = events[i];

              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.2),
                      spreadRadius: 2,
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
// Event click
                  onTap: () {
                    if (user == null) {
                      // agar login nahi hai → direct EventDetailScreen bhej do bina uid
                      Get.to(() => EventDetailScreen(event: e, userId: ""));
                    } else {
                      // login hai → uid pass karo
                      Get.to(() => EventDetailScreen(event: e, userId: user.uid));
                    }
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                        child: SizedBox(
                          height: 180,
                          width: double.infinity,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Image.network(
                                e.imageUrl,
                                height: 180,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                loadingBuilder: (context, child, loadingProgress) {
                                  if (loadingProgress == null) {
                                    // Image loaded
                                    return child;
                                  } else {
                                    // While loading show spinner
                                    return Container(
                                      height: 180,
                                      width: double.infinity,
                                      color: Colors.grey[300],
                                      child: const Center(child: CircularProgressIndicator()),
                                    );
                                  }
                                },
                                errorBuilder: (context, error, stackTrace) => Container(
                                  height: 180,
                                  color: Colors.grey[300],
                                  child: const Center(child: Icon(Icons.broken_image, size: 60)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              e.title,
                              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              "${e.location} • ${e.date.toLocal().toString().split(" ")[0]}",
                              style: GoogleFonts.poppins(color: Colors.black54),
                            ),
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: e.status == "Upcoming"
                                      ? Colors.green[100]
                                      : e.status == "Ongoing"
                                      ? Colors.orange[100]
                                      : Colors.red[100],
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  e.status,
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.bold,
                                    color: e.status == "Upcoming"
                                        ? Colors.green
                                        : e.status == "Ongoing"
                                        ? Colors.orange
                                        : Colors.red,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (user == null) {
            // login nahi hai → BookingsScreen bhej do bina uid
            Get.to(() => BookingsScreen(userId: ""));
          } else {
            Get.to(() => BookingsScreen(userId: user.uid));
          }
        },
        label: Text("My Bookings", style: GoogleFonts.poppins(color: Colors.white)),
        icon: const Icon(Icons.book, color: Colors.white),
        backgroundColor: Colors.teal,
      ),

    );
  }
}
