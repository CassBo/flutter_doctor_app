import 'package:doctor_appointment_app/auth/login_or_register.dart';
import 'package:doctor_appointment_app/main_layout.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // Si el usuario está autenticado
          if (snapshot.hasData) {
            return const MainLayout();
          }
          // Si el usuario no está autenticado
          return const LoginOrRegister();
        },
      ),
    );
  }
}