import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:doctor_appointment_app/routes/app_router.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _userRole;

  @override
  void initState() {
    super.initState();
    _fetchUserRole();
  }

  Future<void> _fetchUserRole() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      if (userDoc.exists) {
        setState(() {
          _userRole = userDoc.data()?['role'];
        });
      }
    }
  }

  final List<Map<String, dynamic>> specialists = const [
    {'name': 'Cardiología', 'icon': FontAwesomeIcons.heartPulse},
    {'name': 'Dermatología', 'icon': FontAwesomeIcons.userDoctor},
    {'name': 'Pediatría', 'icon': FontAwesomeIcons.baby},
    {'name': 'Neurología', 'icon': FontAwesomeIcons.brain},
    {'name': 'Ortopedia', 'icon': FontAwesomeIcons.bone},
  ];

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDoctor = _userRole == 'Médico';

    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '¡Hola, ${user?.displayName ?? user?.email?.split('@')[0] ?? 'Invitado'}!',
                        style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '¿En qué podemos ayudarte?',
                        style: textTheme.titleLarge?.copyWith(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, AppRoutes.profile),
                    child: CircleAvatar(
                      radius: 30,
                      backgroundImage: user?.photoURL != null ? NetworkImage(user!.photoURL!) : null,
                      child: user?.photoURL == null
                          ? const Icon(Icons.person, size: 30)
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  _buildActionCard(
                    context,
                    icon: isDoctor ? Icons.dashboard : Icons.calendar_month,
                    title: isDoctor ? 'Ver Citas' : 'Agendar una Cita',
                    onTap: () {
                      if (isDoctor) {
                        Navigator.pushNamed(context, '/dashboard');
                      } else {
                        Navigator.pushNamed(context, AppRoutes.appointments);
                      }
                    },
                  ),
                  const SizedBox(width: 16),
                  _buildActionCard(
                    context,
                    icon: Icons.medical_services_outlined,
                    title: 'Consejos Médicos',
                    onTap: () {
                      Navigator.pushNamed(context, AppRoutes.medicalAdvice);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Text(
                'Especialistas',
                style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 100,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: specialists.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 16),
                  itemBuilder: (context, index) {
                    final specialist = specialists[index];
                    return _buildSpecialistChip(
                      context,
                      icon: specialist['icon'],
                      name: specialist['name'],
                    );
                  },
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Nuestros Doctores',
                style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Text('Próximamente: Lista de doctores destacados.'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionCard(BuildContext context, {required IconData icon, required String title, required VoidCallback onTap}) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.5),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Icon(icon, size: 40, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 12),
              Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpecialistChip(BuildContext context, {required IconData icon, required String name}) {
    return Column(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
          child: FaIcon(icon, color: Theme.of(context).colorScheme.primary),
        ),
        const SizedBox(height: 8),
        Text(name, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
