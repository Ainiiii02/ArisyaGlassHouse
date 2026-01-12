import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'venue_detail_screen.dart';
import 'login_screen.dart';
import 'verify_email_screen.dart';
import 'session.dart';

class VenueHomeScreen extends StatelessWidget {
  const VenueHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final venues = <Map<String, String>>[
      {
        "title": "Corporate event",
        "image": "assets/corporate.jpg",
        "desc":
            "Professional corporate venue with modern setup and networking space."
      },
      {
        "title": "Birthday party",
        "image": "assets/party.jpg",
        "desc":
            "Perfect party venue with balloons, decorations and fun atmosphere."
      },
      {
        "title": "Wedding event",
        "image": "assets/wedding.jpg",
        "desc":
            "Luxury wedding venue with romantic ambience, stage and beautiful setup."
      },
    ];

    // ✅ JANGAN guna Scaffold dekat sini sebab MainNav dah ada Scaffold + BottomNav
    return Container(
      color: const Color(0xFFF7F1F3), // background lembut (tak hitam)
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 15),

            /// ✅ Header (CENTER + cantik)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                "Feature Venues",
                textAlign: TextAlign.center, // ✅ CENTER
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 30,
                  color: Colors.black, // ✅ semua ayat hitam
                ),
              ),
            ),

            const SizedBox(height: 20),

            /// ✅ List venues
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: venues.length,
                itemBuilder: (context, index) {
                  final venue = venues[index];

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 15),
                    child: Container(
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              venue["image"]!,
                              width: 130,
                              height: 120,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 12),

                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(right: 12),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    venue["title"]!,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Colors.black, // ✅ text hitam
                                    ),
                                  ),
                                  const SizedBox(height: 10),

                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: SizedBox(
                                      height: 32,
                                      child: ElevatedButton(
                                        onPressed: () async {
                                          // ✅ 1) Check login
                                          if (!Session.isLoggedIn) {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    const LoginScreen(),
                                              ),
                                            );
                                            return;
                                          }

                                          // ✅ 2) Check verify email
                                          final user =
                                              FirebaseAuth.instance.currentUser;
                                          await user?.reload();
                                          final updatedUser =
                                              FirebaseAuth.instance.currentUser;

                                          if (updatedUser != null &&
                                              !updatedUser.emailVerified) {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    VerifyEmailScreen(
                                                  email: updatedUser.email ?? "",
                                                ),
                                              ),
                                            );
                                            return;
                                          }

                                          // ✅ 3) Go detail
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => VenueDetailScreen(
                                                title: venue["title"]!,
                                                image: venue["image"]!,
                                                description: venue["desc"]!,
                                              ),
                                            ),
                                          );
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFF9BB39A),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                        ),
                                        child: const Text(
                                          "Book Now",
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
