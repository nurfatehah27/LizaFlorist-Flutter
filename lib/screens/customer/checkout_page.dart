import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'payment_page.dart';

class CheckoutPage extends StatefulWidget {
  final String customerId;

  const CheckoutPage({super.key, required this.customerId});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  String deliveryMethod = 'pickup';

  /// 🆕 DELIVERY AREA
  String deliveryArea = 'Jasin';

  final receiverController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final notesController = TextEditingController();

  double deliveryFee = 0.0;

  /// 🆕 SET DELIVERY FEE BASED ON AREA
  void _updateDeliveryFee(String area) {
    if (area == 'Jasin') {
      deliveryFee = 0.0;
    } else if (area == 'Melaka Tengah') {
      deliveryFee = 10.0;
    } else if (area == 'Alor Gajah') {
      deliveryFee = 20.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Checkout")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('cart')
            .doc(widget.customerId)
            .collection('items')
            .where('selected', isEqualTo: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No items selected"));
          }

          final items = snapshot.data!.docs;

          double subtotal = 0;
          for (var doc in items) {
            final data = doc.data() as Map<String, dynamic>;
            subtotal += (data['price'] * data['quantity']).toDouble();
          }

          final total =
              deliveryMethod == 'delivery' ? subtotal + deliveryFee : subtotal;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Selected Items",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                ...items.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;

                  return Card(
                    child: ListTile(
                      leading: data['imageUrl'] != null &&
                              data['imageUrl'].toString().isNotEmpty
                          ? Image.network(
                              data['imageUrl'],
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                            )
                          : const Icon(Icons.image),
                      title: Text(data['name']),
                      subtitle:
                          Text("RM ${data['price']} x ${data['quantity']}"),
                    ),
                  );
                }).toList(),

                const Divider(height: 30),

                const Text(
                  "Delivery Method",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),

                RadioListTile(
                  title: const Text("Pickup (Free)"),
                  value: 'pickup',
                  groupValue: deliveryMethod,
                  onChanged: (value) {
                    setState(() {
                      deliveryMethod = value!;
                      deliveryFee = 0;
                    });
                  },
                ),
                RadioListTile(
                  title: const Text("Delivery"),
                  value: 'delivery',
                  groupValue: deliveryMethod,
                  onChanged: (value) {
                    setState(() {
                      deliveryMethod = value!;
                      _updateDeliveryFee(deliveryArea);
                    });
                  },
                ),

                /// 🆕 DELIVERY DETAILS
                if (deliveryMethod == 'delivery') ...[
                  const SizedBox(height: 10),

                  const Text(
                    "Delivery Area",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),

                  DropdownButtonFormField<String>(
                    value: deliveryArea,
                    items: const [
                      DropdownMenuItem(
                        value: 'Jasin',
                        child: Text("Jasin (Free)"),
                      ),
                      DropdownMenuItem(
                        value: 'Melaka Tengah',
                        child: Text("Melaka Tengah (RM10)"),
                      ),
                      DropdownMenuItem(
                        value: 'Alor Gajah',
                        child: Text("Alor Gajah (RM20)"),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        deliveryArea = value!;
                        _updateDeliveryFee(deliveryArea);
                      });
                    },
                  ),

                  const SizedBox(height: 10),

                  TextField(
                    controller: receiverController,
                    decoration:
                        const InputDecoration(labelText: "Receiver Name"),
                  ),
                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration:
                        const InputDecoration(labelText: "Phone Number"),
                  ),
                  TextField(
                    controller: addressController,
                    decoration:
                        const InputDecoration(labelText: "Delivery Address"),
                    maxLines: 2,
                  ),
                ],

                const SizedBox(height: 10),

                TextField(
                  controller: notesController,
                  decoration: const InputDecoration(
                    labelText: "Notes for Seller (optional)",
                  ),
                  maxLines: 2,
                ),

                const Divider(height: 30),

                Text("Subtotal: RM ${subtotal.toStringAsFixed(2)}"),
                if (deliveryMethod == 'delivery')
                  Text(
                      "Delivery Fee ($deliveryArea): RM ${deliveryFee.toStringAsFixed(2)}"),

                const SizedBox(height: 6),

                Text(
                  "Total: RM ${total.toStringAsFixed(2)}",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    child: const Text("Proceed to Payment"),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PaymentPage(
                            customerId: widget.customerId,
                            checkoutData: {
                              'items': items.map((doc) {
                                final d =
                                    doc.data() as Map<String, dynamic>;
                                return {
                                  'productId': d['productId'],
                                  'name': d['name'],
                                  'price': d['price'],
                                  'quantity': d['quantity'],
                                  'imageUrl': d['imageUrl'],
                                };
                              }).toList(),
                              'deliveryMethod': deliveryMethod,
                              'deliveryArea':
                                  deliveryMethod == 'delivery'
                                      ? deliveryArea
                                      : '',
                              'deliveryFee':
                                  deliveryMethod == 'delivery'
                                      ? deliveryFee
                                      : 0,
                              'receiverName': receiverController.text,
                              'receiverPhone': phoneController.text,
                              'address': addressController.text,
                              'notes': notesController.text,
                              'subtotal': subtotal,
                              'totalAmount': total,
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
