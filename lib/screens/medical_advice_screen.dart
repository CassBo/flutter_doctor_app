import 'package:flutter/material.dart';

class MedicalAdviceScreen extends StatelessWidget {
  const MedicalAdviceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Consejos Médicos'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: const [
          _AdviceCard(
            title: 'Dolor de Cabeza Leve',
            advice: 'Descansa en una habitación oscura y silenciosa. Aplica una compresa fría en la frente. Bebe agua.',
          ),
          _AdviceCard(
            title: 'Congestión Nasal',
            advice: 'Usa un humidificador o toma una ducha caliente para inhalar vapor. Bebe líquidos calientes como té o sopa.',
          ),
          _AdviceCard(
            title: 'Dolor de Garganta',
            advice: 'Haz gárgaras con agua salada tibia. Bebe líquidos calientes y evita irritantes como el humo.',
          ),
          // Agrega más consejos aquí
        ],
      ),
    );
  }
}

class _AdviceCard extends StatelessWidget {
  final String title;
  final String advice;

  const _AdviceCard({required this.title, required this.advice});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(advice),
          ],
        ),
      ),
    );
  }
}