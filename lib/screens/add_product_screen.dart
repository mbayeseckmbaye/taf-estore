import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart'; // Nécessaire pour kIsWeb
import 'package:image_picker/image_picker.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _descController = TextEditingController();

  File? _imageFile;          // Pour Mobile (Android/iOS)
  Uint8List? _webImage;      // Pour le Web (Ordinateur)
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  // --- TA NOUVELLE IP ---
  final String _serverIp = "10.151.53.123";

  // Fonction qui ouvre l'explorateur de fichiers de ton ordinateur
  Future<void> _pickImage() async {
    final XFile? selected = await _picker.pickImage(
      source: ImageSource.gallery, // Ouvre les dossiers de la machine
    );

    if (selected != null) {
      if (kIsWeb) {
        var bytes = await selected.readAsBytes();
        setState(() {
          _webImage = bytes;
        });
      } else {
        setState(() {
          _imageFile = File(selected.path);
        });
      }
    }
  }

  Future<void> _submitProduct() async {
    if ((_webImage == null && _imageFile == null) || _nameController.text.isEmpty) {
      _showSnackBar("Veuillez choisir une photo et un nom", Colors.orange);
      return;
    }

    setState(() => _isLoading = true);

    try {
      var request = http.MultipartRequest('POST', Uri.parse("http://$_serverIp/taf/add_product.php"));
      request.fields['name'] = _nameController.text;
      request.fields['price'] = _priceController.text;
      request.fields['description'] = _descController.text;

      // Envoi de l'image (Gestion Web vs Mobile)
      if (kIsWeb) {
        request.files.add(http.MultipartFile.fromBytes('image', _webImage!, filename: 'upload.jpg'));
      } else {
        request.files.add(await http.MultipartFile.fromPath('image', _imageFile!.path));
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      final data = json.decode(response.body);
      if (data['status'] == "success") {
        _showSnackBar("Produit ajouté avec succès !", Colors.green);
        Navigator.pop(context);
      } else {
        _showSnackBar("Erreur serveur : ${data['message']}", Colors.red);
      }
    } catch (e) {
      _showSnackBar("Erreur de connexion. Vérifiez l'IP.", Colors.red);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: color));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ajouter un produit"),
        backgroundColor: Colors.orange[800],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // --- ZONE CLIQUEABLE POUR CHOISIR L'IMAGE ---
            GestureDetector(
              onTap: _pickImage, // CLIC ICI -> OUVRE L'ORDINATEUR
              child: Container(
                height: 250,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.orange, width: 2),
                ),
                child: _webImage != null || _imageFile != null
                    ? ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: kIsWeb
                      ? Image.memory(_webImage!, fit: BoxFit.cover)
                      : Image.file(_imageFile!, fit: BoxFit.cover),
                )
                    : const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_photo_alternate_outlined, size: 70, color: Colors.orange),
                    SizedBox(height: 10),
                    Text(
                      "CLIQUEZ ICI POUR CHOISIR UNE PHOTO",
                      style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Nom du produit", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Prix (F CFA)", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 30),
            _isLoading
                ? const CircularProgressIndicator()
                : SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _submitProduct,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange[800]),
                child: const Text("ENREGISTRER LE PRODUIT", style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}