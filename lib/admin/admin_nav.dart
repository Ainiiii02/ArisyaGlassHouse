import 'package:flutter/material.dart';

import 'admin_dashboard_screen.dart';
import 'admin_bookings_screen.dart';
import 'admin_venues_screen.dart';
import 'admin_users_screen.dart'; // ✅ tab users simple list

class AdminNav extends StatefulWidget {
  const AdminNav({super.key});

  @override
  State<AdminNav> createState() => _AdminNavState();
}

class _AdminNavState extends State<AdminNav> {
  int index = 0;

  final pages = const [
    AdminDashboardScreen(),
    AdminBookingsScreen(),
    AdminVenuesScreen(),
    AdminUsersScreen(), // ✅ tab users (tanpa AppBar/back)
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: pages[index]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        selectedItemColor: Colors.black,
        onTap: (i) => setState(() => index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.location_city), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: ""),
        ],
      ),
    );
  }
}
