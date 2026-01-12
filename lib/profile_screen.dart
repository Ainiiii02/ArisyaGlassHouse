import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

import 'login_screen.dart';
import 'session.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String formatDate(String isoDate) {
    try {
      final d = DateTime.parse(isoDate);
      return "${d.day}/${d.month}/${d.year}";
    } catch (_) {
      return isoDate;
    }
  }

  Future<void> openUrl(String url) async {
    final uri = Uri.parse(url);

    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Cannot open receipt URL ❌")),
      );
    }
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
    Session.isLoggedIn = false;
    Session.username = "";

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    /// ✅ ambil current user dalam build (fix nullable issue)
    final user = FirebaseAuth.instance.currentUser;

    /// ✅ if user belum login
    if (user == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Profile"),
          centerTitle: true,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.person_off, size: 90, color: Colors.grey),
                const SizedBox(height: 18),
                const Text(
                  "You are not logged in",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Please login to view your booking details.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF9BB39A),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      "Login",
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

    /// ✅ user confirm tak null sekarang
    final email = user.email ?? "";
    final verified = user.emailVerified;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// ✅ User info card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 26,
                      backgroundColor: Color(0xFF9BB39A),
                      child: Icon(Icons.person, color: Colors.white, size: 28),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            Session.username.isEmpty ? email : Session.username,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            verified ? "Email Verified ✅" : "Not Verified ❌",
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: verified ? Colors.green : Colors.red,
                            ),
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                "Booking Details",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 12),

              /// ✅ Booking list from Firestore
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection("users")
                      .doc(user.uid) // ✅ safe sebab user tak null
                      .collection("receipts")
                      .orderBy("createdAt", descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Center(
                        child: Text(
                          "No booking yet ❌",
                          style: TextStyle(color: Colors.grey),
                        ),
                      );
                    }

                    final bookings = snapshot.data!.docs;

                    return ListView.builder(
                      itemCount: bookings.length,
                      itemBuilder: (context, index) {
                        final data =
                            bookings[index].data() as Map<String, dynamic>;

                        final venueTitle = data["venueTitle"] ?? "";
                        final eventName = data["eventName"] ?? "";
                        final eventType = data["eventType"] ?? "";
                        final bookingDate = data["bookingDate"] ?? "";
                        final bookingSlot = data["bookingSlot"] ?? "";
                        final deposit = data["deposit"] ?? 0;
                        final receiptUrl = data["receiptUrl"] ?? "";

                        return Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withValues(alpha: 0.15),
                                blurRadius: 6,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                venueTitle,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 6),

                              Text("Event Name: $eventName",
                                  style: const TextStyle(fontSize: 13)),
                              Text("Event Type: $eventType",
                                  style: const TextStyle(fontSize: 13)),
                              Text("Date: ${formatDate(bookingDate)}",
                                  style: const TextStyle(fontSize: 13)),
                              Text("Slot: $bookingSlot",
                                  style: const TextStyle(fontSize: 13)),

                              const SizedBox(height: 8),

                              Text(
                                "Deposit: RM $deposit",
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),

                              const SizedBox(height: 10),

                              Text(
                                receiptUrl.isEmpty
                                    ? "Receipt: Not uploaded ❌"
                                    : "Receipt: Uploaded ✅",
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: receiptUrl.isEmpty
                                      ? Colors.red
                                      : Colors.green,
                                ),
                              ),

                              if (receiptUrl.isNotEmpty) ...[
                                const SizedBox(height: 10),
                                SizedBox(
                                  width: double.infinity,
                                  height: 42,
                                  child: ElevatedButton.icon(
                                    onPressed: () => openUrl(receiptUrl),
                                    icon: const Icon(Icons.picture_as_pdf),
                                    label: const Text("Open PDF Receipt"),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          const Color(0xFF9BB39A),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
