import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/livre.dart';

class ApiService {
  // Adresse http en fonction de l'adresse ip du pc serveur
  static const String _base = 'http://172.20.209.190:3000';
  static const _headers = {'Content-Type': 'application/json'};

  void _check(http.Response r) {
    if (r.statusCode < 200 || r.statusCode >= 300) {
      throw Exception('Erreur HTTP ${r.statusCode}: ${r.body}');
    }
  }

  // CREATE
  Future<Livre> addLivre(Livre livre) async {
    final response = await http.post(
      Uri.parse('$_base/livres'),
      headers: _headers,
      body: jsonEncode(livre.toJson()),
    );
    _check(response);
    return Livre.fromJson(jsonDecode(response.body));
  }

  // READ ALL
  Future<List<Livre>> getLivres() async {
    final response = await http.get(Uri.parse('$_base/livres'))
        .timeout(const Duration(seconds: 10),  // ← ajouter
        onTimeout: () => throw Exception('Serveur injoignable'));
    _check(response);
    return (jsonDecode(response.body) as List)
        .map((j) => Livre.fromJson(j))
        .toList();
  }

  // READ ONE
  Future<Livre> getLivre(int id) async {
    final response = await http.get(Uri.parse('$_base/livres/$id'));
    _check(response);
    return Livre.fromJson(jsonDecode(response.body));
  }

  // UPDATE
  Future<Livre> updateLivre(String id, Livre livre) async {
    final r = await http.put(
      Uri.parse('$_base/livres/$id'),
      headers: _headers,
      body: jsonEncode(livre.toJson()),
    );
    _check(r);
    return Livre.fromJson(jsonDecode(r.body));
  }

  // DELETE
  Future<void> deleteLivre(String id) async {
    final response = await http.delete(Uri.parse('$_base/livres/$id'));
    _check(response);
  }
}