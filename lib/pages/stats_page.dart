import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("📊 Statistiques"),
        backgroundColor: Colors.purple,
      ),
      body: FutureBuilder<QuerySnapshot>(
        future: FirebaseFirestore.instance.collection("users").get(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          /// Extract data
          final pointsList = docs.map((d) => d['totalPoints'] ?? 0).toList();
          final usernames = docs.map((d) => d['username'] ?? "???").toList();

          /// Extract creation dates
          final dates = docs
              .map((d) => (d['createdAt'] as Timestamp).toDate())
              .toList();

          /// Group by day
          final Map<String, int> usersPerDay = {};
          for (var date in dates) {
            final day = "${date.year}-${date.month}-${date.day}";
            usersPerDay[day] = (usersPerDay[day] ?? 0) + 1;
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text("🏅 Total Points (Bar Chart)",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),

              /// ---------------------------------------
              /// BAR CHART (Total Points)
              /// ---------------------------------------
              SizedBox(
                height: 300,
                child: BarChart(
                  BarChartData(
                    barGroups: [
                      for (int i = 0; i < pointsList.length; i++)
                        BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: pointsList[i].toDouble(),
                              color: Colors.purpleAccent,
                              width: 20,
                            )
                          ],
                        ),
                    ],
                    titlesData: FlTitlesData(
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, _) {
                            final index = value.toInt();
                            if (index >= usernames.length) return const Text("");
                            return Text(
                              usernames[index],
                              style: const TextStyle(fontSize: 10),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),
              const Text("📈 New Users Per Day (Line Chart)",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),

              /// ---------------------------------------
              /// LINE CHART (Users Created Per Day)
              /// ---------------------------------------
              SizedBox(
                height: 250,
                child: LineChart(
                  LineChartData(
                    lineBarsData: [
                      LineChartBarData(
                        spots: [
                          for (int i = 0; i < usersPerDay.values.length; i++)
                            FlSpot(i.toDouble(),
                                usersPerDay.values.elementAt(i).toDouble())
                        ],
                        isCurved: true,
                        color: Colors.deepPurple,
                        barWidth: 3,
                        dotData: const FlDotData(show: false),
                      ),
                    ],
                  ),
                ),
              ),


            ],
          );
        },
      ),
    );
  }
}
