import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class CalendarPickScreen extends StatefulWidget {
  const CalendarPickScreen({super.key});

  @override
  State<CalendarPickScreen> createState() => _CalendarPickScreenState();
}

class _CalendarPickScreenState extends State<CalendarPickScreen> {
  DateTime focusedDay = DateTime.now();
  DateTime? selectedDay;

  String selectedSlot = "";

  /// ✅ Dummy booking data (nanti awak boleh tukar ke Firestore)
  /// Format: Date -> booked slot list
  final Map<DateTime, List<String>> bookedSlots = {
    DateTime.utc(2025, 1, 5): ["Slot 1 (10:00 AM - 3:00 PM)"],
    DateTime.utc(2025, 1, 8): ["Slot 2 (4:00 PM - 10:00 PM)"],
    DateTime.utc(2025, 1, 10): [
      "Slot 1 (10:00 AM - 3:00 PM)",
      "Slot 2 (4:00 PM - 10:00 PM)"
    ], // ✅ fully booked
  };

  final List<String> timeSlots = [
    "Slot 1 (10:00 AM - 3:00 PM)",
    "Slot 2 (4:00 PM - 10:00 PM)",
  ];

  /// ✅ Normalize date to compare (ignore time)
  DateTime normalize(DateTime day) {
    return DateTime.utc(day.year, day.month, day.day);
  }

  /// ✅ Check if date is fully booked
  bool isDateFullyBooked(DateTime day) {
    final normalized = normalize(day);
    final booked = bookedSlots[normalized] ?? [];
    return booked.length == timeSlots.length;
  }

  /// ✅ Check if slot is booked
  bool isSlotBooked(DateTime day, String slot) {
    final normalized = normalize(day);
    final booked = bookedSlots[normalized] ?? [];
    return booked.contains(slot);
  }

  String formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    final hasSelectedDay = selectedDay != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Date & Slot"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: Column(
        children: [
          const SizedBox(height: 10),

          /// ✅ Calendar
          TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2100, 12, 31),
            focusedDay: focusedDay,

            headerStyle: const HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
            ),

            selectedDayPredicate: (day) => isSameDay(selectedDay, day),

            /// ✅ When user select date
            onDaySelected: (selected, focused) {
              if (isDateFullyBooked(selected)) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("This date is fully booked ❌"),
                  ),
                );
                return;
              }

              setState(() {
                selectedDay = selected;
                focusedDay = focused;
                selectedSlot = ""; // reset slot when new date selected
              });
            },

            onPageChanged: (focused) => focusedDay = focused,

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

            /// ✅ Fully booked date display strike through
            calendarBuilders: CalendarBuilders(
              defaultBuilder: (context, day, focusedDay) {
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

          /// ✅ Slot Availability Section
          if (hasSelectedDay) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Available Slots (${formatDate(selectedDay!)})",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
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
                        : () {
                            setState(() {
                              selectedSlot = slot;
                            });
                          },
                    child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 14),
                      decoration: BoxDecoration(
                        color: booked
                            ? Colors.grey.shade200
                            : selected
                                ? const Color(0xFF9BB39A)
                                : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: booked
                              ? Colors.grey.shade300
                              : selected
                                  ? const Color(0xFF9BB39A)
                                  : Colors.grey.shade300,
                        ),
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
                              fontSize: 14,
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

          /// ✅ Continue Button
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: (selectedDay == null || selectedSlot.isEmpty)
                    ? null
                    : () {
                        /// ✅ return result to VenueBookingScreen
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
                child: const Text(
                  "Continue",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
