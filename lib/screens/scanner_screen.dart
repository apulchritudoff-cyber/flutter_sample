import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../models/receipt_model.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

class ScannerScreen extends StatelessWidget {
  const ScannerScreen({super.key});

  Future<void> scanReceipt(BuildContext context) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.camera);

    if (image != null) {
      try {
        // Show loading indicator
        if (context.mounted) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => const Center(child: CircularProgressIndicator()),
          );
        }

        final imageUrl = await StorageService.uploadReceipt(image.path);
        
        // OCR Processing
        final inputImage = InputImage.fromFilePath(image.path);
        final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
        final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);
        
        final extractedData = _parseReceiptText(recognizedText.text);
        textRecognizer.close();

        final newReceipt = ReceiptModel(
          id: '', // Firestore will generate this
          merchant: extractedData['merchant'] ?? "Unknown Store",
          subtotal: extractedData['subtotal'] ?? 0.0,
          tax: extractedData['tax'] ?? 0.0,
          tip: extractedData['tip'] ?? 0.0,
          total: extractedData['total'] ?? 0.0,
          imageUrl: imageUrl,
        );

        await FirestoreService.addReceipt(newReceipt);

        if (context.mounted) {
          Navigator.pop(context); // Remove loading indicator
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Receipt saved: ${newReceipt.merchant} - Total: \$${newReceipt.total}')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          Navigator.pop(context); // Remove loading indicator
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error saving receipt: $e')),
          );
        }
      }
    }
  }

  Map<String, dynamic> _parseReceiptText(String text) {
    final lines = text.split('\n');
    String merchant = "Unknown Store";
    double subtotal = 0.0;
    double tax = 0.0;
    double tip = 0.0;
    double total = 0.0;

    if (lines.isNotEmpty) {
      merchant = lines[0].trim();
    }

    final totalRegex = RegExp(r'(total|amount|due)[:\s]*\$?\s*(\d+\.\d{2})', caseSensitive: false);
    final subtotalRegex = RegExp(r'(subtotal|sub total|net|amount)[:\s]*\$?\s*(\d+\.\d{2})', caseSensitive: false);
    final taxRegex = RegExp(r'(tax|vat|gst)[:\s]*\$?\s*(\d+\.\d{2})', caseSensitive: false);
    final tipRegex = RegExp(r'(tip|gratuity)[:\s]*\$?\s*(\d+\.\d{2})', caseSensitive: false);

    for (var line in lines) {
      final totalMatch = totalRegex.firstMatch(line);
      if (totalMatch != null && total == 0.0) {
        total = double.tryParse(totalMatch.group(2) ?? '0') ?? 0.0;
      }

      final subtotalMatch = subtotalRegex.firstMatch(line);
      if (subtotalMatch != null && subtotal == 0.0) {
        subtotal = double.tryParse(subtotalMatch.group(2) ?? '0') ?? 0.0;
      }

      final taxMatch = taxRegex.firstMatch(line);
      if (taxMatch != null && tax == 0.0) {
        tax = double.tryParse(taxMatch.group(2) ?? '0') ?? 0.0;
      }

      final tipMatch = tipRegex.firstMatch(line);
      if (tipMatch != null && tip == 0.0) {
        tip = double.tryParse(tipMatch.group(2) ?? '0') ?? 0.0;
      }
    }

    // Fallback logic if subtotal/total not found clearly
    if (total == 0.0 && subtotal != 0.0) {
      total = subtotal + tax + tip;
    }

    return {
      'merchant': merchant,
      'subtotal': subtotal,
      'tax': tax,
      'tip': tip,
      'total': total,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Receipt Scanner")),
      body: Center(
        child: ElevatedButton(
          onPressed: () => scanReceipt(context),
          child: const Text("Scan Receipt"),
        ),
      ),
    );
  }
}
