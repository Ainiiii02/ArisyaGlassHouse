import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  static Future<String> createBooking({
    required String venueTitle,
    required String eventName,
    required String eventType,
    required DateTime bookingDate,
    required String bookingSlot,
    required double depositPaid,
    required String paymentMethod,
    required String receiptUrl,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception("User not logged in");
    }

    final docRef = await FirebaseFirestore.instance.collection('bookings').add({
      "userId": user.uid,
      "userEmail": user.email ?? "",
      "venueTitle": venueTitle,
      "eventName": eventName,
      "eventType": eventType,
      "bookingDate": bookingDate.toIso8601String(), // ✅ keep as ISO string
      "bookingSlot": bookingSlot,
      "depositPaid": depositPaid,
      "paymentMethod": paymentMethod,
      "receiptUrl": receiptUrl,
      "status": "Pending Verification",
      "createdAt": FieldValue.serverTimestamp(),
    });

    return docRef.id;
  }
}
