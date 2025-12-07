import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import "package:firebase_storage/firebase_storage.dart";
import 'package:entrepreneur_plus/Connexion.dart';
import 'package:entrepreneur_plus/about.dart';
import 'package:entrepreneur_plus/auth.dart';
import 'package:entrepreneur_plus/contenuApp/PageCitationDuJour.dart';
import 'package:entrepreneur_plus/contenuApp/objectifPage.dart';
import 'package:entrepreneur_plus/contenuApp/profilPage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class BienvenuPage extends StatefulWidget {
  const BienvenuPage({super.key});

  @override
  State<BienvenuPage> createState() => _BienvenuPageState();
}

class _BienvenuPageState extends State<BienvenuPage> {
  int _currentIndex = 0;
  final List<Widget> _pages = [CitationDuJour(), ObjectifsPage(), ProfilPage()];
  final ImagePicker _picker = ImagePicker();
  final User? user = AuthService().getCurrentUser();

  Future<void> _pickAndUploadImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (image == null || user == null) return;

    final File imageFile = File(image.path);

    try {
      // 1. Créer une référence sur Firebase Storage
      final ref = FirebaseStorage.instance
          .ref('profile_images')
          .child('${user!.uid}.jpg');

      // 2. Téléverser le fichier
      await ref.putFile(imageFile);

      // 3. Obtenir l'URL de téléchargement
      final url = await ref.getDownloadURL();

      // 4. Mettre à jour le profil de l'utilisateur
      await user!.updatePhotoURL(url);

      // Rafraîchir l'interface
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Photo de profil mise à jour !'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      // AJOUTE CETTE LIGNE POUR VOIR L'ERREUR DANS LA CONSOLE
      print("ERREUR DÉTAILLÉE : $e");

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de la mise à jour de la photo.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawerEnableOpenDragGesture: true,
      drawer: Drawer(
        child: ListView(
          children: <Widget>[
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.blue),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: _pickAndUploadImage,
                    child: CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.white,
                      // On utilise maintenant l'URL de l'utilisateur Firebase
                      backgroundImage: user?.photoURL != null
                          ? NetworkImage(user!.photoURL!)
                          : null,
                      child: user?.photoURL == null
                          ? Icon(
                              Icons.camera_alt,
                              size: 40,
                              color: Colors.grey[800],
                            )
                          : null,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    user?.displayName ?? user?.email ?? 'Utilisateur',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: Icon(Icons.home),
              title: Text('Accueil'),
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  _currentIndex = 0; // Aller à la page d'accueil
                });
              },
            ),
            ListTile(
              leading: Icon(Icons.settings),
              title: Text('Paramètres'),
              onTap: () {
                // Action pour les paramètres
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: Icon(Icons.info),
              title: Text('À propos'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AboutScreen()),
                );
              },
            ),
          ],
        ),
      ),
      appBar: AppBar(
        elevation: 30,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        title: Text(
          "Bienvenu(e): ${user?.displayName ?? user?.email?.split('@').first ?? 'Utilisateur'}",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            color: Colors.red,
            onPressed: () async {
              await AuthService().signOut();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => Connexion()),
                (Route<dynamic> route) => false,
              );
            },
          ),
        ],
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        elevation: 30,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.blue[800],
        type: BottomNavigationBarType.shifting,
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.lightbulb_outline),
            label: 'Citation',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.flag_outlined),
            label: 'Objectifs',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
