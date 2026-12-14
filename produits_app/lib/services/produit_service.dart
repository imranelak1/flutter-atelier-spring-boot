import '../models/produit.dart';
import 'api.dart';

class ProduitService {
  const ProduitService(this.api);
  final Api api;

  Future<List<Produit>> fetchProduits() async {
    final list = await api.request('GET', 'produits') as List;
    return list.map((x) => Produit.fromJson(x)).toList();
  }

  Future<List<Produit>> fetchByCategorie(int id) async {
    final list = await api.request('GET', 'produits/categorie/$id') as List;
    return list.map((x) => Produit.fromJson(x)).toList();
  }

  Future<Produit> getProduit(int id) async =>
      Produit.fromJson(await api.request('GET', 'produits/$id'));

  Future<Produit> addProduit(Produit item) async =>
      Produit.fromJson(await api.request('POST', 'produits', item.toJson()));

  Future<Produit> updateProduit(Produit item) async => Produit.fromJson(
    await api.request('PUT', 'produits/${item.id!}', item.toJson()),
  );

  Future<void> deleteProduit(int id) async {
    await api.request('DELETE', 'produits/$id');
  }
}
