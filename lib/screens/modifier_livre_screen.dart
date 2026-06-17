import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/livre.dart';
import '../bloc/livre_bloc.dart';
import '../bloc/livre_event.dart';

class ModifierLivreScreen extends StatefulWidget {
  // Le livre à modifier est passé en paramètre
  final Livre livre;

  const ModifierLivreScreen({super.key, required this.livre});

  @override
  State<ModifierLivreScreen> createState() => _ModifierLivreScreenState();
}

class _ModifierLivreScreenState extends State<ModifierLivreScreen> {
  // Clé globale pour valider le formulaire
  final _formKey = GlobalKey<FormState>();

  // Contrôleurs initialisés avec les valeurs existantes du livre
  late TextEditingController titreCtrl;
  late TextEditingController auteurCtrl;
  late TextEditingController anneeCtrl;
  late TextEditingController genreCtrl;
  late TextEditingController noteCtrl;
  late bool _lu;

  @override
  void initState() {
    super.initState();
    // Pré-remplissage des champs avec les données du livre existant
    titreCtrl  = TextEditingController(text: widget.livre.titre);
    auteurCtrl = TextEditingController(text: widget.livre.auteur);
    anneeCtrl  = TextEditingController(text: widget.livre.annee?.toString() ?? '');
    genreCtrl  = TextEditingController(text: widget.livre.genre ?? '');
    noteCtrl   = TextEditingController(text: widget.livre.note?.toString() ?? '');
    _lu        = widget.livre.lu;
  }

  @override
  void dispose() {
    // Libération des ressources
    titreCtrl.dispose();
    auteurCtrl.dispose();
    anneeCtrl.dispose();
    genreCtrl.dispose();
    noteCtrl.dispose();
    super.dispose();
  }

  void update() {
    // Vérifie la validité du formulaire avant de sauvegarder
    if (!_formKey.currentState!.validate()) return;

    // Création d'un nouveau Livre avec les données modifiées
    // On conserve le même id pour mettre à jour le bon enregistrement
    final updated = Livre(
      id:     widget.livre.id,
      titre:  titreCtrl.text.trim(),
      auteur: auteurCtrl.text.trim(),
      annee:  int.tryParse(anneeCtrl.text),
      genre:  genreCtrl.text.trim().isEmpty ? null : genreCtrl.text.trim(),
      note:   double.tryParse(noteCtrl.text),
      lu:     _lu,
    );

    // Envoi de l'event de modification au BLoC
    context.read<LivreBloc>().add(ModifierLivreEvent(widget.livre.id!, updated));

    // Retour à l'écran précédent
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Modifier le livre"),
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

            // Champ Année — optionnel
            TextFormField(
              controller: anneeCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Année de publication',
                prefixIcon: const Icon(Icons.calendar_today),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return null;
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
                if (v == null || v.isEmpty) return null;
                final n = double.tryParse(v);
                if (n == null || n < 0 || n > 5) return 'Note entre 0 et 5';
                return null;
              },
            ),
            const SizedBox(height: 12),

            // Switch Lu / Non lu — pré-rempli avec la valeur existante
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
              onPressed: update,
              icon: const Icon(Icons.save),
              label: const Text('Enregistrer les modifications'),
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