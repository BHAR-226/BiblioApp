
class Livre {
  final String? id;
  final String titre;
  final String auteur;
  final int? annee;
  final String? genre;
  final double? note;
  final bool lu;

  const Livre({
    this.id,
    required this.titre,
    required this.auteur,
    this.annee,
    this.genre,
    this.note,
    this.lu = false,
  });

  //Application objet dart to JSON
  Map<String, dynamic> toJson() => {
    'id': id,
    'titre': titre,
    'auteur': auteur,
    'annee': annee,
    'genre': genre,
    'note': note,
    'lu': lu,
  };

  factory Livre.fromJson(Map<String, dynamic> json) {
    return Livre(
      id: json['id'],
      titre: json['titre'],
      auteur: json['auteur'],
      annee: json['annee'],
      genre: json['genre'],
      note: json['note']?.toDouble(),
      lu: json['lu'] ?? false,
    );
  }

  // Crée une copie du livre avec certains champs modifiés
  // Utile pour la modification sans toucher à l'original
  Livre copyWith({
    String?    id,
    String? titre,
    String? auteur,
    int?    annee,
    String? genre,
    double? note,
    bool?   lu,
  }) {
    return Livre(
      id:     id     ?? this.id,
      titre:  titre  ?? this.titre,
      auteur: auteur ?? this.auteur,
      annee:  annee  ?? this.annee,
      genre:  genre  ?? this.genre,
      note:   note   ?? this.note,
      lu:     lu     ?? this.lu,
    );
  }

}
