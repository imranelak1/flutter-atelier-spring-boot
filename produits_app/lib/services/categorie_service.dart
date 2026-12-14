import '../models/categorie.dart';
import 'api.dart';

class CategorieService {
  const CategorieService(this.api);
  final Api api;

  Future<List<Categorie>> fetchCategories() async {
    final list = await api.request('GET', 'categories') as List;
    return list.map((x) => Categorie.fromJson(x)).toList();
  }

  Future<Categorie> getCategorie(int id) async =>
      Categorie.fromJson(await api.request('GET', 'categories/$id'));

  Future<Categorie> addCategorie(Categorie item) async => Categorie.fromJson(
    await api.request('POST', 'categories', item.toJson()),
  );

  Future<Categorie> updateCategorie(Categorie item) async => Categorie.fromJson(
    await api.request('PUT', 'categories/${item.id!}', item.toJson()),
  );

  Future<void> deleteCategorie(int id) async {
    await api.request('DELETE', 'categories/$id');
  }
}
