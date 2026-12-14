import 'client.dart';
import 'produit.dart';

class Commande {
  const Commande({
    required this.id,
    required this.date,
    required this.client,
    required this.produits,
  });
  final int id;
  final DateTime date;
  final Client client;
  final List<Produit> produits;

  factory Commande.fromJson(Map<String, dynamic> json) => Commande(
    id: json['id'] as int,
    date: DateTime.parse(json['date']),
    client: Client.fromJson(json['client']),
    produits: (json['produits'] as List)
        .map((x) => Produit.fromJson(x))
        .toList(),
  );
}
