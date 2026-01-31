import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'select_product_page.dart';

class EditPromotionPage extends StatefulWidget {
  final String promoId;
  final Map<String, dynamic> data;

  const EditPromotionPage({
    super.key,
    required this.promoId,
    required this.data,
  });

  @override
  State<EditPromotionPage> createState() => _EditPromotionPageState();
}

class _EditPromotionPageState extends State<EditPromotionPage> {
  late TextEditingController title;
  late TextEditingController details;
  late TextEditingController imageUrl;

  late DateTime startDate;
  late DateTime endDate;
  late List<String> productIds;

  @override
  void initState() {
    super.initState();

    title = TextEditingController(text: widget.data['title'] ?? '');
    details = TextEditingController(text: widget.data['details'] ?? '');
    imageUrl = TextEditingController(text: widget.data['imageUrl'] ?? '');

    /// ✅ SAFE DATE HANDLING
    startDate = widget.data['startDate'] != null
        ? (widget.data['startDate'] as Timestamp).toDate()
        : DateTime.now();

    endDate = widget.data['endDate'] != null
        ? (widget.data['endDate'] as Timestamp).toDate()
        : DateTime.now().add(const Duration(days: 7));

    /// ✅ SAFE PRODUCT IDS
    productIds = widget.data['productIds'] != null
        ? List<String>.from(widget.data['productIds'])
        : [];
  }

  Future<void> save() async {
    await FirebaseFirestore.instance
        .collection('promotions')
        .doc(widget.promoId)
        .update({
      'title': title.text,
      'details': details.text,
      'imageUrl': imageUrl.text,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'productIds': productIds,
    });

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Promotion")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: title,
              decoration: const InputDecoration(labelText: "Title"),
            ),
            TextField(
              controller: details,
              decoration: const InputDecoration(labelText: "Details"),
            ),
            TextField(
              controller: imageUrl,
              decoration: const InputDecoration(labelText: "Image URL"),
            ),

            const SizedBox(height: 10),
            imageUrl.text.isNotEmpty
                ? Image.network(imageUrl.text, height: 150)
                : const SizedBox(),

            ListTile(
              title: Text(
                "Start: ${startDate.day}/${startDate.month}/${startDate.year}",
              ),
              trailing: const Icon(Icons.date_range),
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: startDate,
                  firstDate: DateTime(2024),
                  lastDate: DateTime(2030),
                );
                if (d != null) setState(() => startDate = d);
              },
            ),

            ListTile(
              title: Text(
                "End: ${endDate.day}/${endDate.month}/${endDate.year}",
              ),
              trailing: const Icon(Icons.date_range),
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: endDate,
                  firstDate: DateTime(2024),
                  lastDate: DateTime(2030),
                );
                if (d != null) setState(() => endDate = d);
              },
            ),

            ElevatedButton(
              child: Text("${productIds.length} Products Selected"),
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SelectProductPage(
                      selectedIds: productIds,
                    ),
                  ),
                );
                if (result != null) {
                  setState(() => productIds = result);
                }
              },
            ),

            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: save,
              child: const Text("Update Promotion"),
            ),
          ],
        ),
      ),
    );
  }
}
