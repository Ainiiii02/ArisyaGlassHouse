import 'package:flutter/material.dart';
import 'cancel_booking_screen.dart';
import 'edit_booking_screen.dart';

class MyBookingsScreen extends StatefulWidget {
  final String venueTitle;
  final String venueImage;
  final DateTime bookingDate;
  final String bookingSlot;

  const MyBookingsScreen({
    super.key,
    required this.venueTitle,
    required this.venueImage,
    required this.bookingDate,
    required this.bookingSlot,
  });

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  late DateTime bookingDate;
  late String bookingSlot;

  bool isCancelled = false;

  @override
  void initState() {
    super.initState();
    bookingDate = widget.bookingDate;
    bookingSlot = widget.bookingSlot;
  }

  String get dateText =>
      "${bookingDate.day}/${bookingDate.month}/${bookingDate.year}";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "My Bookings",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      widget.venueImage,
                      width: 70,
                      height: 60,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.venueTitle,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "$dateText • $bookingSlot",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          isCancelled ? "CANCELLED" : "CONFIRMED",
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isCancelled ? Colors.red : Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.info_outline),
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(20),
                          ),
                        ),
                        builder: (_) => _bookingDetailSheet(context),
                      );
                    },
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bookingDetailSheet(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 18),

          Row(
            children: [
              const Text(
                "Booking Details",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const Spacer(),
              TextButton(
                onPressed: isCancelled
                    ? null
                    : () async {
                        Navigator.pop(context);

                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EditBookingScreen(
                              venueTitle: widget.venueTitle,
                              venueImage: widget.venueImage,
                              currentDate: bookingDate,
                              currentSlot: bookingSlot,
                            ),
                          ),
                        );

                        if (result != null && result is Map) {
                          setState(() {
                            bookingDate = result["date"];
                            bookingSlot = result["slot"];
                          });
                        }
                      },
                child: const Text(
                  "Edit",
                  style: TextStyle(color: Color(0xFF9BB39A)),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              widget.venueImage,
              height: 130,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            widget.venueTitle,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            "$dateText • $bookingSlot",
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),

          const SizedBox(height: 18),

          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton(
              onPressed: isCancelled
                  ? null
                  : () async {
                      Navigator.pop(context);

                      final cancelled = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CancelBookingScreen(
                            venueTitle: widget.venueTitle,
                            venueImage: widget.venueImage,
                            bookingDate: bookingDate,
                            bookingSlot: bookingSlot,
                          ),
                        ),
                      );

                      if (cancelled == true) {
                        setState(() {
                          isCancelled = true;
                        });
                      }
                    },
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Colors.grey.shade400),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                "Cancel Booking",
                style: TextStyle(color: Colors.black),
              ),
            ),
          ),

          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
