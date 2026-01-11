import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../screens/prime_ipo_dashboard.dart';
import 'signin.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {

        // 🔄 Waiting for Firebase auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // ✅ User logged in → Go to Prime IPO Dashboard
        if (snapshot.hasData) {
          return const PrimeIPODashboard();
        }

        // ❌ User not logged in → Sign In
        return const SigninPage();
      },
    );
  }
}
