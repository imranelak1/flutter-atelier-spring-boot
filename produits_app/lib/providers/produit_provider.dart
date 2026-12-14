import '../models/produit.dart';
import '../services/produit_service.dart';
import 'liste_provider.dart';

class ProduitProvider extends ListeProvider<Produit> {
  ProduitProvider(this._service);
  final ProduitService _service;
  List<Produit> get produits => items;
  int? _categorieId;
  int? get categorieId => _categorieId;

  Future<void> filterByCategorie(int? id) {
    _categorieId = id;
    return loadProduits();
  }

  Future<void> loadProduits() {
    final id = _categorieId;
    return load(
      id == null ? _service.fetchProduits : () => _service.fetchByCategorie(id),
    );
  }

  Future<void> addProduit(Produit item) async {
    await _service.addProduit(item);
    await filterByCategorie(null);
  }

  Future<void> updateProduit(Produit item) async {
    await _service.updateProduit(item);
    await loadProduits();
  }

  Future<void> deleteProduit(int id) async {
    await _service.deleteProduit(id);
    await loadProduits();
  }
}
