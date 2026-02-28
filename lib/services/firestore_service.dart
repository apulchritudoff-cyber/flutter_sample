import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/receipt_model.dart';

class FirestoreService {

  static final _db = FirebaseFirestore.instance;

  static Future<void> addReceipt(ReceiptModel receipt) async {
    await _db.collection("receipts").add(receipt.toMap());
  }

  static Stream<QuerySnapshot> getReceipts() {
    return _db.collection("receipts").snapshots();
  }
}