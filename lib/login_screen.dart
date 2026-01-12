import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'signup_screen.dart';
import 'forgot_password_screen.dart';
import 'verify_email_screen.dart';
import 'main_nav.dart';
import 'session.dart';

// ✅ Admin dashboard import
import 'admin/admin_nav.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailC = TextEditingController();
  final TextEditingController passwordC = TextEditingController();
  final TextEditingController adminIdC = TextEditingController();

  bool showPassword = false;
  bool loading = false;
  bool isAdmin = false;

  @override
  void dispose() {
    emailC.dispose();
    passwordC.dispose();
    adminIdC.dispose();
    super.dispose();
  }

  Future<void> login() async {
    final email = emailC.text.trim();
    final password = passwordC.text.trim();
    final adminIdInput = adminIdC.text.trim();

    // ✅ basic validation
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Sila isi email & password")),
      );
      return;
    }

    // ✅ kalau admin tick tapi admin id kosong
    if (isAdmin && adminIdInput.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Sila isi Admin ID")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      // ✅ 1) LOGIN FirebaseAuth dulu (jangan access Firestore sebelum login)
      final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = cred.user;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Login gagal ❌")),
        );
        return;
      }

      // ✅ refresh user
      await user.reload();
      final updatedUser = FirebaseAuth.instance.currentUser;

      if (updatedUser == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Login gagal ❌")),
        );
        return;
      }

      // ✅ 2) check email verified (untuk USER sahaja)
      if (!isAdmin && !updatedUser.emailVerified) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Sila verify email dulu ✅")),
        );

        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => VerifyEmailScreen(email: updatedUser.email ?? ""),
          ),
        );
        return;
      }

      // ✅ 3) Kalau ADMIN -> check adminId dari Firestore (SELEPAS login)
      if (isAdmin) {
        final doc = await FirebaseFirestore.instance
            .collection("settings")
            .doc("admin")
            .get();

        final validAdminId = doc.data()?["adminId"];

        debugPrint("Admin ID Firestore: $validAdminId");
        debugPrint("Admin ID Input: $adminIdInput");
        debugPrint("Logged UID: ${updatedUser.uid}");
        debugPrint("Logged Email: ${updatedUser.email}");

        if (validAdminId == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Admin ID belum diset dalam Firestore")),
          );
          // logout supaya tak kekal login sebagai user biasa
          await FirebaseAuth.instance.signOut();
          Session.isLoggedIn = false;
          Session.username = "";
          return;
        }

        if (adminIdInput != validAdminId) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Admin ID salah ❌")),
          );
          await FirebaseAuth.instance.signOut();
          Session.isLoggedIn = false;
          Session.username = "";
          return;
        }
      }

      // ✅ 4) Session set
      Session.username = updatedUser.email ?? "";
      Session.isLoggedIn = true;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Login berjaya ✅")),
      );

      if (!mounted) return;

      // ✅ 5) Navigate
      if (isAdmin) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AdminNav()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainNav()),
        );
      }
    } on FirebaseAuthException catch (e) {
      debugPrint("FirebaseAuth Error Code: ${e.code}");
      debugPrint("FirebaseAuth Error Message: ${e.message}");

      String msg = "Login gagal ❌ (${e.code})";

      if (e.code == "user-not-found") {
        msg = "Account tidak wujud ❌";
      } else if (e.code == "wrong-password") {
        msg = "Password salah ❌";
      } else if (e.code == "invalid-email") {
        msg = "Email tidak valid ❌";
      } else if (e.code == "invalid-credential") {
        msg = "Email atau password salah ❌";
      } else if (e.code == "operation-not-allowed") {
        msg = "Email/Password belum ENABLE dekat Firebase Console ❌";
      } else if (e.code == "network-request-failed") {
        msg = "Internet bermasalah / tiada network ❌";
      } else if (e.code == "too-many-requests") {
        msg = "Terlalu banyak cubaan. Cuba lagi nanti ❌";
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              "assets/bg.jpg",
              fit: BoxFit.cover,
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              padding: const EdgeInsets.all(20),
              height: MediaQuery.of(context).size.height * 0.55,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Column(
                children: [
                  const Text(
                    "LOGIN",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),

                  _input(
                    controller: emailC,
                    hint: "Email",
                    icon: Icons.email_outlined,
                    showIdSuffix: true,
                  ),
                  const SizedBox(height: 14),

                  _input(
                    controller: passwordC,
                    hint: "Password",
                    icon: Icons.lock_outline,
                    isPassword: true,
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      Transform.scale(
                        scale: 0.9,
                        child: Checkbox(
                          value: isAdmin,
                          onChanged: (value) {
                            setState(() {
                              isAdmin = value ?? false;
                              if (!isAdmin) adminIdC.clear();
                            });
                          },
                        ),
                      ),
                      const Text("Admin", style: TextStyle(color: Colors.black)),
                    ],
                  ),

                  if (isAdmin) ...[
                    const SizedBox(height: 10),
                    _input(
                      controller: adminIdC,
                      hint: "Admin ID",
                      icon: Icons.verified_user_outlined,
                    ),
                  ],

                  const SizedBox(height: 6),

                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ForgotPasswordScreen(),
                          ),
                        );
                      },
                      child: const Text(
                        "Forgot your password?",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      onPressed: loading ? null : login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF9BB39A),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: loading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "Login",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),

                  const Spacer(),

                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SignUpScreen()),
                      );
                    },
                    child: const Text(
                      "Don’t have an account? Register",
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _input({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    bool showIdSuffix = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword ? !showPassword : false,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  showPassword ? Icons.visibility_off : Icons.visibility,
                ),
                onPressed: () {
                  setState(() => showPassword = !showPassword);
                },
              )
            : null,
        suffixText: showIdSuffix ? "/id" : null,
        suffixStyle: const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.bold,
        ),
        filled: true,
        fillColor: const Color(0xFFE3E9E2),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
