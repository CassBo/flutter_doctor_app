import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { patient, doctor }

class AppUser {
  final String id;
  final String name;
  final String email;
  final UserRole role;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  factory AppUser.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return AppUser(
      id: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      role: (data['role'] == 'doctor') ? UserRole.doctor : UserRole.patient,
    );
  }
}

class Doctor extends AppUser {
  final String specialty;

  Doctor({
    required String id,
    required String name,
    required String email,
    required this.specialty,
  }) : super(id: id, name: name, email: email, role: UserRole.doctor);

  factory Doctor.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Doctor(
      id: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      specialty: data['specialty'] ?? '',
    );
  }
}
