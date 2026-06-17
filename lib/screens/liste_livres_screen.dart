import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/livre_bloc.dart';
import '../bloc/livre_event.dart';
import '../bloc/livre_state.dart';
import '../models/livre.dart';
import 'ajouter_livre_screen.dart';
import 'detail_livre_screen.dart';
import 'statistiques_screen.dart';

class ListeLivresScreen extends StatefulWidget {
  const ListeLivresScreen({super.key});

  @override
  State<ListeLivresScreen> createState() => _ListeLivresScreenState();
}

class _ListeLivresScreenState extends State<ListeLivresScreen> {
  // Contrôleur pour la barre de recherche
  final TextEditingController _searchController = TextEditingController();

  // Genre sélectionné pour le filtre (null = tous les genres)
  String? _genreSelectionne;

  // Liste des genres disponibles extraite des livres chargés
  List<String> _genres = [];

  @override
  void initState() {
    super.initState();
    // Chargement initial de la liste des livres
    context.read<LivreBloc>().add(ChargerLivresEvent());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Filtre les livres selon la recherche ET le genre sélectionné
  List<Livre> _filtrerLivres(List<Livre> livres) {
    return livres.where((l) {
      // Filtre par genre si un genre est sélectionné
      final matchGenre = _genreSelectionne == null ||
          l.genre == _genreSelectionne;
      // Filtre par recherche texte
      final matchRecherche = _searchController.text.isEmpty ||
          l.titre.toLowerCase().contains(
              _searchController.text.toLowerCase()) ||
          l.auteur.toLowerCase().contains(
              _searchController.text.toLowerCase());
      return matchGenre && matchRecherche;
    }).toList();
  }

  // Extrait la liste unique des genres depuis les livres
  void _extraireGenres(List<Livre> livres) {
    _genres = livres
        .where((l) => l.genre != null)
        .map((l) => l.genre!)
        .toSet()
        .toList()
      ..sort();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ma Bibliothèque'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        // Bouton statistiques dans l'AppBar
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            tooltip: 'Statistiques',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BlocProvider.value(
                  value: context.read<LivreBloc>(),
                  child: StatistiquesScreen(),
                ),
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Rechercher un livre...',
                hintStyle: const TextStyle(color: Colors.white70),
                prefixIcon: const Icon(Icons.search, color: Colors.white70),
                // Bouton pour effacer la recherche
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear, color: Colors.white70),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white24,
              ),
              onChanged: (query) => setState(() {}),
            ),
          ),
        ),
      ),

      body: BlocConsumer<LivreBloc, LivreState>(
        listener: (context, state) {
          if (state is LivreErreur) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is LivreChargement) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is LivresCharge) {
            // Extraction des genres à chaque mise à jour de la liste
            _extraireGenres(state.livres);
            final livresFiltres = _filtrerLivres(state.livres);

            return Column(
              children: [
                // Barre de filtrage par genre (chips horizontaux)
                if (_genres.isNotEmpty)
                  SizedBox(
                    height: 50,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 8),
                      children: [
                        // Chip "Tous" pour réinitialiser le filtre
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: const Text('Tous'),
                            selected: _genreSelectionne == null,
                            onSelected: (_) =>
                                setState(() => _genreSelectionne = null),
                            selectedColor: Colors.indigo,
                            labelStyle: TextStyle(
                              color: _genreSelectionne == null
                                  ? Colors.white
                                  : Colors.black,
                            ),
                          ),
                        ),
                        // Un chip par genre disponible
                        ..._genres.map((genre) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(genre),
                            selected: _genreSelectionne == genre,
                            onSelected: (_) => setState(
                                    () => _genreSelectionne = genre),
                            selectedColor: Colors.indigo,
                            labelStyle: TextStyle(
                              color: _genreSelectionne == genre
                                  ? Colors.white
                                  : Colors.black,
                            ),
                          ),
                        )),
                      ],
                    ),
                  ),

                // Compteur de résultats
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 4),
                  child: Row(
                    children: [
                      Text(
                        '${livresFiltres.length} livre(s)',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),

                // Liste des livres filtrés
                Expanded(child: _buildListe(livresFiltres)),
              ],
            );
          }

          if (state is LivreErreur) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 60, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(state.message, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context
                        .read<LivreBloc>()
                        .add(ChargerLivresEvent()),
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }

          return const SizedBox();
        },
      ),

      // Bouton flottant pour ajouter un livre
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.indigo,
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: context.read<LivreBloc>(),
                child: AjouterLivreScreen(),
              ),
            ),
          );
          if (mounted) {
            context.read<LivreBloc>().add(ChargerLivresEvent());
          }
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  // Widget — liste vide ou liste de cartes
  Widget _buildListe(List<Livre> livres) {
    if (livres.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.menu_book, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text('Aucun livre trouvé',
                style: TextStyle(fontSize: 18, color: Colors.grey)),
            SizedBox(height: 8),
            Text('Essayez un autre filtre ou ajoutez un livre',
                style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: livres.length,
      itemBuilder: (context, index) {
        return _buildCarteLivre(livres[index]);
      },
    );
  }

  // Widget — carte individuelle d'un livre
  Widget _buildCarteLivre(Livre livre) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        // Avatar avec la première lettre du titre
        leading: CircleAvatar(
          backgroundColor: Colors.indigo,
          child: Text(
            livre.titre[0].toUpperCase(),
            style: const TextStyle(color: Colors.white),
          ),
        ),
        title: Text(livre.titre,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(livre.auteur),
            if (livre.genre != null)
              Chip(
                label: Text(livre.genre!,
                    style: const TextStyle(fontSize: 11)),
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
              ),
          ],
        ),
        // Icône indiquant si le livre est lu ou non
        trailing: Icon(
          livre.lu ? Icons.check_circle : Icons.radio_button_unchecked,
          color: livre.lu ? Colors.green : Colors.grey,
        ),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: context.read<LivreBloc>(),
                child: DetailLivreScreen(livre: livre),
              ),
            ),
          );
          if (mounted) {
            context.read<LivreBloc>().add(ChargerLivresEvent());
          }
        },
      ),
    );
  }
}