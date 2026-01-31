import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditProductPage extends StatefulWidget {
  final String productId;
  final Map<String, dynamic> data;

  const EditProductPage({
    super.key,
    required this.productId,
    required this.data,
  });

  @override
  State<EditProductPage> createState() => _EditProductPageState();
}

class _EditProductPageState extends State<EditProductPage> {
  late TextEditingController name;
  late TextEditingController price;
  late TextEditingController imageUrl;
  late TextEditingController stock;

  @override
  void initState() {
    super.initState();
    name = TextEditingController(text: widget.data['name'] ?? '');
    price = TextEditingController(text: widget.data['price'].toString());
    imageUrl = TextEditingController(text: widget.data['imageUrl'] ?? '');
    stock = TextEditingController(text: (widget.data['stock'] ?? 0).toString());
  }

Future<void> save() async {
  final int newStock = int.parse(stock.text);

  await FirebaseFirestore.instance
      .collection('products')
      .doc(widget.productId)
      .update({
    'name': name.text,
    'price': double.parse(price.text),
    'imageUrl': imageUrl.text,
    'stock': newStock,
    'lowStockAlerted': newStock > 5 ? false : widget.data['lowStockAlerted'] ?? false,
  });

  Navigator.pop(context);
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Product")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: name, decoration: const InputDecoration(labelText: "Name")),
            TextField(controller: price, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Price")),
            TextField(controller: stock, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Stock")),
            TextField(controller: imageUrl, decoration: const InputDecoration(labelText: "Image URL")),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: save, child: const Text("Update")),
          ],
        ),
      ),
    );
  }
}
