import 'package:equatable/equatable.dart';
import 'package:projetflutter/models/livre.dart';

// Classe mère abstraite — tous les events en héritent
abstract class LivreEvent extends Equatable {
  @override
  List<Object> get props => [];
}

// Charger tous les livres
class ChargerLivresEvent extends LivreEvent {}

// Ajouter un livre
class AjouterLivreEvent extends LivreEvent {
  final Livre livre;
  AjouterLivreEvent(this.livre);

  @override
  List<Object> get props => [livre];
}

// Modifier un livre
class ModifierLivreEvent extends LivreEvent {
  final String id;
  final Livre livre;

   ModifierLivreEvent(this.id, this.livre);

  @override
  List<Object> get props => [id, livre];
}

// Supprimer un livre
class SupprimerLivreEvent extends LivreEvent {
  final String id;

   SupprimerLivreEvent(this.id);

  @override
  List<Object> get props => [id];
}

// Rechercher / filtrer
class RechercherLivresEvent extends LivreEvent {
  final String query;

  RechercherLivresEvent(this.query);

  @override
  List<Object> get props => [query];
}