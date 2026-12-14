import '../models/client.dart';
import '../services/client_service.dart';
import 'liste_provider.dart';

class ClientProvider extends ListeProvider<Client> {
  ClientProvider(this._service);
  final ClientService _service;
  List<Client> get clients => items;
  Future<void> loadClients() => load(_service.fetchClients);

  Future<void> addClient(Client item) async {
    await _service.addClient(item);
    await loadClients();
  }

  Future<void> updateClient(Client item) async {
    await _service.updateClient(item);
    await loadClients();
  }

  Future<void> deleteClient(int id) async {
    await _service.deleteClient(id);
    await loadClients();
  }
}
