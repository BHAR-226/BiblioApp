import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/livre_bloc.dart';
import '../bloc/livre_state.dart';
import '../models/livre.dart';

class StatistiquesScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Statistiques"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: BlocBuilder<LivreBloc, LivreState>(
        builder: (context, state) {

          // Affichage du chargement
          if (state is LivreChargement) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is LivresCharge) {
            final livres = state.livres;

            // Calcul des statistiques
            final total       = livres.length;
            final lus         = livres.where((l) => l.lu).length;
            final nonLus      = total - lus;
            final pourcentage = total > 0 ? (lus / total * 100).toStringAsFixed(1) : '0';

            // Note moyenne (uniquement les livres avec une note)
            final avecNote = livres.where((l) => l.note != null).toList();
            final noteMoyenne = avecNote.isEmpty
                ? null
                : avecNote.map((l) => l.note!).reduce((a, b) => a + b) /
                avecNote.length;

            // Comptage par genre
            final Map<String, int> parGenre = {};
            for (final l in livres) {
              if (l.genre != null) {
                parGenre[l.genre!] = (parGenre[l.genre!] ?? 0) + 1;
              }
            }

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [

                // Section — Chiffres clés
                _sectionTitre('Chiffres clés'),
                const SizedBox(height: 8),
                Row(
                  children: [
                    // Total livres
                    Expanded(
                      child: _carteStatistique(
                        icone: Icons.menu_book,
                        couleur: Colors.indigo,
                        valeur: '$total',
                        label: 'Total livres',
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Livres lus
                    Expanded(
                      child: _carteStatistique(
                        icone: Icons.check_circle,
                        couleur: Colors.green,
                        valeur: '$lus',
                        label: 'Lus',
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Livres non lus
                    Expanded(
                      child: _carteStatistique(
                        icone: Icons.radio_button_unchecked,
                        couleur: Colors.orange,
                        valeur: '$nonLus',
                        label: 'Non lus',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Barre de progression de lecture
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Progression de lecture',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            Text('$pourcentage%',
                                style: const TextStyle(
                                    color: Colors.indigo,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        // Barre de progression
                        LinearProgressIndicator(
                          value: total > 0 ? lus / total : 0,
                          backgroundColor: Colors.grey[200],
                          valueColor: const AlwaysStoppedAnimation(Colors.indigo),
                          minHeight: 10,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Note moyenne
                if (noteMoyenne != null) ...[
                  _sectionTitre('Note moyenne'),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 40),
                          const SizedBox(width: 16),
                          Text(
                            noteMoyenne.toStringAsFixed(1),
                            style: const TextStyle(
                                fontSize: 32, fontWeight: FontWeight.bold),
                          ),
                          const Text(' / 5',
                              style: TextStyle(fontSize: 18, color: Colors.grey)),
                          const SizedBox(width: 8),
                          Text('(${avecNote.length} avis)',
                              style: const TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Répartition par genre
                if (parGenre.isNotEmpty) ...[
                  _sectionTitre('Répartition par genre'),
                  const SizedBox(height: 8),
                  // Trier par nombre décroissant
                  ...parGenre.entries
                      .toList()
                      .sorted((a, b) => b.value.compareTo(a.value))
                      .map((entry) => _ligneGenre(
                    genre: entry.key,
                    count: entry.value,
                    total: total,
                  )),
                ],
              ],
            );
          }

          // État initial ou erreur
          return const Center(child: Text("Aucune donnée disponible"));
        },
      ),
    );
  }

  // Widget — titre de section
  Widget _sectionTitre(String titre) {
    return Text(
      titre,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: Colors.indigo,
      ),
    );
  }

  // Widget — carte de statistique individuelle
  Widget _carteStatistique({
    required IconData icone,
    required Color couleur,
    required String valeur,
    required String label,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icone, color: couleur, size: 30),
            const SizedBox(height: 8),
            Text(valeur,
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: couleur)),
            Text(label,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  // Widget — ligne de genre avec barre de progression
  Widget _ligneGenre({
    required String genre,
    required int count,
    required int total,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.category, size: 16, color: Colors.indigo),
                    const SizedBox(width: 8),
                    Text(genre,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                Text('$count livre(s)',
                    style: const TextStyle(color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 8),
            // Barre proportionnelle au total
            LinearProgressIndicator(
              value: count / total,
              backgroundColor: Colors.grey[200],
              valueColor: const AlwaysStoppedAnimation(Colors.indigo),
              borderRadius: BorderRadius.circular(5),
            ),
          ],
        ),
      ),
    );
  }
}

// Extension pour trier les MapEntry
extension SortedList<T> on List<T> {
  List<T> sorted(int Function(T, T) compare) {
    final copy = [...this];
    copy.sort(compare);
    return copy;
  }
}