import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:projetflutter/bloc/livre_event.dart';
import 'package:projetflutter/bloc/livre_state.dart';
import 'package:projetflutter/repositories/livre_repository.dart';

class LivreBloc extends Bloc<LivreEvent, LivreState> {
  final LivreRepository _repository;
  LivreBloc(this._repository) : super(LivreInitial()) {

    // Charger tous les livres
    on<ChargerLivresEvent>((event, emit) async {
      emit(LivreChargement());
      try {
        final livres = await _repository.getAll();
        emit(LivresCharge(livres));  // ← était LivreCharge, maintenant LivresCharge
      } catch (e) {
        emit(LivreErreur('Erreur de chargement : $e'));
      }
    });
    // Ajouter un livre
    on<AjouterLivreEvent>((event, emit) async {
      // Indique à l'interface que l'opération est en cours
      emit(LivreChargement());
      try {
        // Ajoute le livre dans le dépôt
        await _repository.add(event.livre);

        // Informe que l'ajout s'est bien passé
        emit(LivreOperationReussie('Livre ajouté avec succès'));

        // Recharge la liste complète des livres
        final livres = await _repository.getAll();
        emit(LivresCharge(livres));
      } catch (e) {
        // Remonte une erreur si l'ajout échoue
        emit(LivreErreur('Erreur lors de l\'ajout : $e'));
      }
    });

    //Modifier un livre
    on<ModifierLivreEvent>((event, emit) async {
      emit(LivreChargement());
      try {
        // Met à jour le livre existant
        await _repository.update(event.livre);

        // Confirme la modification
        emit(LivreOperationReussie('Livre modifié avec succès'));

        // Recharge les données après modification
        final livres = await _repository.getAll();
        emit(LivresCharge(livres));
      } catch (e) {
        emit(LivreErreur('Erreur lors de la modification : $e'));
      }
    });

    //Supprimer un livre
    on<SupprimerLivreEvent>((event, emit) async {
      emit(LivreChargement());
      try {
        // Supprime le livre par son identifiant
        await _repository.delete(event.id);

        // Confirme la suppression
        emit(LivreOperationReussie('Livre supprimé'));

        // Recharge la liste mise à jour
        final livres = await _repository.getAll();
        emit(LivresCharge(livres));
      } catch (e) {
        emit(LivreErreur('Erreur lors de la suppression : $e'));
      }
    });


    // Rechercher / filtrer
    on<RechercherLivresEvent>((event, emit) async {
      emit(LivreChargement());
      try {
        final livres = await _repository.getAll();
        // Filtrage côté client sur le titre et l'auteur
        final resultats = livres.where((l) =>
        l.titre.toLowerCase().contains(event.query.toLowerCase()) ||
            l.auteur.toLowerCase().contains(event.query.toLowerCase())
        ).toList();
        emit(LivresCharge(resultats));
      } catch (e) {
        emit(LivreErreur('Erreur de recherche : $e'));
      }
    });


  }
}
