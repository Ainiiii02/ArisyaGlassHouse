import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'my_bookings_screen.dart';

class BookingDetailsScreen extends StatefulWidget {
  final String venueTitle;
  final String venueImage;
  final DateTime bookingDate;

  const BookingDetailsScreen({
    super.key,
    required this.venueTitle,
    required this.venueImage,
    required this.bookingDate,
  });

  @override
  State<BookingDetailsScreen> createState() => _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends State<BookingDetailsScreen> {
  String slot = "Slot 1 (10:00 AM - 1:00 PM)";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Booking Details"),
        backgroundColor: const Color(0xFF9BB39A),
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.venueTitle,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 10),

            Text("Date: ${widget.bookingDate.day}/${widget.bookingDate.month}/${widget.bookingDate.year}"),

            const SizedBox(height: 20),

            const Text("Select Slot", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),

            DropdownButtonFormField(
              initialValue: slot,
              items: const [
                DropdownMenuItem(value: "Slot 1 (10:00 AM - 1:00 PM)", child: Text("Slot 1 (10:00 AM - 1:00 PM)")),
                DropdownMenuItem(value: "Slot 2 (2:00 PM - 5:00 PM)", child: Text("Slot 2 (2:00 PM - 5:00 PM)")),
                DropdownMenuItem(value: "Slot 3 (7:00 PM - 10:00 PM)", child: Text("Slot 3 (7:00 PM - 10:00 PM)")),
              ],
              onChanged: (v) => setState(() => slot = v!),
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton(
                onPressed: () async {
                  final user = FirebaseAuth.instance.currentUser;

                  if (user == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Sila login dulu untuk booking ✅")),
                    );
                    return;
                  }

                  try {
                    final dateStr =
                        "${widget.bookingDate.day}/${widget.bookingDate.month}/${widget.bookingDate.year}";

                    await FirebaseFirestore.instance.collection("bookings").add({
                      "venueTitle": widget.venueTitle,
                      "venueImage": widget.venueImage,
                      "userEmail": user.email ?? "",
                      "userId": user.uid,
                      "date": dateStr,
                      "slot": slot,
                      "status": "Pending",
                      "createdAt": FieldValue.serverTimestamp(),
                    });

                    if (!mounted) return;

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MyBookingsScreen(
                          venueTitle: widget.venueTitle,
                          venueImage: widget.venueImage,
                          bookingDate: widget.bookingDate,
                          bookingSlot: slot,
                        ),
                      ),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Booking gagal: $e")),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9BB39A),
                ),
                child: const Text("Confirm Booking"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
