import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';

class PaymentPage extends StatefulWidget {
  final String customerId;
  final Map<String, dynamic> checkoutData;

  const PaymentPage({
    super.key,
    required this.customerId,
    required this.checkoutData,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  File? receiptImage;
  bool isLoading = false;

  Future<void> pickImage() async {
    final picked =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => receiptImage = File(picked.path));
    }
  }

  /// UPLOAD RECEIPT
  Future<String> _uploadReceipt(String orderId) async {
    final ref = FirebaseStorage.instance
        .ref()
        .child('payment_receipts')
        .child('$orderId.jpg');

    await ref.putFile(receiptImage!);
    return await ref.getDownloadURL();
  }

  Future<void> submitOrder() async {
    setState(() => isLoading = true);

    final orderRef =
        FirebaseFirestore.instance.collection('orders').doc();

    String receiptUrl = '';

    if (receiptImage != null) {
      receiptUrl = await _uploadReceipt(orderRef.id);
    }

    /// ================= SAVE ORDER =================
    await orderRef.set({
      'customerId': widget.customerId,
      'status': receiptImage == null ? 'Pending' : 'Paid',
      'paymentStatus': receiptImage == null ? 'pending' : 'completed',
      'paymentProofUrl': receiptUrl,

      'deliveryMethod': widget.checkoutData['deliveryMethod'],
      'deliveryFee': widget.checkoutData['deliveryFee'],
      'deliveryArea': widget.checkoutData['deliveryArea'],
      'receiverName': widget.checkoutData['receiverName'],
      'receiverPhone': widget.checkoutData['receiverPhone'],
      'address': widget.checkoutData['address'],
      'notes': widget.checkoutData['notes'],

      'subtotal': widget.checkoutData['subtotal'],
      'totalAmount': widget.checkoutData['totalAmount'],

      'items': widget.checkoutData['items'],
      'createdAt': Timestamp.now(),
      'cancelledAt': null,
    });

    /// ================= 🆕 REDUCE STOCK =================
    final items = widget.checkoutData['items'] as List;

    for (var item in items) {
      final String productId = item['productId'];
      final int qty = item['quantity'];

      final productRef =
          FirebaseFirestore.instance.collection('products').doc(productId);

      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final snapshot = await transaction.get(productRef);

        if (!snapshot.exists) return;

        final currentStock = snapshot['stock'] ?? 0;
        final newStock = currentStock - qty;

        transaction.update(productRef, {
          'stock': newStock < 0 ? 0 : newStock,
        });
      });
    }

    /// ================= CLEAR CART =================
    final cartItems = await FirebaseFirestore.instance
        .collection('cart')
        .doc(widget.customerId)
        .collection('items')
        .get();

    for (var doc in cartItems.docs) {
      await doc.reference.delete();
    }

    setState(() => isLoading = false);
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Payment")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    "Total: RM ${widget.checkoutData['totalAmount'].toStringAsFixed(2)}",
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 20),

                  /// DUMMY QR
                  const Text(
                    "Scan QR to Make Payment",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 10),

                  Image.asset(
                    'assets/images/dummy_qr.jpg',
                    height: 200,
                  ),

                  const SizedBox(height: 20),

                  receiptImage != null
                      ? Image.file(receiptImage!, height: 160)
                      : const Text("Upload payment receipt after scanning"),

                  const SizedBox(height: 12),

                  ElevatedButton(
                    onPressed: pickImage,
                    child: const Text("Upload Receipt"),
                  ),

                  const SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: submitOrder,
                    child: const Text("Submit Order"),
                  ),
                ],
              ),
            ),
    );
  }
}
