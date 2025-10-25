import 'package:flutter/material.dart';
import 'package:doctor_appointment_app/models/appointment.dart';
import 'package:doctor_appointment_app/services/firestore_service.dart';
import 'package:intl/intl.dart';

class AppointmentsScreen extends StatefulWidget {
  @override
  _AppointmentsScreenState createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Appointments'),
      ),
      body: StreamBuilder<List<Appointment>>(
        stream: _firestoreService.getAppointments(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Text('Error: ${snapshot.error}');
          }
          if (!snapshot.hasData) {
            return CircularProgressIndicator();
          }
          List<Appointment> appointments = snapshot.data!;
          return ListView.builder(
            itemCount: appointments.length,
            itemBuilder: (context, index) {
              Appointment appointment = appointments[index];
              return ListTile(
                title: Text(appointment.reason),
                subtitle: Text('${DateFormat.yMd().format(appointment.date)} at ${DateFormat.jm().format(appointment.startTime)}'),
                trailing: IconButton(
                  icon: Icon(Icons.delete),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text('Confirm Delete'),
                        content: Text('Are you sure you want to delete this appointment?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () {
                              _firestoreService.deleteAppointment(appointment.id!);
                              Navigator.pop(context);
                            },
                            child: Text('Delete'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                onTap: () => _showAppointmentDialog(appointment: appointment),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAppointmentDialog(),
        child: Icon(Icons.add),
      ),
    );
  }

  void _showAppointmentDialog({Appointment? appointment}) {
    final _formKey = GlobalKey<FormState>();
    String patientId = appointment?.patientId ?? '';
    String doctorId = appointment?.doctorId ?? '';
    DateTime date = appointment?.date ?? DateTime.now();
    DateTime startTime = appointment?.startTime ?? DateTime.now();
    DateTime endTime = appointment?.endTime ?? DateTime.now().add(Duration(hours: 1));
    String reason = appointment?.reason ?? '';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (context, setState) {
          return AlertDialog(
            title: Text(appointment == null ? 'New Appointment' : 'Edit Appointment'),
            content: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      initialValue: patientId,
                      decoration: InputDecoration(labelText: 'Patient ID'),
                      onSaved: (value) => patientId = value!,
                    ),
                    TextFormField(
                      initialValue: doctorId,
                      decoration: InputDecoration(labelText: 'Doctor ID'),
                      onSaved: (value) => doctorId = value!,
                    ),
                    TextFormField(
                      initialValue: reason,
                      decoration: InputDecoration(labelText: 'Reason'),
                      onSaved: (value) => reason = value!,
                    ),
                    ListTile(
                      title: Text("Date: ${DateFormat.yMd().format(date)}"),
                      trailing: Icon(Icons.calendar_today),
                      onTap: () async {
                        final pickedDate = await showDatePicker(
                          context: context,
                          initialDate: date,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2101),
                        );
                        if (pickedDate != null && pickedDate != date) {
                          setState(() {
                            date = pickedDate;
                          });
                        }
                      },
                    ),
                    ListTile(
                      title: Text("Start Time: ${DateFormat.jm().format(startTime)}"),
                      trailing: Icon(Icons.access_time),
                      onTap: () async {
                        final pickedTime = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.fromDateTime(startTime),
                        );
                        if (pickedTime != null) {
                          setState(() {
                            startTime = DateTime(date.year, date.month, date.day, pickedTime.hour, pickedTime.minute);
                          });
                        }
                      },
                    ),
                    ListTile(
                      title: Text("End Time: ${DateFormat.jm().format(endTime)}"),
                      trailing: Icon(Icons.access_time),
                      onTap: () async {
                        final pickedTime = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.fromDateTime(endTime),
                        );
                        if (pickedTime != null) {
                          setState(() {
                            endTime = DateTime(date.year, date.month, date.day, pickedTime.hour, pickedTime.minute);
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    _formKey.currentState!.save();
                    if (appointment == null) {
                      _firestoreService.addAppointment(Appointment(
                        patientId: patientId,
                        doctorId: doctorId,
                        date: date,
                        startTime: startTime,
                        endTime: endTime,
                        reason: reason,
                      ));
                    } else {
                      _firestoreService.updateAppointment(
                          appointment.id!,
                          Appointment(
                            id: appointment.id,
                            patientId: patientId,
                            doctorId: doctorId,
                            date: date,
                            startTime: startTime,
                            endTime: endTime,
                            reason: reason,
                          ));
                    }
                    Navigator.pop(context);
                  }
                },
                child: Text('Save'),
              ),
            ],
          );
        });
      },
    );
  }
}
