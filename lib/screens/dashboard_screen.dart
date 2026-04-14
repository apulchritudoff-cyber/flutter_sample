import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/receipt_model.dart';
import '../services/firestore_service.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  void _showEditBudgetDialog(BuildContext context, String userId, double currentBudget) {
    final budgetController = TextEditingController(text: currentBudget.toStringAsFixed(2));

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Monthly Budget'),
        content: TextField(
          controller: budgetController,
          decoration: const InputDecoration(labelText: 'Budget Amount'),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newBudget = double.tryParse(budgetController.text);
              if (newBudget != null && newBudget >= 0) {
                await FirestoreService.updateBudget(userId, newBudget);
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid ?? 'default_user';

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
      body: StreamBuilder<double>(
        stream: FirestoreService.getBudget(userId),
        builder: (context, budgetSnapshot) {
          final monthlyBudget = budgetSnapshot.data ?? 500.0;

          return StreamBuilder<List<ReceiptModel>>(
            stream: FirestoreService.getReceipts(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting && !budgetSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final receipts = snapshot.data ?? [];
              final totalSpending = receipts.fold<double>(0, (sum, item) => sum + item.total);
              final remainingBudget = monthlyBudget - totalSpending;
              final spendingPercentage = monthlyBudget > 0 
                  ? (totalSpending / monthlyBudget * 100).clamp(0.0, 100.0)
                  : 100.0;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 200,
                      child: PieChart(
                        PieChartData(
                          sections: [
                            PieChartSectionData(
                              value: spendingPercentage,
                              color: totalSpending > monthlyBudget ? Colors.red : Colors.deepPurple,
                              title: "${spendingPercentage.toStringAsFixed(1)}%",
                              radius: 70,
                              titleStyle: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            PieChartSectionData(
                              value: (100 - spendingPercentage).clamp(0.0, 100.0),
                              color: Colors.grey[300],
                              title: "",
                              radius: 60,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    Card(
                      elevation: 4,
                      child: ListTile(
                        leading: const Icon(Icons.account_balance_wallet, color: Colors.deepPurple),
                        title: const Text("Monthly Budget"),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text("\$${monthlyBudget.toStringAsFixed(2)}", 
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.edit, size: 20),
                              onPressed: () => _showEditBudgetDialog(context, userId, monthlyBudget),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Card(
                      elevation: 4,
                      child: ListTile(
                        leading: const Icon(Icons.shopping_cart, color: Colors.orange),
                        title: const Text("Total Spending"),
                        trailing: Text("\$${totalSpending.toStringAsFixed(2)}",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: totalSpending > monthlyBudget ? Colors.red : Colors.black,
                          )),
                      ),
                    ),
                    Card(
                      elevation: 4,
                      child: ListTile(
                        leading: Icon(
                          remainingBudget >= 0 ? Icons.check_circle : Icons.warning,
                          color: remainingBudget >= 0 ? Colors.green : Colors.red,
                        ),
                        title: Text(remainingBudget >= 0 ? "Remaining Budget" : "Over Budget By"),
                        trailing: Text("\$${remainingBudget.abs().toStringAsFixed(2)}",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: remainingBudget >= 0 ? Colors.green : Colors.red,
                          )),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
