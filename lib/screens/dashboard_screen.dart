import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Import Firebase Auth

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Spending Dashboard"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
            tooltip: 'Sign Out',
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),

          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sections: [
                  PieChartSectionData(
                    value: 68,
                    color: Colors.deepPurple,
                    title: "68%",
                    radius: 70,
                  ),
                  PieChartSectionData(
                    value: 32,
                    color: Colors.grey[300],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          Card(
            child: ListTile(
              title: const Text("Total Saved"),
              subtitle: const Text("\$34.20"),
            ),
          ),

          Card(
            child: ListTile(
              title: const Text("Monthly Spending"),
              subtitle: const Text("\$185.76"),
            ),
          ),
        ],
      ),
    );
  }
}
