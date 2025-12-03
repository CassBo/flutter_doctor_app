import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard del Paciente'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('appointments').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData) {
            return const Center(child: Text('No hay datos de citas.'));
          }

          final appointments = snapshot.data!.docs;
          final totalAppointments = appointments.length;

          final upcomingAppointments = appointments.where((apt) {
            final data = apt.data() as Map<String, dynamic>?;
            if (data != null && data.containsKey('startTime') && data['startTime'] is Timestamp) {
              final aptTime = (data['startTime'] as Timestamp).toDate();
              return aptTime.isAfter(DateTime.now());
            }
            return false;
          }).length;

          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('users').where('role', isEqualTo: 'patient').snapshots(),
            builder: (context, userSnapshot) {
              if (userSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!userSnapshot.hasData) {
                return const Center(child: Text('No hay datos de pacientes.'));
              }

              final totalPatients = userSnapshot.data!.docs.length;

              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Resumen de Actividad',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),
                    DashboardCard(
                      icon: Icons.calendar_today,
                      label: 'Total de Citas Creadas',
                      value: totalAppointments.toString(),
                    ),
                    const SizedBox(height: 16),
                    DashboardCard(
                      icon: Icons.pending_actions,
                      label: 'Citas Pendientes',
                      value: upcomingAppointments.toString(),
                    ),
                    const SizedBox(height: 16),
                    DashboardCard(
                      icon: Icons.people,
                      label: 'Total de Pacientes',
                      value: totalPatients.toString(),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class DashboardCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const DashboardCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(icon, size: 40, color: Theme.of(context).primaryColor),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 16),
                ),
                Text(
                  value,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
