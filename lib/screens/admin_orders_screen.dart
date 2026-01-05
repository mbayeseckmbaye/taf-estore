import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  Future<List<dynamic>> _fetchOrders() async {
    // Remplacez l'IP par la vôtre
    final response = await http.get(Uri.parse("http://10.151.53.123/taf/get_commandes.php"));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Erreur serveur');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      // CORRECTION ICI : appBar au lieu de app_bar
      appBar: AppBar(
        title: const Text("Gestion des Commandes", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blueGrey[800],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _fetchOrders(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return const Center(child: Text("Erreur de connexion au serveur"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Aucune commande enregistrée"));
          }

          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final order = snapshot.data![index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                child: Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Commande #${order['id']}", style: const TextStyle(fontWeight: FontWeight.bold)),
                      const Divider(),
                      Text("Client: ${order['client_email']}"),
                      Text("Articles: ${order['produits']}", style: const TextStyle(color: Colors.blueGrey)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(Icons.location_on, size: 16, color: Colors.red),
                          Expanded(child: Text(" Adresse: ${order['adresse_livraison']}")),
                        ],
                      ),
                      Row(
                        children: [
                          const Icon(Icons.phone, size: 16, color: Colors.green),
                          Text(" Tel: ${order['telephone']}"),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text("${order['total_prix']} F CFA",
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}