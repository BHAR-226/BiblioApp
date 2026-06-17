import '../models/livre.dart';
import '../services/api_service.dart';

class LivreRepository {
  // On injecte le service via le constructeur
  final ApiService api;

  LivreRepository(this.api);

  // READ ALL
  Future<List<Livre>> getAll() {
    return api.getLivres();
  }
  // READ ONE
  Future<Livre> getOne(int id) {
    return api.getLivre(id);
  }
  // CREATE
  Future<Livre> add(Livre l) {
    return api.addLivre(l);
  }

  // update
  Future<Livre> update(Livre l) {
    return api.updateLivre(l.id!, l);
  }

  // DELETE
  Future<void> delete(String id) {
    return api.deleteLivre(id);
  }
}