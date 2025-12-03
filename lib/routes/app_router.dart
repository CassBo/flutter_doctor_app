import 'package:doctor_appointment_app/auth/auth_gate.dart';
import 'package:doctor_appointment_app/main_layout.dart';
import 'package:doctor_appointment_app/screens/appointments_screen.dart';
import 'package:doctor_appointment_app/screens/dashboard_page.dart';
import 'package:doctor_appointment_app/screens/doctor_appointments_screen.dart';
import 'package:doctor_appointment_app/screens/doctor_dashboard_screen.dart';
import 'package:doctor_appointment_app/screens/info_screen.dart';
import 'package:doctor_appointment_app/screens/medical_advice_screen.dart';
import 'package:doctor_appointment_app/screens/profile_screen.dart';
import 'package:flutter/material.dart';

class AppRoutes {
  static const String authGate = '/';
  static const String mainLayout = '/main';
  static const String profile = '/profile';
  static const String privacy = '/privacy';
  static const String aboutUs = '/about-us';
  static const String medicalAdvice = '/medical-advice';
  static const String appointments = '/appointments';
  static const String dashboard = '/dashboard';
  static const String doctorDashboard = '/doctor-dashboard';
  static const String doctorAppointments = '/doctor-appointments';
}

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.authGate:
        return MaterialPageRoute(builder: (_) => const AuthGate());
      case AppRoutes.profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      case AppRoutes.mainLayout:
        return MaterialPageRoute(builder: (_) => const MainLayout());
      case AppRoutes.privacy:
        return MaterialPageRoute(builder: (_) => const InfoScreen(title: 'Privacidad', content: 'Aquí va el texto sobre las políticas de privacidad...'));
      case AppRoutes.aboutUs:
        return MaterialPageRoute(builder: (_) => const InfoScreen(title: 'Sobre Nosotros', content: 'Aquí va la información sobre la aplicación o la empresa...'));
      case AppRoutes.medicalAdvice:
        return MaterialPageRoute(builder: (_) => const MedicalAdviceScreen());
      case AppRoutes.appointments:
        return MaterialPageRoute(builder: (_) => AppointmentsScreen());
      case AppRoutes.dashboard:
        return MaterialPageRoute(builder: (_) => const DashboardPage());
      case AppRoutes.doctorDashboard:
        return MaterialPageRoute(builder: (_) => DoctorDashboardScreen());
      case AppRoutes.doctorAppointments:
        return MaterialPageRoute(builder: (_) => DoctorAppointmentsScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No se encontró la ruta: ${settings.name}'),
            ),
          ),
        );
    }
  }
}
