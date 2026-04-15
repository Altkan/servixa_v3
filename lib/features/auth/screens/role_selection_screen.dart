import 'package:flutter/material.dart';
import '../../dashboard/screens/client_dashboard.dart';
import '../../dashboard/screens/provider_dashboard.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Hoş Geldiniz",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              const Text("Devam etmek için bir rol seçin",
                  style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 40),
              _buildRoleButton(context, "Müşteri Girişi", Icons.person,
                  const ClientDashboard()),
              const SizedBox(height: 20),
              _buildRoleButton(context, "Usta Girişi", Icons.engineering,
                  const ProviderDashboard()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoleButton(
      BuildContext context, String title, IconData icon, Widget destination) {
    return ListTile(
      leading: Icon(icon, size: 30, color: Colors.blueGrey),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (context) => destination)),
      tileColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }
}
