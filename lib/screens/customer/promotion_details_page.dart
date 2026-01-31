import 'package:flutter/material.dart';
import 'product_details_page.dart';

class PromotionDetailsPage extends StatelessWidget {
  final String promotionId;
  final Map<String, dynamic> promotionData;
  final String customerId;

  const PromotionDetailsPage({
    super.key,
    required this.promotionId,
    required this.promotionData,
    required this.customerId,
  });

  @override
  Widget build(BuildContext context) {
    final List products = promotionData['productIds'] ?? [];

    return Scaffold(
      appBar: AppBar(title: Text(promotionData['title'])),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Image.network(
            promotionData['imageUrl'] ?? '',
            height: 200,
            errorBuilder: (_, __, ___) =>
                const Icon(Icons.image_not_supported, size: 100),
          ),
          const SizedBox(height: 16),
          Text(
            promotionData['details'] ?? '',
            style: const TextStyle(fontSize: 16),
          ),
          const Divider(height: 30),
          const Text("Products in Promotion",
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),

          ...products.map((productId) => Card(
                child: ListTile(
                  title: Text("View Product"),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProductDetailsPage(
                          productId: productId,
                          customerId: customerId,
                        ),
                      ),
                    );
                  },
                ),
              )),
        ],
      ),
    );
  }
}
