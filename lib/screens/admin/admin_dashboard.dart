import 'package:flutter/material.dart';
import 'product_list_page.dart';
import 'promotion_list_page.dart';
import 'order_list_page.dart';
import 'admin_notification_page.dart';
import 'admin_profile_page.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ================= PRODUCTS =================
          Card(
            child: ListTile(
              leading: const Icon(Icons.local_florist, color: Colors.pink),
              title: const Text("Manage Products"),
              subtitle: const Text("Add, edit & delete products"),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ProductListPage(),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 12),

          // ================= PROMOTIONS =================
          Card(
            child: ListTile(
              leading: const Icon(Icons.local_offer, color: Colors.green),
              title: const Text("Manage Promotions"),
              subtitle: const Text("Create & manage discounts"),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PromotionListPage(),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 12),

          // ================= ORDERS =================
          Card(
            child: ListTile(
              leading: const Icon(Icons.receipt_long, color: Colors.blue),
              title: const Text("Orders"),
              subtitle: const Text("View customer orders"),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const OrderListPage(),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 12),

          // ================= NOTIFICATIONS =================
          Card(
            child: ListTile(
              leading: const Icon(Icons.notifications, color: Colors.orange),
              title: const Text("Notifications"),
              subtitle: const Text("View system alerts"),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AdminNotificationPage(),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 12),

          // ================= PROFILE =================
          Card(
            child: ListTile(
              leading: const Icon(Icons.person, color: Colors.purple),
              title: const Text("My Profile"),
              subtitle: const Text("Admin account information"),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AdminProfilePage(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
