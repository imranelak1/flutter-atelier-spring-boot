import 'categorie.dart';

class Produit {
  const Produit({
    this.id,
    required this.nom,
    required this.prix,
    required this.quantite,
    this.categorie,
  });

  final int? id;
  final String nom;
  final double prix;
  final int quantite;
  final Categorie? categorie;

  factory Produit.fromJson(Map<String, dynamic> json) => Produit(
    id: json['id'] as int?,
    nom: json['nom'] as String,
    prix: (json['prix'] as num).toDouble(),
    quantite: json['quantite'] as int,
    categorie: json['categorie'] == null
        ? null
        : Categorie.fromJson(json['categorie']),
  );

  Map<String, dynamic> toJson() => {
    'nom': nom,
    'prix': prix,
    'quantite': quantite,
    'categorie': categorie == null ? null : {'id': categorie!.id},
  };
}
