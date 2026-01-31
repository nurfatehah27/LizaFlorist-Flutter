import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ================= ADMIN =================

  /// 🔔 NOTIFY ADMIN – NEW ORDER
  static Future<void> adminOrderIn() async {
    await _db.collection('notifications').add({
      'target': 'admin',
      'type': 'order',
      'title': 'New Order',
      'message': 'A new customer order has been placed.',
      'createdAt': Timestamp.now(),
      'read': false,
    });
  }

  /// ⚠ LOW STOCK ALERT
  static Future<void> adminLowStock(String productName) async {
    await _db.collection('notifications').add({
      'target': 'admin',
      'type': 'stock',
      'title': 'Low Stock Alert',
      'message': '$productName stock is running low.',
      'createdAt': Timestamp.now(),
      'read': false,
    });
  }

  /// 🎉 PROMOTION ADDED
  static Future<void> adminPromotionAdded() async {
    await _db.collection('notifications').add({
      'target': 'admin',
      'type': 'promotion',
      'title': 'New Promotion',
      'message': 'A new promotion has been added.',
      'createdAt': Timestamp.now(),
      'read': false,
    });
  }

  /// ⏰ PROMOTION ENDING SOON (ADMIN)
  static Future<void> adminPromotionEndingSoon(String title) async {
    await _db.collection('notifications').add({
      'target': 'admin',
      'type': 'promotion_ending',
      'title': 'Promotion Ending Soon',
      'message': 'Promotion "$title" will end soon.',
      'createdAt': Timestamp.now(),
      'read': false,
    });
  }

  // ================= CUSTOMER =================

  /// 🔔 GLOBAL PROMOTION (UNTUK SEMUA CUSTOMER)
  static Future<void> customerPromotion() async {
    await _db.collection('notifications').add({
      'target': 'customer',
      'type': 'promotion',
      'title': 'New Promotion',
      'message': 'Check out our latest promotion!',
      'createdAt': Timestamp.now(),
      'read': false,
    });
  }

  /// 📦 CUSTOMER ORDER STATUS UPDATE
  static Future<void> customerOrderUpdate(
    String customerId,
    String status,
  ) async {
    await _db.collection('notifications').add({
      'target': 'customer',
      'userId': customerId,
      'type': 'order',
      'title': 'Order Update',
      'message': 'Your order is now $status.',
      'createdAt': Timestamp.now(),
      'read': false,
    });
  }

  // ================= TAMBAHAN =================

  /// 📦 CUSTOMER RECEIVED ORDER (ADMIN)
  static Future<void> adminCustomerReceived(String orderId) async {
    await _db.collection('notifications').add({
      'target': 'admin',
      'type': 'order',
      'title': 'Order Received',
      'message': 'Customer has received order $orderId.',
      'createdAt': Timestamp.now(),
      'read': false,
    });
  }
}
