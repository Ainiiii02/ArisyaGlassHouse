import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ReceiptService {
  static Future<void> saveReceiptBooking({
    required String venueTitle,
    required String eventName,
    required String eventType,
    required DateTime bookingDate,
    required String bookingSlot,
    required double deposit,
    required String receiptUrl,
    required String paymentMethod, // optional, kalau nak simpan
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("User not logged in");

    await FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .collection("receipts")
        .add({
      "venueTitle": venueTitle,
      "eventName": eventName,
      "eventType": eventType,
      "bookingDate": bookingDate.toIso8601String(), // ✅ sebab profile parse ISO
      "bookingSlot": bookingSlot,
      "deposit": deposit,
      "receiptUrl": receiptUrl,
      "paymentMethod": paymentMethod,
      "createdAt": FieldValue.serverTimestamp(),
    });
  }
}
