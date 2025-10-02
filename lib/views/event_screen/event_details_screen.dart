import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:koders/controller/auth_controller.dart';
import 'package:koders/views/screens/auth_screen/lgoin_screen.dart';
import '../../controller/event_controller/event_controller.dart';
import '../../model/event_model.dart';

class EventDetailScreen extends StatefulWidget {
  final EventModel event;
  final String userId;

  const EventDetailScreen({required this.event, required this.userId});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  final controller = Get.find<EventController>();
  int remainingSeats = 0;
  bool isBooking = false;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadRemainingSeats();
  }

  void loadRemainingSeats() async {
    remainingSeats = await controller.getRemainingSeats(widget.event.id);
    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.event;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          e.title,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🖼 Image
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                e.imageUrl,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (ctx, err, stack) => Container(
                  height: 180,
                  color: Colors.grey[300],
                  child: const Center(
                    child: Icon(Icons.broken_image, size: 60),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 📛 Title
            Text(
              e.title,
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            // 📃 Description
            Text(
              e.description,
              style: GoogleFonts.poppins(fontSize: 16),
            ),

            const SizedBox(height: 12),

            // 📍 Location & Date
            Text(
              "📍 Location: ${e.location}",
              style: GoogleFonts.poppins(fontSize: 15, color: Colors.black87),
            ),
            Text(
              "📅 Date: ${e.date.toLocal().toString().split(" ")[0]}",
              style: GoogleFonts.poppins(fontSize: 15, color: Colors.black87),
            ),

            const SizedBox(height: 12),

            // 🪑 Remaining Seats
            Text(
              "Remaining Seats: $remainingSeats",
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: remainingSeats > 0 ? Colors.green : Colors.red,
              ),
            ),

            const Spacer(),

            // 🎟 Booking Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor:
                  remainingSeats > 0 ? Colors.teal : Colors.grey,
                ),
                onPressed: remainingSeats > 0
                    ? () async {
                  final currentUser = AuthController.to.firebaseUser.value;

                  if (currentUser == null) {
                    final shouldLogin = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: Text("Login Required", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                        content: Text("You need to login to book this event.", style: GoogleFonts.poppins()),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: Text("Cancel", style: GoogleFonts.poppins()),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                            onPressed: () => Navigator.pop(context, true),
                            child: Text("Login", style: GoogleFonts.poppins(color: Colors.white)),
                          ),
                        ],
                      ),
                    );

                    if (shouldLogin == true) {
                      Get.to(() => LoginScreen());
                    }

                    return;
                  }

                  setState(() {
                    isBooking = true; // 🔄 Show loader on button
                  });

                  final result = await controller.bookEvent(widget.event.id, currentUser.uid);

                  setState(() {
                    isBooking = false; // ✅ Hide loader
                  });

                  if (result == "success") {
                    Get.snackbar(
                      "Success",
                      "Booking confirmed!",
                      backgroundColor: Colors.green.shade600,
                      colorText: Colors.white,
                      icon: const Icon(Icons.check_circle, color: Colors.white),
                      snackPosition: SnackPosition.BOTTOM,
                      margin: const EdgeInsets.all(12),
                      borderRadius: 8,
                      duration: const Duration(seconds: 3),
                    );
                  } else if (result == "already_booked") {
                    Get.snackbar(
                      "Info",
                      "You have already booked this event.",
                      backgroundColor: Colors.blue.shade600,
                      colorText: Colors.white,
                      icon: const Icon(Icons.info_outline, color: Colors.white),
                      snackPosition: SnackPosition.BOTTOM,
                      margin: const EdgeInsets.all(12),
                      borderRadius: 8,
                      duration: const Duration(seconds: 3),
                    );
                  } else if (result == "full") {
                    Get.snackbar(
                      "Error",
                      "Event is full.",
                      backgroundColor: Colors.red.shade700,
                      colorText: Colors.white,
                      icon: const Icon(Icons.error_outline, color: Colors.white),
                      snackPosition: SnackPosition.BOTTOM,
                      margin: const EdgeInsets.all(12),
                      borderRadius: 8,
                      duration: const Duration(seconds: 3),
                    );
                  }

                  loadRemainingSeats(); // refresh seat count
                }
                    : null,
                child: isBooking
                    ? const SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
                    : Text(
                  remainingSeats > 0 ? "Book Now" : "No Available Seats",
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),

              ),
            ),
          ],
        ),
      ),
    );
  }
}
