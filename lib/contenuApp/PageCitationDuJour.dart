import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CitationDuJour extends StatefulWidget {
  @override
  _CitationDuJourState createState() => _CitationDuJourState();
}

class _CitationDuJourState extends State<CitationDuJour> {
  Map<String, dynamic> citationDuJour = {};

  @override
  void initState() {
    super.initState();
    _chargerCitationDuJour();
  }

  Future<void> _chargerCitationDuJour() async {
    // Charger le contenu du fichier JSON
    final String response = await rootBundle.loadString(
      'assets/citations.json',
    );
    final List<dynamic> data = json.decode(response);

    // Logique pour choisir une citation basée sur le jour de l'année
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
    final index = dayOfYear % data.length;
    
    if (mounted) {
      setState(() {
        citationDuJour = data[index];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     
      appBar: AppBar(

        title: Text('Citation du Jour', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 24)),
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.green[700]!, Colors.lightGreen[400]!],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),

        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: citationDuJour.isEmpty
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: EdgeInsets.all(15.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Icon(Icons.format_quote, size: 50, color: Colors.lightGreen[400]),
                  SizedBox(height: 20),
                  Text(
                    '"${citationDuJour["texte"]}"',
                    style: TextStyle(
                      fontSize: 22,
                      fontStyle: FontStyle.italic,
                      color: Colors.green[800],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 30),
                  Text(
                    '- ${citationDuJour["auteur"]}',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.right,
                  ),
                  SizedBox(height: 10),
                  Chip(
                    label: Text(
                      citationDuJour["categorie"]!,
                      style: TextStyle(color: Colors.white),
                    ),
                    backgroundColor: Colors.blueGrey[200],
                  ),
                 
                ],
              ),
            ),
    );
  }
}