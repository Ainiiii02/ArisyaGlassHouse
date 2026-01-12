import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class EditBookingScreen extends StatefulWidget {
  final String venueTitle;
  final String venueImage;
  final DateTime currentDate;
  final String currentSlot;

  const EditBookingScreen({
    super.key,
    required this.venueTitle,
    required this.venueImage,
    required this.currentDate,
    required this.currentSlot,
  });

  @override
  State<EditBookingScreen> createState() => _EditBookingScreenState();
}

class _EditBookingScreenState extends State<EditBookingScreen> {
  late DateTime focusedDay;
  DateTime? selectedDay;
  String? selectedSlot;

  final List<String> slots = [
    "Slot 1 (10:00 AM - 1:00 PM)",
    "Slot 2 (2:00 PM - 5:00 PM)",
    "Slot 3 (7:00 PM - 11:00 PM)",
  ];

  // contoh booked dates
  final List<DateTime> bookedDates = [
    DateTime(2025, 5, 21),
    DateTime(2025, 5, 24),
    DateTime(2025, 6, 2),
    DateTime(2026, 1, 10),
  ];

  bool isBooked(DateTime day) {
    return bookedDates.any((d) => isSameDay(d, day));
  }

  @override
  void initState() {
    super.initState();
    focusedDay = widget.currentDate;
    selectedDay = widget.currentDate;
    selectedSlot = widget.currentSlot;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Edit Booking",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          /// calendar
          Padding(
            padding: const EdgeInsets.all(12),
            child: TableCalendar(
              firstDay: DateTime(2020),
              lastDay: DateTime(2035),
              focusedDay: focusedDay,
              calendarFormat: CalendarFormat.month,
              startingDayOfWeek: StartingDayOfWeek.monday,
              selectedDayPredicate: (day) => isSameDay(day, selectedDay),

              enabledDayPredicate: (day) => !isBooked(day) || isSameDay(day, widget.currentDate),

              onDaySelected: (selected, focused) {
                if (isBooked(selected) && !isSameDay(selected, widget.currentDate)) return;

                setState(() {
                  selectedDay = selected;
                  focusedDay = focused;
                  selectedSlot = null;
                });
              },

              headerStyle: const HeaderStyle(
                titleCentered: true,
                formatButtonVisible: false,
              ),

              calendarStyle: CalendarStyle(
                outsideDaysVisible: false,
                selectedDecoration: const BoxDecoration(
                  color: Color(0xFF9BB39A),
                  shape: BoxShape.circle,
                ),
                todayDecoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  shape: BoxShape.circle,
                ),
              ),

              calendarBuilders: CalendarBuilders(
                disabledBuilder: (context, day, focusedDay) {
                  return Center(
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        "${day.day}",
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          const SizedBox(height: 10),

          /// Slot list
          if (selectedDay != null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: slots.map((slot) {
                  final isSelected = selectedSlot == slot;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedSlot = slot;
                      });
                    },
                    child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFFEAF4E8)
                            : Colors.white,
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF9BB39A)
                              : Colors.grey.shade300,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              slot,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                          if (isSelected)
                            const Icon(Icons.check_circle,
                                color: Color(0xFF9BB39A)),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],

          const Spacer(),

          /// save button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: (selectedDay == null || selectedSlot == null)
                    ? null
                    : () {
                        Navigator.pop(context, {
                          "date": selectedDay!,
                          "slot": selectedSlot!,
                        });
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9BB39A),
                  disabledBackgroundColor: Colors.grey.shade300,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  "Save Changes",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
