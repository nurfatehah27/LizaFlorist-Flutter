import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'checkout_page.dart';

class CartPage extends StatelessWidget {
  final String customerId;
  const CartPage({super.key, required this.customerId});

  @override
  Widget build(BuildContext context) {
    final cartRef = FirebaseFirestore.instance
        .collection('cart')
        .doc(customerId)
        .collection('items');

    return Scaffold(
      appBar: AppBar(title: const Text("My Cart")),
      body: StreamBuilder<QuerySnapshot>(
        stream: cartRef.orderBy('createdAt').snapshots(),
        builder: (context, snapshot) {
          // LOADING
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // ERROR
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          // EMPTY CART
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("Your cart is empty"));
          }

          final items = snapshot.data!.docs;

          double subtotal = 0;
          final selectedItems = <QueryDocumentSnapshot>[];

          for (var item in items) {
            final data = item.data() as Map<String, dynamic>;
            if (data['selected'] == true) {
              subtotal += data['price'] * data['quantity'];
              selectedItems.add(item);
            }
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final doc = items[index];
                    final data = doc.data() as Map<String, dynamic>;

                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      child: ListTile(
                        leading: Checkbox(
                          value: data['selected'] ?? true,
                          onChanged: (val) {
                            doc.reference
                                .update({'selected': val});
                          },
                        ),
                        title: Row(
                          children: [
                            // IMAGE
                            data['imageUrl'] != null &&
                                    data['imageUrl']
                                        .toString()
                                        .isNotEmpty
                                ? Image.network(
                                    data['imageUrl'],
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                  )
                                : const Icon(Icons.image, size: 60),
                            const SizedBox(width: 10),

                            // INFO
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    data['name'],
                                    style: const TextStyle(
                                        fontWeight:
                                            FontWeight.bold),
                                  ),
                                  Text("RM ${data['price']}"),
                                ],
                              ),
                            ),
                          ],
                        ),

                        subtitle: Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove),
                              onPressed: data['quantity'] > 1
                                  ? () {
                                      doc.reference.update({
                                        'quantity':
                                            data['quantity'] - 1
                                      });
                                    }
                                  : null,
                            ),
                            Text("${data['quantity']}"),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: () {
                                doc.reference.update({
                                  'quantity':
                                      data['quantity'] + 1
                                });
                              },
                            ),
                          ],
                        ),

                        trailing: IconButton(
                          icon: const Icon(Icons.delete,
                              color: Colors.red),
                          onPressed: () {
                            doc.reference.delete();
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),

              // ================= BOTTOM SUMMARY =================
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                        blurRadius: 4,
                        color: Colors.grey.shade300)
                  ],
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      "Subtotal: RM ${subtotal.toStringAsFixed(2)}",
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),

                    ElevatedButton(
                      onPressed: selectedItems.isEmpty
                          ? null
                          : () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => CheckoutPage(
                                    customerId: customerId,
                                  ),
                                ),
                              );
                            },
                      child: const Text("Proceed to Checkout"),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
