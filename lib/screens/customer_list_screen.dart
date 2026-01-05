import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CustomerListScreen extends StatefulWidget {
  const CustomerListScreen({super.key});

  @override
  State<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen> {
  final String _url = "http://10.151.53.123/taf/get_users.php";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Clients E-STORE", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.purple[800],
        elevation: 0,
        centerTitle: true,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _fetchData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.purple));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Aucun client trouvé dans la table 'estore'"));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final user = snapshot.data![index];
              return Container(
                decoration: BoxDecoration(
                  color: Colors.purple[50],
                  borderRadius: BorderRadius.circular(15),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.purple[800],
                    child: const Icon(Icons.person, color: Colors.white),
                  ),
                  title: Text(
                    user['email'] ?? "Email inconnu",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text("Membre depuis: ${user['created_at'] ?? 'Récemment'}"),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<List<dynamic>> _fetchData() async {
    try {
      final response = await http.get(Uri.parse(_url));
      return json.decode(response.body);
    } catch (e) {
      return [];
    }
  }
}