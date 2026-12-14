import '../models/categorie.dart';
import '../services/categorie_service.dart';
import 'liste_provider.dart';

class CategorieProvider extends ListeProvider<Categorie> {
  CategorieProvider(this._service);
  final CategorieService _service;
  List<Categorie> get categories => items;
  Future<void> loadCategories() => load(_service.fetchCategories);

  Future<void> addCategorie(Categorie item) async {
    await _service.addCategorie(item);
    await loadCategories();
  }

  Future<void> updateCategorie(Categorie item) async {
    await _service.updateCategorie(item);
    await loadCategories();
  }

  Future<void> deleteCategorie(int id) async {
    await _service.deleteCategorie(id);
    await loadCategories();
  }
}
