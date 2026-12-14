class Categorie {
  const Categorie({this.id, required this.nom, this.description = ''});
  final int? id;
  final String nom;
  final String description;

  factory Categorie.fromJson(Map<String, dynamic> json) => Categorie(
    id: json['id'] as int?,
    nom: json['nom'] as String,
    description: json['description'] ?? '',
  );

  Map<String, dynamic> toJson() => {'nom': nom, 'description': description};
}
