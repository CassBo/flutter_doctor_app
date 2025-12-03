import 'package:doctor_appointment_app/models/user.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:doctor_appointment_app/models/appointment.dart';
import 'package:doctor_appointment_app/services/firestore_service.dart';
import 'package:intl/intl.dart';

class DoctorAppointmentsScreen extends StatefulWidget {
  @override
  _DoctorAppointmentsScreenState createState() =>
      _DoctorAppointmentsScreenState();
}

class _DoctorAppointmentsScreenState extends State<DoctorAppointmentsScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final String _userId = FirebaseAuth.instance.currentUser!.uid;
  String? _specialty;

  @override
  void initState() {
    super.initState();
    _loadDoctorSpecialty();
  }

  Future<void> _loadDoctorSpecialty() async {
    final userDoc =
    await FirebaseFirestore.instance.collection('users').doc(_userId).get();
    if (userDoc.exists) {
      final doctor = Doctor.fromFirestore(userDoc);
      setState(() {
        _specialty = doctor.specialty;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Citas Programadas'),
      ),
      body: _specialty == null
          ? Center(child: CircularProgressIndicator())
          : StreamBuilder<List<Appointment>>(
        stream: _firestoreService.getAppointmentsBySpecialty(_specialty!),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Text('Error: ${snapshot.error}');
          }
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }
          List<Appointment> appointments = snapshot.data!;
          return ListView.builder(
            itemCount: appointments.length,
            itemBuilder: (context, index) {
              Appointment appointment = appointments[index];
              return ListTile(
                title: Text(appointment.patientName),
                subtitle: Text(
                    '${appointment.reason}\n${DateFormat.yMd('es_ES').add_jm().format(appointment.startTime)}'),
              );
            },
          );
        },
      ),
    );
  }
}
