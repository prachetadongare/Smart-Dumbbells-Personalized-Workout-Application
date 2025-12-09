import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'auth_service.dart';

class VerifyEmailPage extends StatefulWidget {
  const VerifyEmailPage({super.key});

  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  final AuthService _auth = AuthService();
  bool isLoading = false;
  User? user;

  @override
  void initState() {
    super.initState();
    user = FirebaseAuth.instance.currentUser;
  }

  Future<void> _checkVerified() async {
    setState(() => isLoading = true);
    await user?.reload();
    user = FirebaseAuth.instance.currentUser;

    if (!mounted) return; // ✅ Prevents using context after async

    if (user != null && user!.emailVerified) {
      Navigator.of(context).pushReplacementNamed('/gender');
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Email not verified yet.")));
    }

    if (mounted) setState(() => isLoading = false);
  }

  Future<void> _resendVerification() async {
    if (user == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("No user to verify.")));
      return;
    }

    try {
      await user!.sendEmailVerification();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Verification email resent. Check your inbox."),
        ),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_auth.userFriendlyError(e))));
    }
  }

  Future<void> _logout() async {
    await _auth.safeSignOut();
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Verify Email")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              "A verification link has been sent to your email. Please verify and then tap 'I verified'.",
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: isLoading ? null : _checkVerified,
              child: const Text("I verified"),
            ),
            ElevatedButton(
              onPressed: isLoading ? null : _resendVerification,
              child: const Text("Resend verification email"),
            ),
            TextButton(onPressed: _logout, child: const Text("Logout")),
          ],
        ),
      ),
    );
  }
}
