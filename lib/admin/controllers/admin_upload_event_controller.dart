import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class AdminEventController extends GetxController {
  final FirebaseFirestore _db =  FirebaseFirestore.instance;

  // Upload Event with image URL/path
  Future<void> uploadEvent(Map<String, dynamic> eventData) async {
    // eventData should include: title, date, location, description, capacity, imageUrl
    await _db.collection('events').add(eventData);
  }
}
