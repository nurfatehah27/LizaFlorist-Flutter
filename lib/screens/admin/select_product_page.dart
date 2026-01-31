import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SelectProductPage extends StatefulWidget {
  final List<String> selectedIds;

  const SelectProductPage({super.key, required this.selectedIds});

  @override
  State<SelectProductPage> createState() => _SelectProductPageState();
}

class _SelectProductPageState extends State<SelectProductPage> {
  late List<String> selected;

  @override
  void initState() {
    super.initState();
    selected = List.from(widget.selectedIds);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Products"),
        actions: [
  IconButton(
    icon: const Icon(Icons.check),
    onPressed: () => Navigator.pop(context, selected),
  ),
],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('products').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView(
            children: snapshot.data!.docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              final isSelected = selected.contains(doc.id);

              return CheckboxListTile(
                title: Text(data['name']),
                subtitle: Text("RM ${data['price']}"),
                value: isSelected,
                onChanged: (val) {
                  setState(() {
                    val!
                        ? selected.add(doc.id)
                        : selected.remove(doc.id);
                  });
                },
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
