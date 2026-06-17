import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:projetflutter/screens/modifier_livre_screen.dart';
import '../models/livre.dart';
import '../bloc/livre_bloc.dart';
import '../bloc/livre_event.dart';

class DetailLivreScreen extends StatelessWidget {
  // Le livre à afficher passé en paramètre
  final Livre livre;

  const DetailLivreScreen({required this.livre});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(livre.titre),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          // En-tête avec initiale du titre
          Center(
            child: CircleAvatar(
              radius: 50,
              backgroundColor: Colors.indigo,
              child: Text(
                livre.titre[0].toUpperCase(),
                style: const TextStyle(fontSize: 40, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Carte des informations du livre
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // Titre
                  _infoRow(Icons.book, 'Titre', livre.titre),
                  const Divider(),

                  // Auteur
                  _infoRow(Icons.person, 'Auteur', livre.auteur),
                  const Divider(),

                  // Année — affiché seulement si renseigné
                  if (livre.annee != null) ...[
                    _infoRow(Icons.calendar_today, 'Année',
                        livre.annee.toString()),
                    const Divider(),
                  ],

                  // Genre — affiché seulement si renseigné
                  if (livre.genre != null) ...[
                    _infoRow(Icons.category, 'Genre', livre.genre!),
                    const Divider(),
                  ],

                  // Note — affichée seulement si renseignée
                  if (livre.note != null) ...[
                    _infoRow(Icons.star, 'Note', '${livre.note}/5'),
                    const Divider(),
                  ],

                  // Statut de lecture
                  _infoRow(
                    livre.lu ? Icons.check_circle : Icons.radio_button_unchecked,
                    'Statut',
                    livre.lu ? 'Lu' : 'Non lu',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Bouton Modifier — passe le BLoC à l'écran suivant
          ElevatedButton.icon(
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BlocProvider.value(
                    value: context.read<LivreBloc>(),
                    child: ModifierLivreScreen(livre: livre),
                  ),
                ),
              );
              // Après retour, revenir à la liste (le livre affiché est périmé)
              if (context.mounted) Navigator.pop(context);
            },
            icon: const Icon(Icons.edit),
            label: const Text('Modifier'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
          ),
          const SizedBox(height: 12),

          // Bouton Supprimer — avec dialogue de confirmation
          ElevatedButton.icon(
            onPressed: () async {
              // Dialogue de confirmation avant suppression
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Confirmer la suppression'),
                  content: Text('Supprimer "${livre.titre}" ?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Annuler'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Supprimer',
                          style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );

              // Suppression uniquement si l'utilisateur confirme
              if (confirm == true && context.mounted) {
                context.read<LivreBloc>().add(
                    SupprimerLivreEvent(livre.id!));
                Navigator.pop(context);
              }
            },
            icon: const Icon(Icons.delete),
            label: const Text('Supprimer'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ),
    );
  }

  // Widget helper pour afficher une ligne d'information
  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.indigo, size: 20),
          const SizedBox(width: 12),
          Text('$label : ',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}