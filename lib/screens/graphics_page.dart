import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class GraphicsPage extends StatelessWidget {
  const GraphicsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('appointments').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('No hay datos de citas para mostrar.'));
        }

        final appointments = snapshot.data!.docs;

        // Procesar datos para el gráfico de citas por mes
        final monthlyAppointments = <int, int>{};
        for (var doc in appointments) {
          final data = doc.data() as Map<String, dynamic>?;
          if (data != null &&
              data.containsKey('startTime') &&
              data['startTime'] is Timestamp) {
            final date = (data['startTime'] as Timestamp).toDate();
            final month = date.month;
            monthlyAppointments[month] = (monthlyAppointments[month] ?? 0) + 1;
          }
        }

        final barGroups = monthlyAppointments.entries.map((entry) {
          return BarChartGroupData(
            x: entry.key,
            barRods: [
              BarChartRodData(
                toY: entry.value.toDouble(),
                color: Colors.blueAccent,
                width: 22,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          );
        }).toList();

        // Procesar datos para el gráfico de citas completadas vs. canceladas
        int completed = 0;
        int cancelled = 0;
        for (var doc in appointments) {
          final data = doc.data() as Map<String, dynamic>?;
          if (data != null && data.containsKey('status')) {
            if (data['status'] == 'Completada') {
              completed++;
            } else if (data['status'] == 'Cancelada') {
              cancelled++;
            }
          }
        }

        final pieChartSections = [
          PieChartSectionData(
            color: Colors.greenAccent,
            value: completed.toDouble(),
            title: 'Completadas\n$completed',
            radius: 100,
            titleStyle: const TextStyle(
                fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black),
          ),
          PieChartSectionData(
            color: Colors.redAccent,
            value: cancelled.toDouble(),
            title: 'Canceladas\n$cancelled',
            radius: 100,
            titleStyle: const TextStyle(
                fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black),
          ),
        ];

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Citas por Mes',
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 300,
                        child: BarChart(
                          BarChartData(
                            alignment: BarChartAlignment.spaceAround,
                            maxY: (monthlyAppointments.values.isNotEmpty
                                ? monthlyAppointments.values
                                .reduce((a, b) => a > b ? a : b)
                                : 0) +
                                5,
                            barTouchData: BarTouchData(
                              touchTooltipData: BarTouchTooltipData(
                                getTooltipItem:
                                    (group, groupIndex, rod, rodIndex) {
                                  final month = DateFormat.MMMM('es')
                                      .format(DateTime(0, group.x));
                                  return BarTooltipItem(
                                    '$month\n',
                                    const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold),
                                    children: <TextSpan>[
                                      TextSpan(
                                        text: (rod.toY).toInt().toString(),
                                        style: const TextStyle(
                                          color: Colors.yellow,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                            titlesData: FlTitlesData(
                              show: true,
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget:
                                      (double value, TitleMeta meta) {
                                    final month = DateFormat.MMM('es')
                                        .format(DateTime(0, value.toInt()));
                                    return SideTitleWidget(
                                      axisSide: meta.axisSide,
                                      child: Text(month,
                                          style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold)),
                                    );
                                  },
                                  reservedSize: 32,
                                ),
                              ),
                              leftTitles: const AxisTitles(
                                  sideTitles: SideTitles(
                                      showTitles: true, reservedSize: 40)),
                              topTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false)),
                              rightTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false)),
                            ),
                            borderData: FlBorderData(show: false),
                            barGroups: barGroups,
                            gridData: const FlGridData(
                                show: true, drawVerticalLine: false),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Estado de las Citas',
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 300,
                        child: PieChart(
                          PieChartData(
                            sections: pieChartSections,
                            sectionsSpace: 4,
                            centerSpaceRadius: 50,
                            pieTouchData: PieTouchData(
                              touchCallback:
                                  (FlTouchEvent event, pieTouchResponse) {
                                // Interactivity can be handled here
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
