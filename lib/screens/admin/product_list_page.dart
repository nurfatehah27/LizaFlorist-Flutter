import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'add_product_page.dart';
import 'edit_product_page.dart';
import '../../services/notification_service.dart';

class ProductListPage extends StatelessWidget {
  const ProductListPage({super.key});

  static const int lowStockLimit = 5;

  Future<void> _checkLowStock(
    String productId,
    String name,
    int stock,
    bool alerted,
  ) async {
    if (stock <= lowStockLimit && !alerted) {
      await NotificationService.adminLowStock(name);
      await FirebaseFirestore.instance
          .collection('products')
          .doc(productId)
          .update({'lowStockAlerted': true});
    }
  }

  /// 🔴 DELETE PRODUCT FUNCTION
  Future<void> _deleteProduct(
    BuildContext context,
    String productId,
    String productName,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Product"),
        content: Text("Are you sure want to delete \"$productName\"?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await FirebaseFirestore.instance
          .collection('products')
          .doc(productId)
          .delete();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Product deleted")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Products")),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddProductPage()),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('products').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No products"));
          }

          return ListView(
            children: snapshot.data!.docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              final stock = data['stock'] ?? 0;
              final alerted = data['lowStockAlerted'] ?? false;

              _checkLowStock(doc.id, data['name'], stock, alerted);

              return Card(
                margin: const EdgeInsets.all(8),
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
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("RM ${data['price']}"),
                      Text(
                        "Stock: $stock",
                        style: TextStyle(
                          color: stock <= 5 ? Colors.red : Colors.black,
                          fontWeight: stock <= 5 ? FontWeight.bold : null,
                        ),
                      ),
                    ],
                  ),

                  /// ✏️ EDIT + 🗑 DELETE
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EditProductPage(
                                productId: doc.id,
                                data: data,
                              ),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteProduct(
                          context,
                          doc.id,
                          data['name'],
                        ),
                      ),
                    ],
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
