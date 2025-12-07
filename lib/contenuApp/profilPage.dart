// ignore: file_names
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfilPage extends StatelessWidget {
  const ProfilPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mon Profil'),
        automaticallyImplyLeading: false,
        centerTitle: true,
      ),
      // Utilise un StreamBuilder pour écouter les changements de l'utilisateur
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.userChanges(),
        builder: (context, snapshot) {
          // Affiche un indicateur de chargement pendant l'attente
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          // Si aucune donnée utilisateur n'est disponible
          if (!snapshot.hasData || snapshot.data == null) {
            return Center(child: Text("Utilisateur non trouvé."));
          }

          final user = snapshot.data!;

          // Affiche le contenu de la page une fois les données reçues
          return Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.grey.shade300,
                  // Utilise NetworkImage si photoURL n'est pas null
                  backgroundImage: user.photoURL != null
                      ? NetworkImage(user.photoURL!)
                      : null,
                  // Affiche une icône si photoURL est null
                  child: user.photoURL == null
                      ? Icon(
                          Icons.person,
                          size: 50,
                          color: Colors.grey.shade800,
                        )
                      : null,
                ),
                SizedBox(height: 20),
                Text(
                  user.displayName ??
                      user.email?.split('@').first ??
                      'Utilisateur',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 5),
                Text(user.email ?? ''),
                SizedBox(height: 30),
                ElevatedButton.icon(
                  onPressed: () async {
                    await FirebaseAuth.instance.signOut();
                  },
                  icon: Icon(Icons.logout),
                  label: Text('Déconnexion'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),
                SizedBox(height: 20),
                Divider(),
                ListTile(
                  leading: Icon(Icons.star),
                  title: Text(
                    'Objectifs accomplis',
                    style: TextStyle(color: Colors.lightGreen, fontSize: 18),
                  ),
                  trailing: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('objectifs')
                        .where('userId', isEqualTo: user.uid)
                        .where('accompli', isEqualTo: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        );
                      }
                      return Text(
                        snapshot.hasData
                            ? '${snapshot.data!.docs.length}'
                            : '0',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.lightGreen,
                        ),
                      );
                    },
                  ),
                ),
                ListTile(
                  leading: Icon(Icons.flag),
                  title: Text(
                    'Objectifs en cours',
                    style: TextStyle(color: Colors.orange, fontSize: 18),
                  ),
                  trailing: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('objectifs')
                        .where('userId', isEqualTo: user.uid)
                        .where('accompli', isEqualTo: false)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        );
                      }
                      return Text(
                        snapshot.hasData
                            ? '${snapshot.data!.docs.length}'
                            : '0',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}