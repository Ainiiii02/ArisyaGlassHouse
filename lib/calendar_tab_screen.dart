import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class CalendarTabScreen extends StatefulWidget {
  const CalendarTabScreen({super.key});

  @override
  State<CalendarTabScreen> createState() => _CalendarTabScreenState();
}

class _CalendarTabScreenState extends State<CalendarTabScreen> {
  DateTime focusedDay = DateTime.now();
  DateTime? selectedDay;

  final Map<DateTime, List<String>> bookedSlots = {
    DateTime.utc(2025, 1, 5): ["Slot 1"],
    DateTime.utc(2025, 1, 8): ["Slot 2"],
    DateTime.utc(2025, 1, 10): ["Slot 1", "Slot 2"],
  };

  final List<String> timeSlots = ["Slot 1", "Slot 2"];

  DateTime normalize(DateTime d) => DateTime.utc(d.year, d.month, d.day);

  bool isFullyBooked(DateTime day) {
    final booked = bookedSlots[normalize(day)] ?? [];
    return booked.length == timeSlots.length;
  }

  String formatDate(DateTime date) => "${date.day}/${date.month}/${date.year}";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Calendar Availability")),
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
              setState(() {
                selectedDay = selected;
                focusedDay = focused;
              });
            },
            onPageChanged: (focused) => focusedDay = focused,
            calendarBuilders: CalendarBuilders(
              defaultBuilder: (context, day, _) {
                if (isFullyBooked(day)) {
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
                  "Selected: ${formatDate(selectedDay!)}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 10),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: timeSlots.map((slot) {
                  final booked = (bookedSlots[normalize(selectedDay!)] ?? []).contains(slot);

                  return Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: booked ? Colors.grey.shade200 : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(slot, style: const TextStyle(fontWeight: FontWeight.w600)),
                        Text(
                          booked ? "Unavailable" : "Available",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: booked ? Colors.grey : Colors.green,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ]
        ],
      ),
    );
  }
}
