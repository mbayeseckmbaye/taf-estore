import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ManageOrdersScreen extends StatefulWidget {
  const ManageOrdersScreen({super.key});

  @override
  State<ManageOrdersScreen> createState() => _ManageOrdersScreenState();
}

class _ManageOrdersScreenState extends State<ManageOrdersScreen> {
  // Ton IP actuelle
  final String _apiUrl = "http://10.151.53.123/taf/get_all_orders.php";

  Future<List<dynamic>> _fetchOrders() async {
    try {
      final response = await http.get(Uri.parse(_apiUrl)).timeout(const Duration(seconds: 7));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return [];
    } catch (e) {
      print("Erreur commandes: $e");
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text("Toutes les Commandes"),
          backgroundColor: Colors.blue[800]
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _fetchOrders(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Aucune commande ou erreur serveur"));
          }

          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final order = snapshot.data![index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                elevation: 2,
                child: ListTile(
                  leading: const CircleAvatar(
                      backgroundColor: Colors.blue,
                      child: Icon(Icons.receipt_long, color: Colors.white)
                  ),
                  title: Text("Commande #${order['id']}"),
                  subtitle: Text("Client: ${order['customer_email']}\nTotal: ${order['total_amount']} F CFA"),
                  trailing: const Icon(Icons.chevron_right),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }
}