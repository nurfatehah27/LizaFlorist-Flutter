import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/notification_service.dart';

class CustomerOrderDetailPage extends StatelessWidget {
  final String orderId;

  const CustomerOrderDetailPage({
    super.key,
    required this.orderId,
  });

  // ================= TAMBAHAN =================
  Future<void> _markAsReceived(BuildContext context) async {
    await FirebaseFirestore.instance
        .collection('orders')
        .doc(orderId)
        .update({'status': 'Received'});

    await NotificationService.adminCustomerReceived(orderId);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Order marked as received")),
    );
  }
  // ============================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Order Details")),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .doc(orderId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("Order not found"));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;

          final items = data['items'] ?? [];
          final totalAmount = (data['totalAmount'] ?? 0).toDouble();
          final deliveryMethod = data['deliveryMethod'] ?? 'Pickup';
          final deliveryFee = (data['deliveryFee'] ?? 0).toDouble();
          final status = data['status'] ?? 'Pending';

          final receiver = data['receiverName'] ?? '-';
          final phone = data['receiverPhone'] ?? '-';
          final address = data['address'] ?? '-';
          final notes = data['notes'] ?? '-';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text("Order ID: $orderId",
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),

                Chip(
                  label: Text(status),
                  backgroundColor: status == 'Received'
                      ? Colors.green[300]
                      : status == 'Completed'
                          ? Colors.green[100]
                          : status == 'Ready'
                              ? Colors.orange[100]
                              : Colors.blue[100],
                ),

                const SizedBox(height: 10),
                Text("Delivery: $deliveryMethod"),

                if (deliveryMethod == 'delivery') ...[
                  const SizedBox(height: 6),
                  Text("Receiver: $receiver"),
                  Text("Phone: $phone"),
                  Text("Address: $address"),
                ],

                const SizedBox(height: 10),
                Text("Notes: $notes"),

                const Divider(height: 30),

                const Text(
                  "Items",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),

                ...items.map((item) {
                  final price = (item['price'] ?? 0).toDouble();
                  final qty = item['quantity'] ?? 1;

                  return Card(
                    child: ListTile(
                      leading: item['imageUrl'] != null
                          ? Image.network(
                              item['imageUrl'],
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                            )
                          : const Icon(Icons.local_florist),
                      title: Text(item['name']),
                      subtitle:
                          Text("RM ${price.toStringAsFixed(2)} x $qty"),
                      trailing: Text(
                        "RM ${(price * qty).toStringAsFixed(2)}",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  );
                }).toList(),

                const Divider(height: 20),

                Text("Delivery Fee: RM ${deliveryFee.toStringAsFixed(2)}"),
                Text(
                  "Total: RM ${(totalAmount + deliveryFee).toStringAsFixed(2)}",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 18),
                ),

                // ================= BUTTON RECEIVED =================
                if (status == 'Completed') ...[
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.check_circle),
                      label: const Text("Mark as Received"),
                      onPressed: () => _markAsReceived(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
                // ===================================================
              ],
            ),
          );
        },
      ),
    );
  }
}
