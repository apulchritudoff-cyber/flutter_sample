class ReceiptModel {
  final String id;
  final String merchant;
  final double subtotal;
  final double tax;
  final double tip;
  final double total;
  final String imageUrl;

  ReceiptModel({
    required this.id,
    required this.merchant,
    required this.subtotal,
    required this.tax,
    required this.tip,
    required this.total,
    required this.imageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      "merchant": merchant,
      "subtotal": subtotal,
      "tax": tax,
      "tip": tip,
      "total": total,
      "imageUrl": imageUrl,
    };
  }

  factory ReceiptModel.fromMap(String id, Map<String, dynamic> data) {
    return ReceiptModel(
      id: id,
      merchant: data["merchant"],
      subtotal: data["subtotal"],
      tax: data["tax"],
      tip: data["tip"],
      total: data["total"],
      imageUrl: data["imageUrl"],
    );
  }
}