import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ManageProductsScreen extends StatefulWidget {
  const ManageProductsScreen({super.key});

  @override
  State<ManageProductsScreen> createState() => _ManageProductsScreenState();
}

class _ManageProductsScreenState extends State<ManageProductsScreen> {
  List<dynamic> _products = [];

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  // Récupérer la liste des produits
  Future<void> _fetchProducts() async {
    final response = await http.get(Uri.parse("http://10.151.53.123/taf/get_products.php"));
    if (response.statusCode == 200) {
      setState(() {
        _products = json.decode(response.body);
      });
    }
  }

  // Fonction pour supprimer un produit
  Future<void> _deleteProduct(String id) async {
    final response = await http.post(
      Uri.parse("http://10.151.53.123/taf/delete_product.php"),
      body: {"id": id},
    );
    if (json.decode(response.body)['status'] == "success") {
      _fetchProducts(); // Rafraîchir la liste
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Produit supprimé")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Gérer les Produits"),
        backgroundColor: Colors.orange[800],
      ),
      body: _products.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: _products.length,
        itemBuilder: (context, index) {
          final p = _products[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: ListTile(
              leading: Image.network(p['image_url'], width: 50, errorBuilder: (c, e, s) => const Icon(Icons.image)),
              title: Text(p['name']),
              subtitle: Text("${p['price']} F CFA"),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () {
                      // Ici vous pouvez ouvrir une page de modification
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      _showDeleteDialog(p['id'].toString());
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showDeleteDialog(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirmation"),
        content: const Text("Voulez-vous vraiment supprimer ce produit ?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Annuler")),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteProduct(id);
            },
            child: const Text("Supprimer", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}