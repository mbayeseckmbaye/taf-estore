import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart'; // Importez votre HomeScreen
import 'screens/product_details_screen.dart';
import 'data/cart_manager.dart';

void main() {
  // Indispensable pour l'initialisation des services Flutter
  WidgetsFlutterBinding.ensureInitialized();

  // CORRECTION : On retire le 'await' car la méthode loadCart est définie comme 'void'
  // Cela supprime l'erreur : "This expression has a type of 'void' so its value can't be used"
  CartManager.loadCart();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'E-Store Taf',
      theme: ThemeData(
        primarySwatch: Colors.orange, // Changé en orange pour correspondre à votre design
        useMaterial3: false,
      ),
      // L'application démarre sur l'écran de connexion
      home: LoginScreen(),
    );
  }
}

// Note : Votre ProductListScreen (ci-dessous) est une version de test.
// Dans votre application réelle, après le Login, vous devrez naviguer vers 'HomeScreen'
// que nous avons créé ensemble pour récupérer les produits depuis MySQL.

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final List<Map<String, dynamic>> allProducts = [
    {
      "id": "1",
      "name": "Ordinateur",
      "price": 300000.0,
      "image": "assets/images/télécharger (1).webp",
      "description": "Un ordinateur puissant pour vos tâches quotidiennes."
    },
    {
      "id": "2",
      "name": "Montre",
      "price": 15000.0,
      "image": "assets/images/montre-homme-edifice-solaire-bracelet-acier.jpg",
      "description": "Une montre élégante et robuste."
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Nos Produits"),
        backgroundColor: Colors.orange[800],
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () {
              // Action pour ouvrir le panier si besoin
            },
          )
        ],
      ),
      body: ListView.builder(
        itemCount: allProducts.length,
        itemBuilder: (context, index) {
          final product = allProducts[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: ListTile(
              leading: Image.asset(
                product["image"],
                width: 50,
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.image_not_supported),
              ),
              title: Text(product["name"]),
              subtitle: Text("${product["price"]} FCFA"),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => ProductDetailsScreen(product: product)
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}