import 'package:flutter/material.dart';
import '../models/receipt_model.dart';
import '../services/firestore_service.dart';
import '../services/ai_service.dart';

class AIChatScreen extends StatefulWidget {
  const AIChatScreen({super.key});

  @override
  State<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends State<AIChatScreen> {
  String _aiResponse = "Select a receipt from history to analyze the tip.";
  bool _isLoading = false;

  void _analyzeReceipt(ReceiptModel receipt) async {
    setState(() {
      _isLoading = true;
      _aiResponse = "Analyzing tip for ${receipt.merchant}...";
    });

    final response = await AIService.checkTip(receipt.subtotal, receipt.tip);

    setState(() {
      _aiResponse = response;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("AI Tip Assistant")),
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Colors.grey[100],
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "AI Analysis:",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    const SizedBox(height: 10),
                    if (_isLoading)
                      const Center(child: CircularProgressIndicator())
                    else
                      Text(
                        _aiResponse,
                        style: const TextStyle(fontSize: 16),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const Divider(height: 1),
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text(
              "Select a receipt to check tip:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            flex: 3,
            child: StreamBuilder<List<ReceiptModel>>(
              stream: FirestoreService.getReceipts(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final receipts = snapshot.data ?? [];
                if (receipts.isEmpty) {
                  return const Center(child: Text("No receipts found."));
                }

                return ListView.builder(
                  itemCount: receipts.length,
                  itemBuilder: (context, index) {
                    final receipt = receipts[index];
                    return ListTile(
                      title: Text(receipt.merchant),
                      subtitle: Text("Subtotal: \$${receipt.subtotal.toStringAsFixed(2)} | Tip: \$${receipt.tip.toStringAsFixed(2)}"),
                      trailing: const Icon(Icons.analytics_outlined),
                      onTap: () => _analyzeReceipt(receipt),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
