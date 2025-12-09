import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'auth_service.dart';
import 'verifyemail.dart';

class Wrapper extends StatefulWidget {
  const Wrapper({super.key});

  @override
  State<Wrapper> createState() => _WrapperState();
}

class _WrapperState extends State<Wrapper> {
  final AuthService _auth = AuthService();
  User? user;

  @override
  void initState() {
    super.initState();

    // ✅ Run _checkAuth() safely after first frame is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAuth();
    });
  }

  Future<void> _checkAuth() async {
    print("🔍 Checking authentication state...");

    user = FirebaseAuth.instance.currentUser;
    print("👤 Current user: $user");

    // ✅ Case 1: No user signed in
    if (user == null) {
      print("➡️ No user found. Navigating to /login");
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/login');
      return;
    }

    // ✅ Case 2: Check if credentials expired or relogin needed
    final needsRelogin = await _auth.shouldForceRelogin();
    print("🔐 Needs relogin: $needsRelogin");

    if (needsRelogin) {
      print("🚪 Signing out user (expired session).");
      await _auth.safeSignOut();
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/login');
      return;
    }

    // ✅ Case 3: Email not verified
    if (!user!.emailVerified) {
      print("📧 Email not verified. Navigating to VerifyEmailPage...");
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const VerifyEmailPage()),
      );
      return;
    }

    // ✅ Case 4: Verified user
    print("✅ User verified and logged in! Navigating to /home");
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed('/home');
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
