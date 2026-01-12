import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminBookingsScreen extends StatelessWidget {
  const AdminBookingsScreen({super.key});

  Future<void> updateStatus(String bookingId, String status) async {
    await FirebaseFirestore.instance
        .collection("bookings")
        .doc(bookingId)
        .update({
      "status": status,
    });
  }

  // ✅ Convert ISO date string -> dd/mm/yyyy
  String formatDate(dynamic raw) {
    if (raw == null) return "";
    try {
      final d = DateTime.parse(raw.toString());
      return "${d.day}/${d.month}/${d.year}";
    } catch (_) {
      return raw.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F1F3),
      appBar: AppBar(
        title: const Text("Admin - Bookings"),
        backgroundColor: const Color(0xFF9BB39A),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("bookings")
            .orderBy("createdAt", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return const Center(child: Text("No bookings yet ✅"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(18),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;

              final venue = (data["venueTitle"] ?? "").toString();
              final email = (data["userEmail"] ?? "").toString();

              // ✅ BETULKAN FIELD NAMES
              final bookingDateRaw = data["bookingDate"]; // ISO string
              final bookingSlot = (data["bookingSlot"] ?? "").toString();

              // ✅ fallback kalau ada old data guna "date"/"slot"
              final date = bookingDateRaw ?? data["date"];
              final slot = bookingSlot.isNotEmpty ? bookingSlot : (data["slot"] ?? "").toString();

              final status = (data["status"] ?? "Pending Verification").toString();

              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ✅ Venue Title + Status chip
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            venue,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        _statusChip(status),
                      ],
                    ),

                    const SizedBox(height: 8),
                    Text("User: $email"),
                    Text("Date: ${formatDate(date)}"),
                    Text("Slot: $slot"),

                    const SizedBox(height: 12),

                    // ✅ Buttons Approve / Reject
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: status == "Approved"
                                ? null
                                : () async {
                                    await updateStatus(doc.id, "Approved");
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text("Booking Approved ✅"),
                                      ),
                                    );
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green.shade600,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              "Approve",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: status == "Rejected"
                                ? null
                                : () async {
                                    await updateStatus(doc.id, "Rejected");
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text("Booking Rejected ❌"),
                                      ),
                                    );
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red.shade600,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              "Reject",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // ✅ OPTIONAL Paid button
                    if (status == "Approved")
                      SizedBox(
                        width: double.infinity,
                        height: 42,
                        child: ElevatedButton(
                          onPressed: () async {
                            await updateStatus(doc.id, "Paid");
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Marked as Paid ✅")),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade700,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            "Mark as Paid",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// ✅ status chip
  Widget _statusChip(String status) {
    Color bg = Colors.grey.shade300;
    Color text = Colors.black;

    if (status == "Pending" || status == "Pending Verification") {
      bg = Colors.orange.shade100;
      text = Colors.orange.shade800;
    } else if (status == "Approved") {
      bg = Colors.green.shade100;
      text = Colors.green.shade800;
    } else if (status == "Rejected") {
      bg = Colors.red.shade100;
      text = Colors.red.shade800;
    } else if (status == "Paid") {
      bg = Colors.blue.shade100;
      text = Colors.blue.shade800;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: text,
          fontSize: 12,
        ),
      ),
    );
  }
}
