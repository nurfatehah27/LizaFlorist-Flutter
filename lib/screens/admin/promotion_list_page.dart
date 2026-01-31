import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'add_promotion_page.dart';
import 'edit_promotion_page.dart';
import '../../services/notification_service.dart';

class PromotionListPage extends StatelessWidget {
  const PromotionListPage({super.key});

  bool isActive(DateTime now, DateTime start, DateTime end) {
    return now.isAfter(start) && now.isBefore(end);
  }

  // 🔽 TAMBAH FUNCTION BARU
  bool isEndingSoon(DateTime now, DateTime end) {
    final daysLeft = end.difference(now).inDays;
    return daysLeft >= 0 && daysLeft <= 3;
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(title: const Text("Promotions")),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddPromotionPage()),
          );
        },
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('promotions').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No promotions"));
          }

          final active = snapshot.data!.docs.where((doc) {
            final d = doc.data() as Map<String, dynamic>;
            return d['startDate'] != null &&
                d['endDate'] != null &&
                isActive(
                  now,
                  (d['startDate'] as Timestamp).toDate(),
                  (d['endDate'] as Timestamp).toDate(),
                );
          }).toList();

          if (active.isEmpty) {
            return const Center(child: Text("No active promotions"));
          }

          return ListView(
            children: active.map((doc) {
              final data = doc.data() as Map<String, dynamic>;

              // 🔽 TAMBAH LOGIC ENDING SOON ALERT
              final endDate = (data['endDate'] as Timestamp).toDate();
              final alerted = data['endingSoonAlerted'] ?? false;

              if (isEndingSoon(now, endDate) && !alerted) {
                NotificationService.adminPromotionEndingSoon(data['title']);

                FirebaseFirestore.instance
                    .collection('promotions')
                    .doc(doc.id)
                    .update({'endingSoonAlerted': true});
              }

              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  leading: data['imageUrl'] != null
                      ? Image.network(
                          data['imageUrl'],
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                        )
                      : const Icon(Icons.local_offer),
                  title: Text(data['title']),
                  subtitle: Text(data['details']),
                  trailing: IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EditPromotionPage(
                            promoId: doc.id,
                            data: data,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
