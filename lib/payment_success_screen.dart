import 'package:flutter/material.dart';

class PaymentSuccessScreen extends StatelessWidget {
  final String venueTitle;
  final String eventName;
  final DateTime bookingDate;
  final String bookingSlot;
  final double depositPaid;

  final String paymentMethod;
  final String receiptUrl;

  const PaymentSuccessScreen({
    super.key,
    required this.venueTitle,
    required this.eventName,
    required this.bookingDate,
    required this.bookingSlot,
    required this.depositPaid,
    required this.paymentMethod,
    required this.receiptUrl,
  });

  String formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 90,
              ),
              const SizedBox(height: 15),
              const Text(
                "Payment Successful ✅",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 25),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Venue: $venueTitle"),
                    Text("Event: $eventName"),
                    Text("Date: ${formatDate(bookingDate)}"),
                    Text("Slot: $bookingSlot"),
                    const SizedBox(height: 10),
                    Text(
                      "Deposit Paid: RM ${depositPaid.toStringAsFixed(0)}",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Payment Method: $paymentMethod",
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      receiptUrl.isEmpty
                          ? "Receipt: Not uploaded"
                          : "Receipt: Uploaded ✅",
                      style: TextStyle(
                        color: receiptUrl.isEmpty ? Colors.red : Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: () {
                    // ✅ FIX: balik ke page root asal (biasanya page yg ada bottom nav)
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF9BB39A),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    "Back to Home",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
