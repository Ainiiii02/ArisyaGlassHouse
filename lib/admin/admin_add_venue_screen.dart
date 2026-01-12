import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminAddVenueScreen extends StatefulWidget {
  const AdminAddVenueScreen({super.key});

  @override
  State<AdminAddVenueScreen> createState() => _AdminAddVenueScreenState();
}

class _AdminAddVenueScreenState extends State<AdminAddVenueScreen> {
  final titleC = TextEditingController();
  final descC = TextEditingController();
  final locC = TextEditingController();
  final priceC = TextEditingController();
  final capC = TextEditingController();

  bool loading = false;

  Future<void> addVenue() async {
    if (titleC.text.trim().isEmpty) return;

    setState(() => loading = true);

    await FirebaseFirestore.instance.collection("venues").add({
      "title": titleC.text.trim(),
      "desc": descC.text.trim(),
      "location": locC.text.trim(),
      "pricePerHour": int.tryParse(priceC.text.trim()) ?? 0,
      "capacity": int.tryParse(capC.text.trim()) ?? 0,
      "createdAt": FieldValue.serverTimestamp(),
    });

    setState(() => loading = false);

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F1F3),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        title: const Text("Add Venue"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: ListView(
          children: [
            _field(titleC, "Venue Title"),
            _field(descC, "Description"),
            _field(locC, "Location"),
            _field(priceC, "Price Per Hour (RM)", num: true),
            _field(capC, "Capacity", num: true),
            const SizedBox(height: 20),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9BB39A),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: loading ? null : addVenue,
                child: loading
                    ? const CircularProgressIndicator(color: Colors.black)
                    : const Text("Add Venue",
                        style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String hint, {bool num = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        keyboardType: num ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: const Color(0xFFE3E9E2),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}
