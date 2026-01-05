import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../data/cart_manager.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  final String userEmail;
  const HomeScreen({super.key, this.userEmail = "Client"});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<dynamic> _products = [];
  bool _isLoading = true;
  final String _apiUrl = "http://10.151.53.123/taf/get_products.php";

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    try {
      final response = await http.get(Uri.parse(_apiUrl));
      if (response.statusCode == 200) {
        setState(() {
          _products = json.decode(response.body);
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  // --- LOGIQUE DE DÉCONNEXION ---
  void _logout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Déconnexion"),
        content: const Text("Voulez-vous vraiment quitter l'application ?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler"),
          ),
          TextButton(
            onPressed: () {
              CartManager.clearCart(); // On vide le panier par sécurité
              // Redirection vers Login en effaçant toutes les pages précédentes
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                    (route) => false,
              );
            },
            child: const Text("Oui, me déconnecter", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("E-STORE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.orange[800],
        actions: [_buildCartIcon()],
      ),
      drawer: _buildDrawer(context),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.orange))
          : Column(
        children: [
          _buildHeader(),
          Expanded(
            child: _products.isEmpty
                ? const Center(child: Text("Aucun produit disponible"))
                : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.72,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: _products.length,
              itemBuilder: (context, index) => _productCard(_products[index]),
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGETS ---

  Widget _buildCartIcon() {
    return Stack(
      alignment: Alignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.shopping_cart, color: Colors.white),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CartScreen())).then((_) => setState(() {})),
        ),
        if (CartManager.getCartItems().isNotEmpty)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(10)),
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              child: Text('${CartManager.getCartItems().length}', style: const TextStyle(color: Colors.white, fontSize: 10)),
            ),
          ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.orange[800], borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30))),
      child: TextField(
        decoration: InputDecoration(
          hintText: "Rechercher...",
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
        ),
      ),
    );
  }

  Widget _productCard(dynamic p) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Column(
        children: [
          Expanded(child: ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(15)), child: Image.network(p['image_url'] ?? '', fit: BoxFit.cover, width: double.infinity))),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Text(p['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 1),
                Text("${p['price']} F CFA", style: TextStyle(color: Colors.orange[900], fontWeight: FontWeight.bold)),
                ElevatedButton(
                  onPressed: () {
                    setState(() => CartManager.addToCart(p));
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.orange[800]),
                  child: const Text("Ajouter", style: TextStyle(color: Colors.white)),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(color: Colors.orange[800]),
            accountName: const Text("Client E-STORE"),
            accountEmail: Text(widget.userEmail),
            currentAccountPicture: const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.person, color: Colors.orange, size: 40)),
          ),
          ListTile(leading: const Icon(Icons.home), title: const Text("Accueil"), onTap: () => Navigator.pop(context)),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text("Mon Profil"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => ProfileScreen(email: widget.userEmail)));
            },
          ),
          ListTile(leading: const Icon(Icons.shopping_bag_outlined), title: const Text("Mon Panier"), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CartScreen()))),

          const Spacer(), // Pousse le bouton de déconnexion vers le bas
          const Divider(),

          // BOUTON DECONNEXION
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text("DÉCONNEXION", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            onTap: () => _logout(context),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}