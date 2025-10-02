import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:koders/controller/auth_controller.dart';
import 'package:koders/views/screens/auth_screen/lgoin_screen.dart';
import '../../controller/event_controller/event_controller.dart';

class BookingsScreen extends StatelessWidget {
  final String userId;

  BookingsScreen({super.key, required this.userId});

  final controller = Get.put(EventController());

  String formatDate(String isoString) {
    final date = DateTime.tryParse(isoString);
    return date != null ? DateFormat('dd MMM yyyy').format(date) : "Unknown";
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = AuthController.to.firebaseUser.value;

    // 🔴 अगर user null है → सिर्फ Login message दिखेगा
    if (currentUser == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text("My Bookings", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_outline, size: 60, color: Colors.grey),
              const SizedBox(height: 16),
              Text(
                "Please login to view your bookings",
                style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12)),
                child: Text("Login", style: GoogleFonts.poppins(color: Colors.white, fontSize: 16)),
                onPressed: () {
                  Get.to(() => LoginScreen());
                },
              ),
            ],
          ),
        ),
      );
    }

    // ✅ अगर user login है → bookings दिखेंगी
    return Scaffold(
      appBar: AppBar(
        title: Text("My Bookings", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
      ),
      body: StreamBuilder(
        stream: controller.getUserBookings(userId),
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

          // Extract all unique eventIds from bookings
          final eventIds = bookingDocs.map((doc) => doc['eventId'] as String).toSet().toList();

          // Now fetch all events in one go using FutureBuilder
          return FutureBuilder<Map<String, dynamic>>(
            future: controller.getEventsByIds(eventIds),
            builder: (ctx, eventSnap) {
              if (!eventSnap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final eventsMap = eventSnap.data!; // Map<String, eventData>

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: bookingDocs.length,
                itemBuilder: (ctx, i) {
                  final bookingData = bookingDocs[i].data();
                  final eventId = bookingData['eventId'];
                  final bookingId = bookingData['bookingId'];
                  final bookedDate = bookingData['createdAt'];

                  final event = eventsMap[eventId];

                  if (event == null) {
                    return const SizedBox(); // Or show placeholder for missing event
                  }

                  final eventDate = DateTime.tryParse(event['date']);
                  final isPast = eventDate != null && eventDate.isBefore(DateTime.now());

                  return Card(
                    elevation: 5,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    margin: const EdgeInsets.only(bottom: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                          child: Image.network(
                            event['imageUrl'] ?? '',
                            height: 150,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              height: 150,
                              color: Colors.grey.shade300,
                              child: const Center(child: Icon(Icons.broken_image, size: 50)),
                            ),
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                height: 150,
                                color: Colors.grey.shade300,
                                child: const Center(child: CircularProgressIndicator()),
                              );
                            },
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(event['title'] ?? 'Event Title',
                                  style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18)),
                              const SizedBox(height: 6),
                              Text("📍 ${event['location']}",
                                  style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[700])),
                              Text("📅 ${formatDate(event['date'])}",
                                  style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[700])),
                              const SizedBox(height: 12),
                              Text("Booking ID: $bookingId",
                                  style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
                              Text("Booked on: ${formatDate(bookedDate)}",
                                  style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[600])),
                              const SizedBox(height: 12),
                              Align(
                                alignment: Alignment.centerRight,
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: isPast ? Colors.grey : Colors.red.shade600,
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                  ),
                                  icon: const Icon(Icons.cancel, color: Colors.white, size: 20),
                                  label: Text(
                                    isPast ? "Event Completed" : "Cancel Booking",
                                    style: GoogleFonts.poppins(color: Colors.white),
                                  ),
                                  onPressed: isPast
                                      ? null
                                      : () async {
                                    final shouldCancel = await showDialog<bool>(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        title: Text("Cancel Booking",
                                            style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                                        content: Text("Are you sure you want to cancel this booking?",
                                            style: GoogleFonts.poppins()),
                                        actions: [
                                          TextButton(
                                              child: Text("No", style: GoogleFonts.poppins()),
                                              onPressed: () => Navigator.of(context).pop(false)),
                                          ElevatedButton(
                                              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                              child: Text("Yes, Cancel",
                                                  style: GoogleFonts.poppins(color: Colors.white)),
                                              onPressed: () => Navigator.of(context).pop(true)),
                                        ],
                                      ),
                                    );
                                    if (shouldCancel == true) {
                                      await controller.cancelBooking(bookingId);
                                      Get.snackbar(
                                        "Cancelled",
                                        "Booking cancelled successfully",
                                        snackPosition: SnackPosition.BOTTOM,
                                        backgroundColor: Colors.red.shade100,
                                        colorText: Colors.black,
                                      );
                                    }
                                  },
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
    );
  }
}
