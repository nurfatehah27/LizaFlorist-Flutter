import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/notification_service.dart';

class OrderDetailPage extends StatelessWidget {
  final String orderId;

  const OrderDetailPage({
    super.key,
    required this.orderId,
  });

  Future<void> _updateStatus(
    BuildContext context,
    String customerId,
    String newStatus,
  ) async {
    await FirebaseFirestore.instance
        .collection('orders')
        .doc(orderId)
        .update({'status': newStatus});

    await NotificationService.customerOrderUpdate(
      customerId,
      newStatus,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Order updated to $newStatus")),
    );
  }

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
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;

          final String customerId = data['customerId'] ?? '';
          final String status = data['status'] ?? 'Pending';

          final String deliveryMethod =
              data['deliveryMethod'] ?? 'Pickup';

          final num deliveryFee = data['deliveryFee'] ?? 0;

          /// ✅ AMOUNT CUSTOMER PAY
          final num totalAmount = data['totalAmount'] ?? 0;

          final List items = data['items'] ?? [];

          /// ✅ RECEIPT URL
          final String receiptUrl = data['paymentProofUrl'] ?? '';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Card(
                  child: ListTile(
                    title: const Text("Order ID"),
                    subtitle: Text(orderId),
                  ),
                ),

                Card(
                  child: ListTile(
                    title: const Text("Status"),
                    subtitle: Text(status),
                  ),
                ),

                Card(
                  child: ListTile(
                    title: const Text("Delivery"),
                    subtitle: Text(
                      "$deliveryMethod (RM ${deliveryFee.toStringAsFixed(2)})",
                    ),
                  ),
                ),

                /// ✅ BETUL TOTAL
                Card(
                  child: ListTile(
                    title: const Text("Total Amount Paid"),
                    subtitle: Text(
                      "RM ${totalAmount.toStringAsFixed(2)}",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  "Items",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),

                ...items.map((item) {
                  final price = item['price'] ?? 0;
                  final qty = item['quantity'] ?? 0;

                  return Card(
                    child: ListTile(
                      leading: item['imageUrl'] != null
                          ? Image.network(
                              item['imageUrl'],
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                            )
                          : const Icon(Icons.image),
                      title: Text(item['name'] ?? ''),
                      subtitle:
                          Text("RM ${price.toStringAsFixed(2)} x $qty"),
                      trailing: Text(
                        "RM ${(price * qty).toStringAsFixed(2)}",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  );
                }).toList(),

                const SizedBox(height: 20),

                /// ✅ PAYMENT PROOF DISPLAY
                if (receiptUrl.isNotEmpty) ...[
                  const Text(
                    "Payment Proof",
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Image.network(
                    receiptUrl,
                    height: 220,
                    fit: BoxFit.contain,
                  ),
                ],

                const SizedBox(height: 30),

                const Text(
                  "Update Order Status",
                  style:
                      TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                Wrap(
                  spacing: 10,
                  children: [
                    ElevatedButton(
                      onPressed: status == 'Processing'
                          ? null
                          : () => _updateStatus(
                                context,
                                customerId,
                                'Processing',
                              ),
                      child: const Text("Processing"),
                    ),
                    ElevatedButton(
                      onPressed: status == 'Ready'
                          ? null
                          : () => _updateStatus(
                                context,
                                customerId,
                                'Ready',
                              ),
                      child: const Text("Ready"),
                    ),
                    ElevatedButton(
                      onPressed: status == 'Completed'
                          ? null
                          : () => _updateStatus(
                                context,
                                customerId,
                                'Completed',
                              ),
                      child: const Text("Completed"),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
