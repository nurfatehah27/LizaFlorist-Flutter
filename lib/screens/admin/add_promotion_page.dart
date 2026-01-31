import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/notification_service.dart';
import 'select_product_page.dart';

class AddPromotionPage extends StatefulWidget {
  const AddPromotionPage({super.key});

  @override
  State<AddPromotionPage> createState() => _AddPromotionPageState();
}

class _AddPromotionPageState extends State<AddPromotionPage> {
  final titleController = TextEditingController();
  final detailsController = TextEditingController();
  final imageUrlController = TextEditingController();

  DateTime? startDate;
  DateTime? endDate;

  List<String> selectedProductIds = [];

  Future<void> pickDate(bool isStart) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );

    if (date != null) {
      setState(() {
        isStart ? startDate = date : endDate = date;
      });
    }
  }

  Future<void> savePromotion() async {
    if (titleController.text.isEmpty ||
        startDate == null ||
        endDate == null ||
        selectedProductIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please complete all fields")),
      );
      return;
    }

    await FirebaseFirestore.instance
        .collection('promotions')
        .add({
      'title': titleController.text,
      'details': detailsController.text,
      'imageUrl': imageUrlController.text,
      'startDate': Timestamp.fromDate(startDate!),
      'endDate': Timestamp.fromDate(endDate!),
      'productIds': selectedProductIds,
      'createdAt': Timestamp.now(),
    });

    // 🔔 ADMIN NOTIFICATION
    await NotificationService.adminPromotionAdded();

    // 🔔 CUSTOMER GLOBAL PROMOTION
    await NotificationService.customerPromotion();

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Promotion")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: "Title"),
            ),
            TextField(
              controller: detailsController,
              decoration: const InputDecoration(labelText: "Details"),
            ),
            TextField(
              controller: imageUrlController,
              decoration: const InputDecoration(labelText: "Image URL"),
            ),

            const SizedBox(height: 10),

            if (imageUrlController.text.isNotEmpty)
              Image.network(
                imageUrlController.text,
                height: 150,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.image_not_supported),
              ),

            const SizedBox(height: 10),

            ListTile(
              title: Text(startDate == null
                  ? "Select Start Date"
                  : "Start: ${startDate!.day}/${startDate!.month}/${startDate!.year}"),
              trailing: const Icon(Icons.date_range),
              onTap: () => pickDate(true),
            ),
            ListTile(
              title: Text(endDate == null
                  ? "Select End Date"
                  : "End: ${endDate!.day}/${endDate!.month}/${endDate!.year}"),
              trailing: const Icon(Icons.date_range),
              onTap: () => pickDate(false),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              child: Text(selectedProductIds.isEmpty
                  ? "Select Products"
                  : "${selectedProductIds.length} Products Selected"),
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SelectProductPage(
                      selectedIds: selectedProductIds,
                    ),
                  ),
                );

                if (result != null) {
                  setState(() {
                    selectedProductIds = result;
                  });
                }
              },
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: savePromotion,
              child: const Text("Save Promotion"),
            ),
          ],
        ),
      ),
    );
  }
}
