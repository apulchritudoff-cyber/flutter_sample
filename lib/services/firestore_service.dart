import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/receipt_model.dart';
import '../models/restaurant_model.dart';

class FirestoreService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const String _collection = "receipts";
  static const String _restaurantsCollection = "restaurants";
  static const String _reviewsCollection = "reviews";
  static const String _userDataCollection = "user_data";

  static String get _currentUserId => FirebaseAuth.instance.currentUser?.uid ?? 'unknown_user';

  static Future<void> addReceipt(ReceiptModel receipt) async {
    await _db.collection(_collection).add(receipt.toMap());
  }

  static Stream<List<ReceiptModel>> getReceipts() {
    return _db.collection(_collection).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return ReceiptModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  static Future<void> deleteReceipt(String id) async {
    await _db.collection(_collection).doc(id).delete();
  }

  static Stream<double> getBudget(String userId) {
    return _db.collection(_userDataCollection).doc(userId).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return (doc.data()!['budget'] as num).toDouble();
      }
      return 500.0; // Default budget
    });
  }

  static Future<void> updateBudget(String userId, double newBudget) async {
    await _db.collection(_userDataCollection).doc(userId).set({
      'budget': newBudget,
    }, SetOptions(merge: true));
  }

  // Restaurant methods
  static Future<void> addRestaurant(RestaurantModel restaurant) async {
    await _db.collection(_restaurantsCollection).add(restaurant.toMap());
  }

  static Stream<List<RestaurantModel>> getRestaurants() {
    return _db.collection(_restaurantsCollection).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return RestaurantModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  static Future<void> updateRestaurantRating(String id, double newRating, int newReviewCount) async {
    await _db.collection(_restaurantsCollection).doc(id).update({
      'rating': newRating,
      'reviewCount': newReviewCount,
    });
  }

  // Reviews
  static Future<bool> hasUserReviewed(String restaurantId) async {
    final doc = await _db
        .collection(_reviewsCollection)
        .doc("${_currentUserId}_$restaurantId")
        .get();
    return doc.exists;
  }

  static Future<void> addReview(String restaurantId, double rating) async {
    final restaurantRef = _db.collection(_restaurantsCollection).doc(restaurantId);
    final reviewRef = _db.collection(_reviewsCollection).doc("${_currentUserId}_$restaurantId");

    await _db.runTransaction((transaction) async {
      final reviewDoc = await transaction.get(reviewRef);
      if (reviewDoc.exists) {
        throw Exception("ALREADY_REVIEWED");
      }

      final restaurantDoc = await transaction.get(restaurantRef);
      if (!restaurantDoc.exists) return;

      final data = restaurantDoc.data() as Map<String, dynamic>;
      final double oldRating = (data['rating'] as num?)?.toDouble() ?? 0.0;
      final int oldCount = data['reviewCount'] as int? ?? 0;

      final double newTotalRating = (oldRating * oldCount) + rating;
      final int newCount = oldCount + 1;
      final double newAverage = newTotalRating / newCount;

      transaction.set(reviewRef, {
        'userId': _currentUserId,
        'restaurantId': restaurantId,
        'rating': rating,
        'timestamp': FieldValue.serverTimestamp(),
      });

      transaction.update(restaurantRef, {
        'rating': newAverage,
        'reviewCount': newCount,
      });
    });
  }
}
