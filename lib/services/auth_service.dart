import 'package:doctor_appointment_app/models/user.dart';

class AuthService {
  // Simulacion de un usuario autenticado
  final AppUser _currentUser = AppUser(
    id: '12345', // ID de usuario de ejemplo
    name: 'Paciente Ejemplo',
    email: 'paciente@ejemplo.com',
    role: UserRole.patient, // O UserRole.doctor para un doctor
  );

  AppUser get currentUser => _currentUser;

  Stream<AppUser?> get authStateChanges {
    return Stream.value(_currentUser);
  }
}
