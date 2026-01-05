import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _register() async {
    // Vérification locale avant l'envoi
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez remplir tous les champs"), backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse("http://172.27.1.60/taf/register.php"),
        body: {
          "email": _emailController.text.trim(),
          "password": _passwordController.text,
        },
      ).timeout(const Duration(seconds: 10)); // Ajout d'un timeout

      // Debug: Affiche ce que le serveur répond réellement dans la console
      print("Réponse brute du serveur: ${response.body}");

      if (response.statusCode == 200) {
        // Tentative de décodage JSON
        final data = json.decode(response.body);

        if (data['status'] == "success") {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Compte créé !"), backgroundColor: Colors.green),
          );
          Navigator.pop(context); // Retour au Login
        } else {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(data['message'] ?? "Erreur inconnue"), backgroundColor: Colors.red),
          );
        }
      } else {
        throw Exception("Erreur serveur: ${response.statusCode}");
      }
    } on FormatException catch (e) {
      // C'est ici que l'erreur "<br />" est attrapée
      print("Erreur de format (Probablement PHP): $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Le serveur a renvoyé un format invalide. Vérifiez vos logs PHP."), backgroundColor: Colors.red),
      );
    } catch (e) {
      print("Erreur de connexion: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur : $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Inscription"), backgroundColor: Colors.blue),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView( // Ajout pour éviter les erreurs de pixels si le clavier sort
          child: Column(
            children: [
              const Icon(Icons.person_add, size: 80, color: Colors.blue),
              const SizedBox(height: 20),
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: "Email", border: OutlineInputBorder()),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _passwordController,
                decoration: const InputDecoration(labelText: "Mot de passe", border: OutlineInputBorder()),
                obscureText: true,
              ),
              const SizedBox(height: 25),
              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                onPressed: _register,
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                child: const Text("S'INSCRIRE"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}