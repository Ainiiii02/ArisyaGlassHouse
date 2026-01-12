import 'package:flutter/material.dart';
import 'calendar_pick_screen.dart';
import 'venue_booking_screen.dart';

class VenueDetailScreen extends StatelessWidget {
  final String title;
  final String image;
  final String description;

  const VenueDetailScreen({
    super.key,
    required this.title,
    required this.image,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Column(
        children: [
          Image.asset(image, height: 220, width: double.infinity, fit: BoxFit.cover),
          const SizedBox(height: 16),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(description),
          ),

          const Spacer(),

          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: () async {
                  final result = await Navigator.push<Map<String, dynamic>>(
                    context,
                    MaterialPageRoute(builder: (_) => const CalendarPickScreen()),
                  );

                  if (!context.mounted) return;

                  if (result != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => VenueBookingScreen(
                          venueTitle: title,
                          venueImage: image,
                          bookingDate: result["date"],
                        ),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9BB39A),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text("Book Now"),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
