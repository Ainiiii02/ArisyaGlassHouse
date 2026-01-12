import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

void main() {
  runApp(const UiPreviewApp());
}

/// ✅ GLOBAL dummy booking data (auto appear in Profile)
class BookingStore {
  static bool hasBooking = false;

  static String venueTitle = "";
  static String eventName = "";
  static String eventType = "";
  static DateTime bookingDate = DateTime.now();
  static String bookingSlot = "";
  static double depositPaid = 0;
  static String paymentMethod = "QR Payment";
  static String receiptFileName = "receipt.pdf";
}

class UiPreviewApp extends StatelessWidget {
  const UiPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaleFactor: 1.0, // ✅ lock font scale
          ),
          child: child!,
        );
      },
      home: const MainNavPreview(),
    );
  }
}

/// ✅ MAIN NAV BAR
class MainNavPreview extends StatefulWidget {
  const MainNavPreview({super.key});

  @override
  State<MainNavPreview> createState() => _MainNavPreviewState();
}

class _MainNavPreviewState extends State<MainNavPreview> {
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const VenueHomePreview(),
      const CalendarAvailabilityPreview(),
      const ProfilePreview(),
    ];

    return Scaffold(
      body: SafeArea(child: pages[currentIndex]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        selectedItemColor: Colors.black,
        onTap: (i) => setState(() => currentIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: ""),
        ],
      ),
    );
  }
}

/// ✅ HOME SCREEN (Feature Venues)
class VenueHomePreview extends StatelessWidget {
  const VenueHomePreview({super.key});

  @override
  Widget build(BuildContext context) {
    final venues = [
      {
        "title": "Corporate event",
        "desc": "Professional corporate venue with modern setup and networking space.",
      },
      {
        "title": "Birthday party",
        "desc": "Perfect party venue with balloons, decorations and fun atmosphere.",
      },
      {
        "title": "Wedding event",
        "desc": "Luxury wedding venue with romantic ambience, stage and beautiful setup.",
      },
    ];

    return Container(
      color: const Color(0xFFF9F1FA),
      child: Column(
        children: [
          const SizedBox(height: 15),

          Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              "Feature\nVenues",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 34,
                color: Colors.red,
              ),
            ),
          ),

          const SizedBox(height: 20),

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
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.2),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        )
                      ],
                    ),
                    child: Row(
                      children: [
                        /// ✅ Dummy Image box
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            width: 130,
                            height: 120,
                            color: Colors.grey.shade200,
                            child: const Icon(Icons.image, size: 40, color: Colors.grey),
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                venue["title"]!,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Colors.red,
                                ),
                              ),
                              const SizedBox(height: 10),

                              Align(
                                alignment: Alignment.centerRight,
                                child: SizedBox(
                                  height: 32,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => VenueDetailPreview(
                                            title: venue["title"]!,
                                            description: venue["desc"]!,
                                          ),
                                        ),
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF9BB39A),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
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
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// ✅ VENUE DETAIL SCREEN
class VenueDetailPreview extends StatelessWidget {
  final String title;
  final String description;

  const VenueDetailPreview({
    super.key,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Venue Detail")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                height: 180,
                width: double.infinity,
                color: Colors.grey.shade300,
                child: const Icon(Icons.image, size: 60, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 14),

            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                title,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),

            Text(
              description,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9BB39A),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () async {
                  // ✅ go to booking with selected date
                  final picked = await Navigator.push<Map<String, dynamic>>(
                    context,
                    MaterialPageRoute(builder: (_) => const CalendarAvailabilityPreview()),
                  );

                  if (picked != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => VenueBookingPreview(
                          venueTitle: title,
                          bookingDate: picked["date"],
                          bookingSlot: picked["slot"],
                        ),
                      ),
                    );
                  }
                },
                child: const Text(
                  "Continue Booking",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}

/// ✅ CALENDAR + SLOT AVAILABILITY
class CalendarAvailabilityPreview extends StatefulWidget {
  const CalendarAvailabilityPreview({super.key});

  @override
  State<CalendarAvailabilityPreview> createState() => _CalendarAvailabilityPreviewState();
}

class _CalendarAvailabilityPreviewState extends State<CalendarAvailabilityPreview> {
  DateTime focusedDay = DateTime.now();
  DateTime? selectedDay;
  String selectedSlot = "";

  final List<String> timeSlots = [
    "Slot 1 (10:00 AM - 3:00 PM)",
    "Slot 2 (4:00 PM - 10:00 PM)",
  ];

  /// Dummy booked slots
  final Map<DateTime, List<String>> bookedSlots = {
    DateTime.utc(2026, 2, 20): ["Slot 1 (10:00 AM - 3:00 PM)"],
    DateTime.utc(2026, 2, 25): ["Slot 2 (4:00 PM - 10:00 PM)"],
    DateTime.utc(2026, 2, 27): [
      "Slot 1 (10:00 AM - 3:00 PM)",
      "Slot 2 (4:00 PM - 10:00 PM)"
    ],
  };

