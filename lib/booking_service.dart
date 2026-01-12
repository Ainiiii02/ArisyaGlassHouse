import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class BookingService {
  static final _firestore = FirebaseFirestore.instance;
  static final _storage = FirebaseStorage.instance;

  /// ✅ Upload PDF receipt to Firebase Storage and return URL
  static Future<String?> uploadReceiptPdf({
    required File pdfFile,
    required String bookingId,
  }) async {
    try {
      final ref = _storage.ref().child("receipts/$bookingId.pdf");
      await ref.putFile(pdfFile);

      return await ref.getDownloadURL();
    } catch (e) {
      print("Upload error: $e");
      return null;
    }
  }

  /// ✅ Save booking data to Firestore
  static Future<void> saveBooking({
    required String bookingId,
    required String userId,
    required String venueTitle,
    required String eventName,
    required String eventType,
    required DateTime bookingDate,
    required String bookingSlot,
    required double depositPaid,
    String? receiptUrl,
  }) async {
    await _firestore.collection("bookings").doc(bookingId).set({
      "bookingId": bookingId,
      "userId": userId,
      "venueTitle": venueTitle,
      "eventName": eventName,
      "eventType": eventType,
      "bookingDate": bookingDate,
      "bookingSlot": bookingSlot,
      "depositPaid": depositPaid,
      "receiptUrl": receiptUrl ?? "",
      "status": "Pending", // boleh jadi Approved nanti by admin
      "createdAt": FieldValue.serverTimestamp(),
    });
  }

  /// ✅ Get all bookings by user
  static Stream<QuerySnapshot<Map<String, dynamic>>> getUserBookings(
      String userId) {
    return _firestore
        .collection("bookings")
        .where("userId", isEqualTo: userId)
        .orderBy("createdAt", descending: true)
        .snapshots();
  }

  /// ✅ Get booked dates for calendar (to disable)
  static Stream<QuerySnapshot<Map<String, dynamic>>> getBookedDates() {
    return _firestore.collection("bookings").snapshots();
  }
}
