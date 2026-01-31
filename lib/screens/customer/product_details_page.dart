import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/cart_service.dart';

class ProductDetailsPage extends StatelessWidget {
  final String productId;
  final String customerId;

  const ProductDetailsPage({
    super.key,
    required this.productId,
    required this.customerId,
  });

  @override
  Widget build(BuildContext context) {
    final cartService = CartService();

    return Scaffold(
      appBar: AppBar(title: const Text("Product Details")),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('products')
            .doc(productId)
            .get(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.network(
                  data['imageUrl'] ?? '',
                  height: 200,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.image_not_supported),
                ),
                const SizedBox(height: 16),
                Text(data['name'],
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text("RM ${data['price']}"),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () async {
                    await cartService.addToCart(
                      customerId: customerId,
                      productId: productId,
                      name: data['name'],
                      price: data['price'].toDouble(),
                      imageUrl: data['imageUrl'],
                    );

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Added to cart")),
                    );
                  },
                  child: const Text("Add to Cart"),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