  bool isDateFullyBooked(DateTime day) {
    final normalized = DateTime.utc(day.year, day.month, day.day);
    final booked = bookedSlots[normalized] ?? [];
    return booked.length == timeSlots.length;
  }

  bool isSlotBooked(DateTime day, String slot) {
    final normalized = DateTime.utc(day.year, day.month, day.day);
    final booked = bookedSlots[normalized] ?? [];
    return booked.contains(slot);
  }

  String formatDate(DateTime d) => "${d.day}/${d.month}/${d.year}";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Select Date")),
      body: Column(
        children: [
          const SizedBox(height: 10),

          TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2100, 12, 31),
            focusedDay: focusedDay,
            headerStyle: const HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
            ),
            selectedDayPredicate: (day) => isSameDay(selectedDay, day),
            onDaySelected: (selected, focused) {
              if (isDateFullyBooked(selected)) return;

              setState(() {
                selectedDay = selected;
                focusedDay = focused;
                selectedSlot = "";
              });
            },
            calendarStyle: CalendarStyle(
              todayDecoration: BoxDecoration(
                color: Colors.grey.shade300,
                shape: BoxShape.circle,
              ),
              selectedDecoration: const BoxDecoration(
                color: Color(0xFF9BB39A),
                shape: BoxShape.circle,
              ),
            ),
            calendarBuilders: CalendarBuilders(
              defaultBuilder: (context, day, focused) {
                if (isDateFullyBooked(day)) {
                  return Center(
                    child: Text(
                      "${day.day}",
                      style: const TextStyle(
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  );
                }
                return null;
              },
            ),
          ),

          const SizedBox(height: 16),

          if (selectedDay != null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Available Slots (${formatDate(selectedDay!)})",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
            ),
            const SizedBox(height: 10),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: timeSlots.map((slot) {
                  final booked = isSlotBooked(selectedDay!, slot);
                  final selected = selectedSlot == slot;

                  return GestureDetector(
                    onTap: booked
                        ? null
                        : () => setState(() {
                              selectedSlot = slot;
                            }),
                    child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      decoration: BoxDecoration(
                        color: booked
                            ? Colors.grey.shade200
                            : selected
                                ? const Color(0xFF9BB39A)
                                : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            slot,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: booked
                                  ? Colors.grey
                                  : selected
                                      ? Colors.white
                                      : Colors.black,
                            ),
                          ),
                          Text(
                            booked ? "Unavailable" : "Available",
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: booked
                                  ? Colors.grey
                                  : selected
                                      ? Colors.white
                                      : Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],

          const Spacer(),

          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: (selectedDay == null || selectedSlot.isEmpty)
                    ? null
                    : () {
                        Navigator.pop(context, {
                          "date": selectedDay!,
                          "slot": selectedSlot,
                        });
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9BB39A),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text("Continue", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ✅ BOOKING SCREEN (simple)
class VenueBookingPreview extends StatefulWidget {
  final String venueTitle;
  final DateTime bookingDate;
  final String bookingSlot;

  const VenueBookingPreview({
    super.key,
    required this.venueTitle,
    required this.bookingDate,
    required this.bookingSlot,
  });

  @override
  State<VenueBookingPreview> createState() => _VenueBookingPreviewState();
}

class _VenueBookingPreviewState extends State<VenueBookingPreview> {
  final TextEditingController eventNameC = TextEditingController();
  String selectedEventType = "";

  List<String> getEventOptions() {
    if (widget.venueTitle.toLowerCase().contains("corporate")) {
      return ["Meeting", "Conference/Seminar", "Opening Launch"];
    }
    if (widget.venueTitle.toLowerCase().contains("wedding")) {
      return ["Traditional", "Garden", "Indoor & Wedding"];
    }
    return ["Birthday Party", "Graduation Party", "Farewell Party"];
  }

  double getDeposit() {
    if (widget.venueTitle.toLowerCase().contains("corporate")) return 4000 * 0.3;
    if (widget.venueTitle.toLowerCase().contains("wedding")) return 8000 * 0.3;
    return 2500 * 0.3;
  }

  String formatDate(DateTime d) => "${d.day}/${d.month}/${d.year}";

  @override
  Widget build(BuildContext context) {
    final options = getEventOptions();

    return Scaffold(
      appBar: AppBar(title: const Text("Venue Booking")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 160,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.image, size: 60, color: Colors.grey),
            ),
            const SizedBox(height: 14),

            Text(widget.venueTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 20),

            const Text("Event Name", style: TextStyle(fontWeight: FontWeight.bold)),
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

            const Text("Event Type", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: options.map((item) {
                final isSelected = selectedEventType == item;
                return GestureDetector(
                  onTap: () => setState(() => selectedEventType = item),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF9BB39A) : Colors.grey.shade200,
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

            const Text("Booking Date", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                "${formatDate(widget.bookingDate)}",
                style: const TextStyle(fontSize: 13),
              ),
            ),

            const SizedBox(height: 14),

            const Text("Slot", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(widget.bookingSlot, style: const TextStyle(fontSize: 13)),
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9BB39A),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () {
                  if (eventNameC.text.trim().isEmpty || selectedEventType.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Please fill event name & type")),
                    );
                    return;
                  }

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PaymentQrPreview(
                        venueTitle: widget.venueTitle,
                        eventName: eventNameC.text.trim(),
                        eventType: selectedEventType,
                        bookingDate: widget.bookingDate,
                        bookingSlot: widget.bookingSlot,
                        depositPaid: getDeposit(),
                      ),
                    ),
                  );
                },
                child: Text("Continue (Deposit RM ${getDeposit().toStringAsFixed(0)})",
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ✅ PAYMENT QR SCREEN (Upload receipt dummy)
class PaymentQrPreview extends StatelessWidget {
  final String venueTitle;
  final String eventName;
  final String eventType;
  final DateTime bookingDate;
  final String bookingSlot;
  final double depositPaid;

  const PaymentQrPreview({
    super.key,
    required this.venueTitle,
    required this.eventName,
    required this.eventType,
    required this.bookingDate,
    required this.bookingSlot,
    required this.depositPaid,
  });

  String formatDate(DateTime d) => "${d.day}/${d.month}/${d.year}";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Payment")),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            /// ✅ Payment Summary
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
                  const Text("Total deposit", style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text("RM ${depositPaid.toStringAsFixed(0)}", style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text("Venue: $venueTitle"),
                  Text("Event: $eventName"),
                  Text("Type: $eventType"),
                  Text("Date: ${formatDate(bookingDate)}"),
                  Text("Slot: $bookingSlot"),
                ],
              ),
            ),

            const SizedBox(height: 18),

            const Text("Scan QR Code to Pay",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),

            const SizedBox(height: 14),

            /// ✅ QR PLACEHOLDER
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: 250,
                height: 250,
                color: Colors.white,
                child: const Center(
                  child: Icon(Icons.qr_code_2, size: 150, color: Colors.black),
                ),
              ),
            ),

            const SizedBox(height: 18),

            /// ✅ Upload Receipt Dummy
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Upload receipt (PDF)", style: TextStyle(fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.upload),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Dummy upload done ✅")),
                      );
                    },
                  ),
                ],
              ),
            ),

            const Spacer(),

            /// ✅ Continue => success + store booking
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9BB39A),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () {
                  // ✅ Save booking to store (so profile auto show)
                  BookingStore.hasBooking = true;
                  BookingStore.venueTitle = venueTitle;
                  BookingStore.eventName = eventName;
                  BookingStore.eventType = eventType;
                  BookingStore.bookingDate = bookingDate;
                  BookingStore.bookingSlot = bookingSlot;
                  BookingStore.depositPaid = depositPaid;
                  BookingStore.paymentMethod = "QR Payment";
                  BookingStore.receiptFileName = "receipt.pdf";

                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const PaymentSuccessPreview()),
                  );
                },
                child: const Text("Continue", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ✅ PAYMENT SUCCESS SCREEN
class PaymentSuccessPreview extends StatelessWidget {
  const PaymentSuccessPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.3),
      body: Center(
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(horizontal: 18),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 64),
              const SizedBox(height: 12),
              const Text("Transaction Success",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 10),
              const Text(
                "Congratulations! You can see your booking details in Profile screen.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 18),

              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF9BB39A),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text("Back", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ✅ PROFILE SCREEN (auto show booking)
class ProfilePreview extends StatelessWidget {
  const ProfilePreview({super.key});

  String formatDate(DateTime d) => "${d.day}/${d.month}/${d.year}";

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF9F1FA),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            const Text("Profile", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: const [
                  CircleAvatar(radius: 24, child: Icon(Icons.person)),
                  SizedBox(width: 12),
                  Text("User Preview", style: TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ),

            const SizedBox(height: 20),
            const Text("Booking Details", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),

            if (!BookingStore.hasBooking)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text("No booking yet. Complete a booking to view details."),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.2),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Venue: ${BookingStore.venueTitle}", style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text("Event: ${BookingStore.eventName}"),
                    Text("Type: ${BookingStore.eventType}"),
                    Text("Date: ${formatDate(BookingStore.bookingDate)}"),
                    Text("Slot: ${BookingStore.bookingSlot}"),
                    const Divider(height: 22),
                    Text("Deposit Paid: RM ${BookingStore.depositPaid.toStringAsFixed(0)}",
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text("Payment Method: ${BookingStore.paymentMethod}"),
                    Text("Receipt: ${BookingStore.receiptFileName}"),
                  ],
                ),
              ),

            const Spacer(),
            const Text(
              "This is UI Preview Mode (for report screenshot).",
              style: TextStyle(color: Colors.grey, fontSize: 12),
            )
          ],
        ),
      ),
    );
  }
}
