import '../models/commande.dart';
import '../services/commande_service.dart';
import 'liste_provider.dart';

class CommandeProvider extends ListeProvider<Commande> {
  CommandeProvider(this._service);
  final CommandeService _service;

  Future<void> loadCommandes() => load(_service.fetchCommandes);

  Future<void> addCommande(int clientId, List<int> produitIds) async {
    await _service.createCommande(clientId, produitIds);
    await loadCommandes();
  }
}
