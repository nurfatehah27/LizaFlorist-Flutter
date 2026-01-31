import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddProductPage extends StatefulWidget {
  const AddProductPage({super.key});

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final name = TextEditingController();
  final price = TextEditingController();
  final imageUrl = TextEditingController();
  final stock = TextEditingController(text: "0");

  Future<void> save() async {
    await FirebaseFirestore.instance.collection('products').add({
      'name': name.text.trim(),
      'price': double.parse(price.text),
      'imageUrl': imageUrl.text.trim(),
      'stock': int.parse(stock.text),
      'lowStockAlerted': false,
      'createdAt': Timestamp.now(),
    });

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Product")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: name, decoration: const InputDecoration(labelText: "Name")),
            TextField(controller: price, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Price")),
            TextField(controller: stock, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Stock")),
            TextField(controller: imageUrl, decoration: const InputDecoration(labelText: "Image URL")),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: save, child: const Text("Save")),
          ],
        ),
      ),
    );
  }
}
