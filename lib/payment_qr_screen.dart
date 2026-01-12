import 'package:flutter/material.dart';
import 'payment_success_screen.dart';
import 'firestore_service.dart';
import 'receipt_service.dart';

class PaymentQrScreen extends StatefulWidget {
  final String venueTitle;
  final String eventName;
  final String eventType;
  final DateTime bookingDate;
  final String bookingSlot;
  final double depositPaid;
  final String receiptUrl;

  const PaymentQrScreen({
    super.key,
    required this.venueTitle,
    required this.eventName,
    required this.eventType,
    required this.bookingDate,
    required this.bookingSlot,
    required this.depositPaid,
    required this.receiptUrl,
  });

  @override
  State<PaymentQrScreen> createState() => _PaymentQrScreenState();
}

class _PaymentQrScreenState extends State<PaymentQrScreen> {
  bool _saving = false;

  String formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year}";
  }

  Future<void> _confirmPayment() async {
    setState(() => _saving = true);

    try {
      // ✅ 1) Save to global bookings collection (for admin/report future)
      await FirestoreService.createBooking(
        venueTitle: widget.venueTitle,
        eventName: widget.eventName,
        eventType: widget.eventType,
        bookingDate: widget.bookingDate,
        bookingSlot: widget.bookingSlot,
        depositPaid: widget.depositPaid,
        paymentMethod: "QR Payment",
        receiptUrl: widget.receiptUrl,
      );

      // ✅ 2) Save to user receipts path (this is what ProfileScreen reads)
      await ReceiptService.saveReceiptBooking(
        venueTitle: widget.venueTitle,
        eventName: widget.eventName,
        eventType: widget.eventType,
        bookingDate: widget.bookingDate,
        bookingSlot: widget.bookingSlot,
        deposit: widget.depositPaid,
        receiptUrl: widget.receiptUrl,
        paymentMethod: "QR Payment",
      );

      if (!mounted) return;

      // ✅ 3) Go to success screen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PaymentSuccessScreen(
            venueTitle: widget.venueTitle,
            eventName: widget.eventName,
            bookingDate: widget.bookingDate,
            bookingSlot: widget.bookingSlot,
            depositPaid: widget.depositPaid,
            paymentMethod: "QR Payment",
            receiptUrl: widget.receiptUrl,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to save booking: $e")),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("QR Payment"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _saving ? null : () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              const SizedBox(height: 8),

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
                    const Text(
                      "Deposit Payment",
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Amount: RM ${widget.depositPaid.toStringAsFixed(0)}",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text("Venue: ${widget.venueTitle}"),
                    Text("Event: ${widget.eventName}"),
                    Text("Type: ${widget.eventType}"),
                    Text("Date: ${formatDate(widget.bookingDate)}"),
                    Text("Slot: ${widget.bookingSlot}"),
                    const SizedBox(height: 12),
                    Text(
                      widget.receiptUrl.isEmpty
                          ? "Receipt: Not uploaded"
                          : "Receipt: Uploaded ✅",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: widget.receiptUrl.isEmpty
                            ? Colors.red
                            : Colors.green,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              const Text(
                "Scan QR Code to Pay",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 14),

              // ✅ your asset is .jpg
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  "assets/qr_deposit.png",
                  width: 250,
                  height: 250,
                  fit: BoxFit.cover,
                ),
              ),

              const SizedBox(height: 20),
              const Text(
                "After payment, click button below ✅",
                style: TextStyle(color: Colors.grey),
              ),

              const Spacer(),

              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: _saving ? null : _confirmPayment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF9BB39A),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text(
                          "I Have Paid ✅",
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
