import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'product_page.dart';
import 'promotion_page.dart';
import 'cart_page.dart';
import 'customer_order_list_page.dart';
import 'customer_notification_page.dart';
import 'customer_profile_page.dart';

class CustomerMainMenu extends StatelessWidget {
  const CustomerMainMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("User not logged in")),
      );
    }

    final String customerId = user.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Florist Shop"),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // PRODUCTS
          Card(
            child: ListTile(
              leading: const Icon(Icons.local_florist),
              title: const Text("Products"),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductPage(customerId: customerId),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 12),

          // PROMOTIONS
          Card(
            child: ListTile(
              leading: const Icon(Icons.local_offer),
              title: const Text("Promotions"),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PromotionPage(customerId: customerId),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 12),

          // CART
          Card(
            child: ListTile(
              leading: const Icon(Icons.shopping_cart),
              title: const Text("Cart"),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CartPage(customerId: customerId),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 12),

          // MY ORDERS
          Card(
            child: ListTile(
              leading: const Icon(Icons.receipt_long),
              title: const Text("My Orders"),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        CustomerOrderListPage(customerId: customerId),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 12),

          // NOTIFICATIONS
          Card(
            child: ListTile(
              leading: const Icon(Icons.notifications),
              title: const Text("Notifications"),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        CustomerNotificationPage(customerId: customerId),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 12),

          // PROFILE
          Card(
            child: ListTile(
              leading: const Icon(Icons.person),
              title: const Text("My Profile"),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CustomerProfilePage(),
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
