import 'package:cloud_firestore/cloud_firestore.dart';

class CartService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference cartRef(String customerId) =>
      _db.collection('cart').doc(customerId).collection('items');

  /// ➕ ADD TO CART
  Future<void> addToCart({
    required String customerId,
    required String productId,
    required String name,
    required double price,
    required String imageUrl,
  }) async {
    final query = await cartRef(customerId)
        .where('productId', isEqualTo: productId)
        .limit(1)
        .get();

    if (query.docs.isNotEmpty) {
      await cartRef(customerId)
          .doc(query.docs.first.id)
          .update({'quantity': FieldValue.increment(1)});
    } else {
      await cartRef(customerId).add({
        'productId': productId,
        'name': name,
        'price': price,
        'imageUrl': imageUrl,
        'quantity': 1,
        'selected': true,
        'createdAt': Timestamp.now(),
      });
    }
  }

  /// ➖ UPDATE QUANTITY
  Future<void> updateQuantity(
      String customerId, String cartItemId, int quantity) async {
    if (quantity <= 0) {
      await deleteItem(customerId, cartItemId);
    } else {
      await cartRef(customerId)
          .doc(cartItemId)
          .update({'quantity': quantity});
    }
  }

  /// 🗑 DELETE ITEM
  Future<void> deleteItem(String customerId, String cartItemId) async {
    await cartRef(customerId).doc(cartItemId).delete();
  }

  /// ☑ SELECT / UNSELECT ITEM
  Future<void> toggleSelect(
      String customerId, String cartItemId, bool selected) async {
    await cartRef(customerId)
        .doc(cartItemId)
        .update({'selected': selected});
  }
}
