import 'dart:io';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'calendar_pick_screen.dart';
import 'payment_qr_screen.dart';

class VenueBookingScreen extends StatefulWidget {
  final String venueTitle;
  final String venueImage;
  final DateTime bookingDate;

  const VenueBookingScreen({
    super.key,
    required this.venueTitle,
    required this.venueImage,
    required this.bookingDate,
  });

  @override
  State<VenueBookingScreen> createState() => _VenueBookingScreenState();
}

class _VenueBookingScreenState extends State<VenueBookingScreen> {
  final TextEditingController eventNameC = TextEditingController();

  String selectedEventType = "";
  late DateTime selectedDate;
  String selectedSlot = "";

  // ✅ PDF
  File? selectedPdfFile;
  String pdfFileName = "";
  String receiptUrl = "";
  bool uploading = false;

  @override
  void initState() {
    super.initState();
    selectedDate = widget.bookingDate;
  }

  @override
  void dispose() {
    eventNameC.dispose();
    super.dispose();
  }

  /// ✅ Event options ikut venue
  List<String> getEventOptions() {
    final title = widget.venueTitle.toLowerCase();
    if (title.contains("corporate")) {
      return ["Meeting", "Conference/Seminar", "Opening Launch"];
    }
    if (title.contains("wedding")) {
      return ["Traditional", "Garden", "Indoor & Wedding"];
    }
    return ["Birthday Party", "Graduation Party", "Farewell Party"];
  }

  String formatDate(DateTime date) => "${date.day}/${date.month}/${date.year}";

  /// ✅ Deposit calculator
  double getDeposit() {
    final title = widget.venueTitle.toLowerCase();
    if (title.contains("corporate")) return 4000 * 0.3;
    if (title.contains("wedding")) return 8000 * 0.3;
    return 2500 * 0.3;
  }

  /// ✅ Pick Date + Slot dari CalendarPickScreen
  Future<void> pickDateAndSlot() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => const CalendarPickScreen(),
      ),
    );

    if (result != null) {
      setState(() {
        selectedDate = result["date"] as DateTime;
        selectedSlot = result["slot"] as String;
      });
    }
  }

  /// ✅ PICK PDF FILE
  Future<void> pickPdf() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        selectedPdfFile = File(result.files.single.path!);
        pdfFileName = result.files.single.name;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("PDF selected: $pdfFileName ✅")),
      );
    }
  }

  /// ✅ Upload PDF to Firebase Storage + Save in Firestore
  Future<void> uploadPdf() async {
    if (selectedPdfFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Sila pilih PDF dulu ❌")),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User belum login ❌")),
      );
      return;
    }

    setState(() => uploading = true);

    try {
      final fileName =
          "receipt_${DateTime.now().millisecondsSinceEpoch}_$pdfFileName";

      final ref = FirebaseStorage.instance
          .ref()
          .child("receipts")
          .child(user.uid)
          .child(fileName);

      final uploadTask = await ref.putFile(selectedPdfFile!);

      final url = await uploadTask.ref.getDownloadURL();

      setState(() {
        receiptUrl = url;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Upload successful ✅")),
      );

      /// ✅ Save booking receipt into Firestore (optional)
      await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .collection("receipts")
          .add({
        "venueTitle": widget.venueTitle,
        "venueImage": widget.venueImage,
        "eventName": eventNameC.text.trim(),
        "eventType": selectedEventType,
        "bookingDate": selectedDate.toIso8601String(),
        "bookingSlot": selectedSlot,
        "deposit": getDeposit(),
        "receiptUrl": receiptUrl,
        "createdAt": Timestamp.now(),
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Upload failed ❌ $e")),
      );
    }

    setState(() => uploading = false);
  }

  /// ✅ Continue booking → Payment QR Screen
  void continueBooking() {
    if (eventNameC.text.trim().isEmpty || selectedEventType.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Sila isi Event Name & pilih Event Type")),
      );
      return;
    }

    if (selectedSlot.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Sila pilih tarikh & slot dulu")),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentQrScreen(
          venueTitle: widget.venueTitle,
          eventName: eventNameC.text.trim(),
          eventType: selectedEventType,
          bookingDate: selectedDate,
          bookingSlot: selectedSlot,
          depositPaid: getDeposit(),
          receiptUrl: receiptUrl,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final eventOptions = getEventOptions();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Venue Booking"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// ✅ Venue Image
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  widget.venueImage,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),

              const SizedBox(height: 16),

              /// ✅ Venue Title
              Text(
                widget.venueTitle,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              /// ✅ Event Name
              const Text("Event Name",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: eventNameC,
                decoration: InputDecoration(
                  hintText: "Enter event name",
                  filled: true,
                  fillColor: Colors.grey.shade200,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              /// ✅ Event Type
              const Text("Event", style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),

              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: eventOptions.map((item) {
                  final isSelected = selectedEventType == item;

                  return GestureDetector(
                    onTap: () => setState(() => selectedEventType = item),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF9BB39A)
                            : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        item,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: isSelected ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 22),

              /// ✅ Date + Slot
              const Text("Date & Slot",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),

              GestureDetector(
                onTap: pickDateAndSlot,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          selectedSlot.isEmpty
                              ? "Tap untuk pilih tarikh & slot"
                              : "${formatDate(selectedDate)} • $selectedSlot",
                          style: TextStyle(
                            fontSize: 13,
                            color: selectedSlot.isEmpty
                                ? Colors.grey.shade700
                                : Colors.black,
                            fontWeight: selectedSlot.isEmpty
                                ? FontWeight.normal
                                : FontWeight.w600,
                          ),
                        ),
                      ),
                      const Icon(Icons.calendar_month),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 22),

              /// ✅ Upload Receipt Section
              const Text("Upload Receipt (PDF)",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pdfFileName.isEmpty
                          ? "No file selected"
                          : "Selected: $pdfFileName",
                      style: const TextStyle(fontSize: 13),
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: pickPdf,
                            icon: const Icon(Icons.upload_file),
                            label: const Text("Choose PDF"),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: uploading ? null : uploadPdf,
                            icon: uploading
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.cloud_upload),
                            label: Text(uploading ? "Uploading..." : "Upload"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF9BB39A),
                            ),
                          ),
                        ),
                      ],
                    ),

                    if (receiptUrl.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      const Text(
                        "Receipt uploaded ✅",
                        style: TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 30),

              /// ✅ Continue Button
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: continueBooking,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF9BB39A),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    "Continue",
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
