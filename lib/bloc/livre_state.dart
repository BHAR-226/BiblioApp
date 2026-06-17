import 'package:equatable/equatable.dart';
import 'package:projetflutter/models/livre.dart';

// Classe mère abstraite — tous les states en héritent
abstract class LivreState extends Equatable {
  @override
  List<Object> get props => [];
}

// État initial — app vient de démarrer
class LivreInitial extends LivreState {}

// Chargement en cours — afficher un spinner
class LivreChargement extends LivreState {}

// Liste chargée avec succès
class LivresCharge extends LivreState {
  final List<Livre> livres;

  LivresCharge(this.livres);

  @override
  List<Object> get props => [livres];
}

// Opération CRUD réussie (ajout/modif/suppression)
class LivreOperationReussie extends LivreState {
  final String message;

  LivreOperationReussie(this.message);

  @override
  List<Object> get props => [message];
}

// Erreur — afficher un message à l'utilisateur
class LivreErreur extends LivreState {
  final String message;

  LivreErreur(this.message);

  @override
  List<Object> get props => [message];
}
