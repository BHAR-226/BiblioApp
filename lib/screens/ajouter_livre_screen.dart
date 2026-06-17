import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/livre_bloc.dart';
import '../bloc/livre_event.dart';
import '../models/livre.dart';

class AjouterLivreScreen extends StatefulWidget {
  @override
  State<AjouterLivreScreen> createState() => _AjouterLivreScreenState();
}

class _AjouterLivreScreenState extends State<AjouterLivreScreen> {
  // Clé globale pour valider le formulaire
  final _formKey = GlobalKey<FormState>();

  // Contrôleurs pour chaque champ de texte
  final titreCtrl  = TextEditingController();
  final auteurCtrl = TextEditingController();
  final genreCtrl  = TextEditingController();
  final anneeCtrl  = TextEditingController();
  final noteCtrl   = TextEditingController();

  // État du switch "Lu"
  bool _lu = false;

  @override
  void dispose() {
    // Libération des ressources pour éviter les fuites mémoire
    titreCtrl.dispose();
    auteurCtrl.dispose();
    genreCtrl.dispose();
    anneeCtrl.dispose();
    noteCtrl.dispose();
    super.dispose();
  }

  void save() {
    // Vérifie que tous les champs obligatoires sont valides
    if (!_formKey.currentState!.validate()) return;

    // Création de l'objet Livre avec les données du formulaire
    final livre = Livre(
      titre:  titreCtrl.text.trim(),
      auteur: auteurCtrl.text.trim(),
      annee:  int.tryParse(anneeCtrl.text),       // null si vide
      genre:  genreCtrl.text.trim().isEmpty ? null : genreCtrl.text.trim(),
      note:   double.tryParse(noteCtrl.text),      // null si vide
      lu:     _lu,
    );

    // Envoi de l'event au BLoC
    context.read<LivreBloc>().add(AjouterLivreEvent(livre));

    // Retour à l'écran précédent
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ajouter un livre"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [

            // Champ Titre — obligatoire
            TextFormField(
              controller: titreCtrl,
              decoration: InputDecoration(
                labelText: 'Titre *',
                prefixIcon: const Icon(Icons.book),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Le titre est obligatoire'
                  : null,
            ),
            const SizedBox(height: 12),

            // Champ Auteur — obligatoire
            TextFormField(
              controller: auteurCtrl,
              decoration: InputDecoration(
                labelText: 'Auteur *',
                prefixIcon: const Icon(Icons.person),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'L\'auteur est obligatoire'
                  : null,
            ),
            const SizedBox(height: 12),

            // Champ Année — optionnel, doit être un nombre valide
            TextFormField(
              controller: anneeCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Année de publication',
                prefixIcon: const Icon(Icons.calendar_today),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return null; // optionnel
                final n = int.tryParse(v);
                if (n == null || n < 0 || n > 2100) return 'Année invalide';
                return null;
              },
            ),
            const SizedBox(height: 12),

            // Champ Genre — optionnel
            TextFormField(
              controller: genreCtrl,
              decoration: InputDecoration(
                labelText: 'Genre',
                prefixIcon: const Icon(Icons.category),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 12),

            // Champ Note — optionnel, entre 0 et 5
            TextFormField(
              controller: noteCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Note (0 - 5)',
                prefixIcon: const Icon(Icons.star),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return null; // optionnel
                final n = double.tryParse(v);
                if (n == null || n < 0 || n > 5) return 'Note entre 0 et 5';
                return null;
              },
            ),
            const SizedBox(height: 12),

            // Switch Lu / Non lu
            Card(
              child: SwitchListTile(
                title: const Text('Lu'),
                subtitle: const Text('Avez-vous lu ce livre ?'),
                secondary: const Icon(Icons.check_circle, color: Colors.indigo),
                value: _lu,
                onChanged: (v) => setState(() => _lu = v),
              ),
            ),
            const SizedBox(height: 20),

            // Bouton de sauvegarde
            ElevatedButton.icon(
              onPressed: save,
              icon: const Icon(Icons.add),
              label: const Text('Ajouter le livre'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}