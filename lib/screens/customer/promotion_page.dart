import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'promotion_details_page.dart';

class PromotionPage extends StatelessWidget {
  final String customerId;
  const PromotionPage({super.key, required this.customerId});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(title: const Text("Promotions")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('promotions')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No promotions available"));
          }

          final activePromos = snapshot.data!.docs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final start = (data['startDate'] as Timestamp).toDate();
            final end = (data['endDate'] as Timestamp).toDate();
            return now.isAfter(start) && now.isBefore(end);
          }).toList();

          if (activePromos.isEmpty) {
            return const Center(child: Text("No active promotions"));
          }

          return ListView.builder(
            itemCount: activePromos.length,
            itemBuilder: (context, index) {
              final doc = activePromos[index];
              final data = doc.data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  leading: Image.network(
                    data['imageUrl'] ?? '',
                    width: 60,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.local_offer),
                  ),
                  title: Text(data['title']),
                  subtitle: Text(data['details'] ?? ''),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PromotionDetailsPage(
                          promotionId: doc.id,
                          promotionData: data,
                          customerId: customerId,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
