import 'package:cloud_firestore/cloud_firestore.dart';

class Appointment {
  final String? id;
  final String patientId;
  final String patientName;
  final String doctorId;
  final DateTime startTime;
  final String reason;

  Appointment({
    this.id,
    required this.patientId,
    required this.patientName,
    required this.doctorId,
    required this.startTime,
    required this.reason,
  });

  // Constructor factory para crear una Cita desde un documento de Firestore
  factory Appointment.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Appointment(
      id: doc.id,
      patientId: data['patientId'] ?? '',
      patientName: data['patientName'] ?? '',
      doctorId: data['doctorId'] ?? '',
      startTime: (data['startTime'] as Timestamp).toDate(),
      reason: data['reason'] ?? '',
    );
  }

  // Método para convertir un objeto Cita a un Mapa para Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'patientId': patientId,
      'patientName': patientName,
      'doctorId': doctorId,
      'startTime': Timestamp.fromDate(startTime),
      'reason': reason,
    };
  }
}
