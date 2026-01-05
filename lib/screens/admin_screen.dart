import 'package:flutter/material.dart';
import 'admin_orders_screen.dart';
import 'manage_products_screen.dart'; // Assurez-vous que ce fichier existe
import 'add_product_screen.dart';    // Assurez-vous que ce fichier existe
import 'login_screen.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Tableau de Bord Admin",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blueGrey[900],
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen())
              );
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Bienvenue, Admin",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text("Gérez votre boutique en un clic",
                style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 30),

            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                children: [
                  // 1. ANCIENNE FONCTION : GÉRER LES PRODUITS
                  _adminTile(
                      context,
                      "Produits",
                      Icons.inventory_2,
                      Colors.orange,
                          () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ManageProductsScreen()))
                  ),

                  // 2. ANCIENNE FONCTION : AJOUTER UN PRODUIT
                  _adminTile(
                      context,
                      "Ajouter",
                      Icons.add_business,
                      Colors.green,
                          () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AddProductScreen()))
                  ),

                  // 3. NOUVELLE FONCTION : COMMANDES CLIENTS
                  _adminTile(
                      context,
                      "Commandes",
                      Icons.delivery_dining,
                      Colors.blue,
                          () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminOrdersScreen()))
                  ),

                  // 4. STATISTIQUES (OPTIONNEL)
                  _adminTile(
                      context,
                      "Analyses",
                      Icons.bar_chart,
                      Colors.purple,
                          () { /* Votre future fonction stats */ }
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget personnalisé pour les boutons du menu
  Widget _adminTile(BuildContext context, String label, IconData icon, Color color, VoidCallback action) {
    return InkWell(
      onTap: action,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: color.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 40),
            ),
            const SizedBox(height: 15),
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
      ),
    );
  }
}