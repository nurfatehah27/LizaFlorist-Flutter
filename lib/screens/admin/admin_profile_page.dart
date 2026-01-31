import 'package:flutter/material.dart';
import '../login_page.dart'; // ikut path sebenar project kau

class AdminProfilePage extends StatefulWidget {
  const AdminProfilePage({super.key});

  @override
  State<AdminProfilePage> createState() => _AdminProfilePageState();
}

class _AdminProfilePageState extends State<AdminProfilePage> {
  // ================= HARD CODE DATA =================
  final TextEditingController emailController =
      TextEditingController(text: "admin@lizaflorist.com");

  final TextEditingController phoneController =
      TextEditingController(text: "012-3456789");

  final TextEditingController whatsappController =
      TextEditingController(text: "012-3456789");

  final TextEditingController locationController =
      TextEditingController(text: "Bemban, Melaka");

  bool isEditing = false;

  // ================= LOGOUT (ADMIN ONLY) =================
  Future<void> logout(BuildContext context) async {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const LoginPage(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Profile"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(isEditing ? Icons.save : Icons.edit),
            onPressed: () {
              setState(() {
                isEditing = !isEditing;
              });

              if (!isEditing) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Profile updated"),
                  ),
                );
              }
            },
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 20),

            // ================= PROFILE IMAGE =================
            CircleAvatar(
              radius: 60,
              backgroundColor: Colors.grey.shade200,
              backgroundImage:
                  const AssetImage("assets/images/admin.jpg"),
              onBackgroundImageError: (_, __) {
                debugPrint("❌ Failed to load admin image");
              },
            ),

            const SizedBox(height: 12),

            const Text(
              "Liza Florist Admin",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 30),

            // ================= PROFILE FIELDS =================
            _buildField(
              label: "Email",
              controller: emailController,
              enabled: isEditing,
              icon: Icons.email,
            ),

            _buildField(
              label: "Phone Number",
              controller: phoneController,
              enabled: isEditing,
              icon: Icons.phone,
            ),

            _buildField(
              label: "WhatsApp Number",
              controller: whatsappController,
              enabled: isEditing,
              icon: Icons.chat,
            ),

            _buildField(
              label: "Location",
              controller: locationController,
              enabled: isEditing,
              icon: Icons.location_on,
            ),

            const SizedBox(height: 30),

            // ================= LOGOUT BUTTON =================
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding:
                      const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: const Icon(Icons.logout),
                label: const Text("Logout"),
                onPressed: () => logout(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= REUSABLE FIELD =================
  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required bool enabled,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        enabled: enabled,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
