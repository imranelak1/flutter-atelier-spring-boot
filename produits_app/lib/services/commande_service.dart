import '../models/commande.dart';
import 'api.dart';

class CommandeService {
  const CommandeService(this.api);
  final Api api;

  Future<Commande> createCommande(int clientId, List<int> produitIds) async =>
      Commande.fromJson(
        await api.request('POST', 'commandes', {
          'clientId': clientId,
          'produitIds': produitIds,
        }),
      );

  Future<List<Commande>> fetchCommandes() async {
    final list = await api.request('GET', 'commandes') as List;
    return list.map((x) => Commande.fromJson(x)).toList();
  }
}
