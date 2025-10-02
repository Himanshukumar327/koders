import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
// import '../models/event_model.dart';
import 'dart:math';

import 'package:koders/model/event_model.dart';

class EventController extends GetxController {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  var events = <EventModel>[].obs;
  var isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    // fetchEvents();
  }
  Stream<QuerySnapshot<Map<String, dynamic>>> getAllBookings() {
    return _db
        .collection("bookings")
        .orderBy("createdAt", descending: true)
        .snapshots();
  }

  Stream<List<EventModel>> get eventsStream =>
      _db.collection("events").snapshots().map((snapshot) =>
          snapshot.docs.map((doc) => EventModel.fromMap(doc.data(), doc.id)).toList());

  Future<String?> bookEvent(String eventId, String userId) async {
    // 🔹 पहले check करो user ने पहले से book तो नहीं किया
    final existing = await _db
        .collection("bookings")
        .where("eventId", isEqualTo: eventId)
        .where("userId", isEqualTo: userId)
        .get();

    if (existing.docs.isNotEmpty) {
      return "already_booked"; // user ने पहले ही book किया है
    }

    // 🔹 capacity check
    final remaining = await getRemainingSeats(eventId);
    if (remaining <= 0) {
      return "full"; // seat available नहीं
    }

    // 🔹 booking entry
    final bookingId = _generateBookingId();
    await _db.collection("bookings").add({
      "userId": userId,
      "eventId": eventId,
      "createdAt": DateTime.now().toIso8601String(),
      "bookingId": bookingId,
    });

    return "success";
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getUserBookings(String userId) {
    return _db.collection("bookings").where("userId", isEqualTo: userId).snapshots();
  }

  Future<void> cancelBooking(String bookingId) async {
    final snap = await _db.collection("bookings")
        .where("bookingId", isEqualTo: bookingId).get();
    for (var doc in snap.docs) {
      await _db.collection("bookings").doc(doc.id).delete();
    }
  }

  Future<int> getRemainingSeats(String eventId) async {
    final bookingsSnapshot = await _db
        .collection("bookings")
        .where("eventId", isEqualTo: eventId)
        .get();

    final eventDoc = await _db.collection("events").doc(eventId).get();

    // ✅ Safely convert capacity to int even if stored as String
    final capacityRaw = eventDoc['capacity'];
    final capacity = capacityRaw is int ? capacityRaw : int.parse(capacityRaw.toString());

    final booked = bookingsSnapshot.docs.length;
    final remaining = capacity - booked;

    return remaining;
  }


  Future<Map<String, dynamic>?> getEventById(String id) async {
    final doc = await _db.collection("events").doc(id).get();
    return doc.exists ? doc.data() : null;
  }

  Future<Map<String, dynamic>> getEventsByIds(List<String> eventIds) async {
    final Map<String, dynamic> eventsMap = {};

    for (var id in eventIds) {
      final eventData = await getEventById(id);
      if (eventData != null) {
        eventsMap[id] = eventData;
      }
    }

    return eventsMap;
  }



  String _generateBookingId() {
    final now = DateTime.now();
    const months = ['JAN','FEB','MAR','APR','MAY','JUN','JUL','AUG','SEP','OCT','NOV','DEC'];
    final rnd = Random().nextInt(900) + 100;
    return 'BKG-${months[now.month-1]}${now.year}-$rnd';
  }
}
