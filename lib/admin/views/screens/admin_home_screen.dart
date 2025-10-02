import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:koders/admin/views/screens/admin_upload_screen.dart';
import 'package:koders/views/screens/auth_screen/lgoin_screen.dart';

import '../../../controller/event_controller/event_controller.dart';
// import '../../controller/event_controller/event_co.ntroller.dart';

class AdminHomeScreen extends StatelessWidget {
  AdminHomeScreen({super.key});

  final controller = Get.put(EventController());

  String formatDate(String isoString) {
    final date = DateTime.tryParse(isoString);
    return date != null ? DateFormat('dd MMM yyyy').format(date) : "Unknown";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Admin Panel - All Bookings",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.teal,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Logout",
            onPressed: () async {
              // Firebase sign out
              await FirebaseAuth.instance.signOut();

              // Navigate to login screen (replace with your login route)
              Get.offAll(()=> LoginScreen());
            },
          ),
        ],
      ),
      body: StreamBuilder(
        stream: controller.getAllBookings(), // 🔹 all bookings stream
        builder: (ctx, bookingSnap) {
          if (!bookingSnap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final bookingDocs = bookingSnap.data!.docs;

          if (bookingDocs.isEmpty) {
            return Center(
              child: Text(
                "No bookings found!",
                style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            );
          }

          // Extract all eventIds
          final eventIds =
          bookingDocs.map((doc) => doc['eventId'] as String).toSet().toList();

          return FutureBuilder<Map<String, dynamic>>(
            future: controller.getEventsByIds(eventIds),
            builder: (ctx, eventSnap) {
              if (!eventSnap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final eventsMap = eventSnap.data!;

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: bookingDocs.length,
                itemBuilder: (ctx, i) {
                  final bookingData = bookingDocs[i].data();
                  final eventId = bookingData['eventId'];
                  final bookingId = bookingData['bookingId'];
                  final bookedDate = bookingData['createdAt'];
                  final userId = bookingData['userId'];

                  final event = eventsMap[eventId];
                  if (event == null) return const SizedBox();

                  final eventDate = DateTime.tryParse(event['date']);
                  final isPast = eventDate != null &&
                      eventDate.isBefore(DateTime.now());

                  return Card(
                    elevation: 6,
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 🖼 Event image
                        ClipRRect(
                          borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(14)),
                          child: Image.network(
                            event['imageUrl'] ?? '',
                            height: 160,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              height: 160,
                              color: Colors.grey.shade300,
                              child: const Center(
                                  child: Icon(Icons.broken_image, size: 60)),
                            ),
                          ),
                        ),

                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Event title
                              Text(event['title'] ?? "Event Title",
                                  style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.bold, fontSize: 18)),
                              const SizedBox(height: 4),

                              // Location & Date
                              Text("📍 ${event['location']}",
                                  style: GoogleFonts.poppins(
                                      fontSize: 14, color: Colors.grey[700])),
                              Text("📅 ${formatDate(event['date'])}",
                                  style: GoogleFonts.poppins(
                                      fontSize: 14, color: Colors.grey[700])),
                              const SizedBox(height: 10),

                              // Booking Info
                              Text("Booking ID: $bookingId",
                                  style: GoogleFonts.poppins(
                                      fontSize: 13, fontWeight: FontWeight.w500)),
                              Text("Booked on: ${formatDate(bookedDate)}",
                                  style: GoogleFonts.poppins(
                                      fontSize: 13, color: Colors.grey[600])),
                              // FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                              //   future: FirebaseFirestore.instance
                              //       .collection('users')
                              //       .doc(userId)
                              //       .get(),
                              //   builder: (ctx, userSnap) {
                              //     if (!userSnap.hasData) {
                              //       return const SizedBox(); // or CircularProgressIndicator small
                              //     }
                              //     final userName = userSnap.data!.exists
                              //         ? userSnap.data!['name'] ?? 'Unknown'
                              //         : 'Unknown';
                              //     return Text("👤 $userName",
                              //         style: GoogleFonts.poppins(
                              //             fontSize: 14,
                              //             fontWeight: FontWeight.w500,
                              //             color: Colors.black87));
                              //   },
                              // ),
                              Text("User ID: $userId",
                                  style: GoogleFonts.poppins(
                                      fontSize: 13, color: Colors.blueGrey)),
                              const SizedBox(height: 10),

                              // Status Chip
                              Align(
                                alignment: Alignment.centerRight,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: isPast
                                        ? Colors.grey.shade300
                                        : Colors.green.shade100,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    isPast ? "Completed" : "Upcoming",
                                    style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color:
                                        isPast ? Colors.grey : Colors.green),
                                  ),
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
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
        Get.to(()=> AdminEventUploadScreen( ));
        },
        label: Text("Upload Event", style: GoogleFonts.poppins(color: Colors.white)),
        icon: const Icon(Icons.upload_file, color: Colors.white),
        backgroundColor: Colors.teal,
      ),

    );
  }
}
