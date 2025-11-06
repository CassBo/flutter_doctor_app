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
        title: Text('Citas'),
      ),
      body: StreamBuilder<List<Appointment>>(
        stream: _firestoreService.getAppointments(),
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
                title: Text(appointment.reason),
                subtitle: Text(DateFormat.yMd().add_jm().format(appointment.startTime)),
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
        );
      },
    );
  }
}

class _AppointmentDialog extends StatefulWidget {
  final Appointment? appointment;
  final FirestoreService firestoreService;

  const _AppointmentDialog({Key? key, this.appointment, required this.firestoreService}) : super(key: key);

  @override
  _AppointmentDialogState createState() => _AppointmentDialogState();
}

class _AppointmentDialogState extends State<_AppointmentDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _patientId;
  String? _doctorId;
  late DateTime _startTime;
  late String _reason;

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
    _patientId = widget.appointment?.patientId ?? '';
    _doctorId = widget.appointment?.doctorId;
    _startTime = widget.appointment?.startTime ?? DateTime.now();
    _reason = widget.appointment?.reason ?? '';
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
              TextFormField(
                initialValue: _patientId,
                decoration: InputDecoration(labelText: 'Nombre del Paciente'),
                validator: (value) => value == null || value.isEmpty ? 'Campo requerido' : null,
                onSaved: (value) => _patientId = value!,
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
                title: Text("Fecha y Hora: ${DateFormat.yMd().add_jm().format(_startTime)}"),
                trailing: Icon(Icons.calendar_today),
                onTap: () async {
                  final pickedDate = await showDatePicker(
                    context: context,
                    initialDate: _startTime,
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2101),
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
                      initialTime: TimeOfDay.fromDateTime(_startTime),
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
                    if (pickedTime != null) {
                      setState(() {
                        _startTime = DateTime(
                          pickedDate.year,
                          pickedDate.month,
                          pickedDate.day,
                          pickedTime.hour,
                          pickedTime.minute,
                        );
                      });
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
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              _formKey.currentState!.save();
              if (widget.appointment == null) {
                widget.firestoreService.addAppointment(Appointment(
                  patientId: _patientId,
                  doctorId: _doctorId!,
                  startTime: _startTime,
                  reason: _reason,
                ));
              } else {
                widget.firestoreService.updateAppointment(
                  widget.appointment!.id!,
                  Appointment(
                    id: widget.appointment!.id,
                    patientId: _patientId,
                    doctorId: _doctorId!,
                    startTime: _startTime,
                    reason: _reason,
                  ),
                );
              }
              Navigator.pop(context);
            }
          },
          child: Text('Guardar'),
        ),
      ],
    );
  }
}
