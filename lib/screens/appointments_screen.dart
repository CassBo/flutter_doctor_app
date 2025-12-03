import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:doctor_appointment_app/auth/login_or_register.dart';
import 'package:firebase_auth/firebase_auth.dart';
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
  final String _userId = FirebaseAuth.instance.currentUser!.uid;

  void _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginOrRegister()),
          (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Citas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: StreamBuilder<List<Appointment>>(
        stream: _firestoreService.getAppointments(userId: _userId),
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
                subtitle: Text('${appointment.reason}\n${DateFormat.yMd('es_ES').add_jm().format(appointment.startTime)}'),
                trailing: IconButton(
                  icon: Icon(Icons.delete),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text('Borrar Cita'),
                        content: Text('¿Está seguro que quiere borrar su cita?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text('Cancelar'),
                          ),
                          TextButton(
                            onPressed: () {
                              _firestoreService.deleteAppointment(appointment.id!);
                              Navigator.pop(context);
                            },
                            child: Text('Borrar'),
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
    showDialog(
      context: context,
      builder: (context) {
        return _AppointmentDialog(
          appointment: appointment,
          firestoreService: _firestoreService,
          userId: _userId,
        );
      },
    );
  }
}

class _AppointmentDialog extends StatefulWidget {
  final Appointment? appointment;
  final FirestoreService firestoreService;
  final String userId;

  const _AppointmentDialog({Key? key, this.appointment, required this.firestoreService, required this.userId}) : super(key: key);

  @override
  _AppointmentDialogState createState() => _AppointmentDialogState();
}

class _AppointmentDialogState extends State<_AppointmentDialog> {
  final _formKey = GlobalKey<FormState>();
  String? _doctorId;
  late DateTime _startTime;
  late String _reason;
  bool _isForSomeoneElse = false;
  final _patientNameController = TextEditingController();
  String _userName = '';
  int _userAge = 0;

  final List<String> _specialties = [
    'Cardiologia',
    'Dermatologia',
    'Pediatria',
    'Neurología',
    'Ortopedia',
  ];

  @override
  void initState() {
    super.initState();
    _doctorId = widget.appointment?.doctorId;
    _startTime = widget.appointment?.startTime ?? DateTime.now();
    _reason = widget.appointment?.reason ?? '';
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final userDoc = await FirebaseFirestore.instance.collection('users').doc(widget.userId).get();
    if (userDoc.exists) {
      final userData = userDoc.data();
      setState(() {
        _userName = '${userData?['firstName']} ${userData?['lastName']}';
        _userAge = userData?['age'] ?? 0;
        _patientNameController.text = _userName;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.appointment == null ? 'Nueva Cita' : 'Editar Cita'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Paciente: $_userName, Edad: $_userAge'),
              CheckboxListTile(
                title: Text('¿No es para ti la cita?'),
                value: _isForSomeoneElse,
                onChanged: (value) {
                  setState(() {
                    _isForSomeoneElse = value!;
                    if (!value) {
                      _patientNameController.text = _userName;
                    }
                  });
                },
              ),
              if (_isForSomeoneElse)
                TextFormField(
                  controller: _patientNameController,
                  decoration: InputDecoration(labelText: 'Nombre del Paciente'),
                  validator: (value) => value == null || value.isEmpty ? 'Campo requerido' : null,
                ),
              DropdownButtonFormField<String>(
                value: _doctorId,
                decoration: InputDecoration(labelText: 'Especialidad'),
                items: _specialties.map((String specialty) {
                  return DropdownMenuItem<String>(
                    value: specialty,
                    child: Text(specialty),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _doctorId = value;
                  });
                },
                validator: (value) => value == null ? 'Seleccione una especialidad' : null,
                onSaved: (value) => _doctorId = value,
              ),
              TextFormField(
                initialValue: _reason,
                decoration: InputDecoration(labelText: 'Razón de la Cita'),
                validator: (value) => value == null || value.isEmpty ? 'Campo requerido' : null,
                onSaved: (value) => _reason = value!,
              ),
              ListTile(
                title: Text("Fecha y Hora: ${DateFormat.yMd('es_ES').add_jm().format(_startTime)}"),
                trailing: Icon(Icons.calendar_today),
                onTap: () async {
                  DateTime initialPickerDate = _startTime;
                  if (initialPickerDate.isBefore(DateTime.now())) {
                    initialPickerDate = DateTime.now();
                  }
                  while (initialPickerDate.weekday == DateTime.saturday || initialPickerDate.weekday == DateTime.sunday) {
                    initialPickerDate = initialPickerDate.add(const Duration(days: 1));
                  }

                  final pickedDate = await showDatePicker(
                    context: context,
                    initialDate: initialPickerDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2101),
                    locale: const Locale('es', 'ES'),
                    selectableDayPredicate: (DateTime val) =>
                        val.weekday != 6 && val.weekday != 7,
                    builder: (context, child) {
                      return Theme(
                        data: ThemeData.dark().copyWith(
                          colorScheme: ColorScheme.dark(
                            primary: Colors.cyan,
                            onPrimary: Colors.black,
                            surface: Colors.grey[800]!,
                            onSurface: Colors.white,
                          ),
                          dialogBackgroundColor: Colors.grey[850],
                        ),
                        child: child!,
                      );
                    },
                  );
                  if (pickedDate != null) {
                    final pickedTime = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay(hour: 10, minute: 0),
                      builder: (context, child) {
                        return MediaQuery(
                          data: MediaQuery.of(context).copyWith(
                              alwaysUse24HourFormat: true),
                          child: child!,
                        );
                      },
                    );
                    if (pickedTime != null) {
                      final sanitizedTime = TimeOfDay(hour: pickedTime.hour, minute: 0);
                      if (sanitizedTime.hour >= 10 && pickedTime.hour <= 17) {
                        setState(() {
                          _startTime = DateTime(
                            pickedDate.year,
                            pickedDate.month,
                            pickedDate.day,
                            pickedTime.hour,
                            0,
                          );
                        });
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Por favor, seleccione una hora entre las 10 a.m. y las 5 p.m.'),
                          ),
                        );
                      }
                    }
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
          child: Text('Cancelar'),
        ),
        TextButton(
          onPressed: () async {
            if (_formKey.currentState!.validate()) {
              _formKey.currentState!.save();

              final appointments = await widget.firestoreService.getAppointments().first;
              final isDoubleBooked = appointments.any((appointment) =>
                  appointment.doctorId == _doctorId &&
                  appointment.startTime.year == _startTime.year &&
                  appointment.startTime.month == _startTime.month &&
                  appointment.startTime.day == _startTime.day &&
                  appointment.startTime.hour == _startTime.hour);

              if (isDoubleBooked) {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text('Horario no disponible'),
                    content: Text('Ya existe una cita para esta especialidad en la hora seleccionada. Por favor, elija otra hora.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text('OK'),
                      ),
                    ],
                  ),
                );
              } else {
                final patientName = _isForSomeoneElse ? _patientNameController.text : _userName;
                if (widget.appointment == null) {
                  widget.firestoreService.addAppointment(Appointment(
                    patientId: widget.userId,
                    patientName: patientName,
                    doctorId: _doctorId!,
                    startTime: _startTime,
                    reason: _reason,
                  ));
                } else {
                  widget.firestoreService.updateAppointment(
                    widget.appointment!.id!,
                    Appointment(
                      id: widget.appointment!.id,
                      patientId: widget.userId,
                      patientName: patientName,
                      doctorId: _doctorId!,
                      startTime: _startTime,
                      reason: _reason,
                    ),
                  );
                }
                Navigator.pop(context);
              }
            }
          },
          child: Text('Guardar'),
        ),
      ],
    );
  }
}
