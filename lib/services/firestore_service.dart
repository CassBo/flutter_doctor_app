import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/appointment.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Create a new appointment
  Future<void> addAppointment(Appointment appointment) {
    return _db.collection('appointments').add(appointment.toFirestore());
  }

  // Get a stream of appointments
  Stream<List<Appointment>> getAppointments() {
    return _db.collection('appointments').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Appointment.fromFirestore(doc)).toList());
  }

  // Update an appointment
  Future<void> updateAppointment(String id, Appointment appointment) {
    return _db
        .collection('appointments')
        .doc(id)
        .update(appointment.toFirestore());
  }

  // Delete an appointment
  Future<void> deleteAppointment(String id) {
    return _db.collection('appointments').doc(id).delete();
  }
}
