import 'package:cloud_firestore/cloud_firestore.dart';

class Appointment {
  final String? id;
  final String patientId;
  final String doctorId;
  final DateTime date;
  final DateTime startTime;
  final DateTime endTime;
  final String reason;

  Appointment({
    this.id,
    required this.patientId,
    required this.doctorId,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.reason,
  });

  // Factory constructor to create an Appointment from a Firestore document
  factory Appointment.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Appointment(
      id: doc.id,
      patientId: data['patientId'] ?? '',
      doctorId: data['doctorId'] ?? '',
      date: (data['date'] as Timestamp).toDate(),
      startTime: (data['startTime'] as Timestamp).toDate(),
      endTime: (data['endTime'] as Timestamp).toDate(),
      reason: data['reason'] ?? '',
    );
  }

  // Method to convert an Appointment object to a Map for Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'patientId': patientId,
      'doctorId': doctorId,
      'date': Timestamp.fromDate(date),
      'startTime': Timestamp.fromDate(startTime),
      'endTime': Timestamp.fromDate(endTime),
      'reason': reason,
    };
  }
}
