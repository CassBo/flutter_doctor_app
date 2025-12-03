import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:doctor_appointment_app/auth/login_or_register.dart';
import 'package:doctor_appointment_app/main_layout.dart';
import 'package:doctor_appointment_app/models/user.dart';
import 'package:doctor_appointment_app/screens/doctor_main_page.dart'; // Importar la nueva página principal del doctor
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
          // Si el usuario no está autenticado
          if (!snapshot.hasData) {
            return const LoginOrRegister();
          }

          // Si el usuario está autenticado, verificar su rol
          return FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance.collection('users').doc(snapshot.data!.uid).get(),
            builder: (context, userSnapshot) {
              if (userSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (userSnapshot.hasError) {
                return const Center(child: Text('Error al cargar los datos del usuario.'));
              }
              if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
                // Si no hay datos del usuario, podría ser un error o un usuario anónimo
                return const LoginOrRegister();
              }

              final user = AppUser.fromFirestore(userSnapshot.data!);

              if (user.role == UserRole.doctor) {
                // Redirigir al doctor a la nueva página principal
                return const DoctorMainPage();
              } else {
                return const MainLayout();
              }
            },
          );
        },
      ),
    );
  }
}
