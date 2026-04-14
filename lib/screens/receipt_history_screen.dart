import 'package:flutter/material.dart';
import '../models/receipt_model.dart';
import '../services/firestore_service.dart';

class ReceiptHistoryScreen extends StatelessWidget {
  const ReceiptHistoryScreen({super.key});

  void _showAddReceiptDialog(BuildContext context) {
    final merchantController = TextEditingController();
    final subtotalController = TextEditingController();
    final taxController = TextEditingController();
    final tipController = TextEditingController();
    final totalController = TextEditingController();

    const double californiaTaxRate = 0.0725; // 7.25%

    void calculateTaxAndTotal() {
      final subtotal = double.tryParse(subtotalController.text) ?? 0.0;
      
      // Auto-calculate tax based on California rate
      final calculatedTax = subtotal * californiaTaxRate;
      taxController.text = calculatedTax > 0 ? calculatedTax.toStringAsFixed(2) : "";

      final tip = double.tryParse(tipController.text) ?? 0.0;
      final total = subtotal + calculatedTax + tip;
      
      // Update the total field
      totalController.text = total > 0 ? total.toStringAsFixed(2) : "";
    }

    void calculateTotalOnly() {
      final subtotal = double.tryParse(subtotalController.text) ?? 0.0;
      final tax = double.tryParse(taxController.text) ?? 0.0;
      final tip = double.tryParse(tipController.text) ?? 0.0;
      final total = subtotal + tax + tip;
      
      totalController.text = total > 0 ? total.toStringAsFixed(2) : "";
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Receipt'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: merchantController,
                decoration: const InputDecoration(labelText: 'Merchant Name'),
              ),
              TextField(
                controller: subtotalController,
                decoration: const InputDecoration(labelText: 'Subtotal'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => calculateTaxAndTotal(),
              ),
              TextField(
                controller: taxController,
                decoration: const InputDecoration(labelText: 'Tax'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => calculateTotalOnly(),
              ),
              TextField(
                controller: tipController,
                decoration: const InputDecoration(labelText: 'Tip'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => calculateTotalOnly(),
              ),
              TextField(
                controller: totalController,
                decoration: const InputDecoration(labelText: 'Total Amount'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final merchant = merchantController.text;
              final subtotal = double.tryParse(subtotalController.text) ?? 0.0;
              final tax = double.tryParse(taxController.text) ?? 0.0;
              final tip = double.tryParse(tipController.text) ?? 0.0;
              final total = double.tryParse(totalController.text) ?? 0.0;

              if (merchant.isNotEmpty && total > 0) {
                final newReceipt = ReceiptModel(
                  id: '',
                  merchant: merchant,
                  subtotal: subtotal,
                  tax: tax,
                  tip: tip,
                  total: total,
                  imageUrl: '',
                );
                await FirestoreService.addReceipt(newReceipt);
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Receipt History'),
      ),
      body: StreamBuilder<List<ReceiptModel>>(
        stream: FirestoreService.getReceipts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final receipts = snapshot.data ?? [];

          if (receipts.isEmpty) {
            return const Center(child: Text('No receipts found.'));
          }

          return ListView.builder(
            itemCount: receipts.length,
            itemBuilder: (context, index) {
              final receipt = receipts[index];
              return ListTile(
                leading: receipt.imageUrl.isNotEmpty
                    ? Image.network(receipt.imageUrl,
                        width: 50, height: 50, fit: BoxFit.cover)
                    : const Icon(Icons.receipt),
                title: Text(receipt.merchant),
                subtitle: Text('Total: \$${receipt.total.toStringAsFixed(2)} (Tip: \$${receipt.tip.toStringAsFixed(2)})'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => FirestoreService.deleteReceipt(receipt.id),
                ),
                onTap: () {
                  // TODO: Navigate to receipt details
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddReceiptDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
