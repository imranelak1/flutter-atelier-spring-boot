import '../models/client.dart';
import 'api.dart';

class ClientService {
  const ClientService(this.api);
  final Api api;

  Future<List<Client>> fetchClients() async {
    final list = await api.request('GET', 'clients') as List;
    return list.map((x) => Client.fromJson(x)).toList();
  }

  Future<Client> getClient(int id) async =>
      Client.fromJson(await api.request('GET', 'clients/$id'));

  Future<Client> addClient(Client item) async =>
      Client.fromJson(await api.request('POST', 'clients', item.toJson()));

  Future<Client> updateClient(Client item) async => Client.fromJson(
    await api.request('PUT', 'clients/${item.id!}', item.toJson()),
  );

  Future<void> deleteClient(int id) async {
    await api.request('DELETE', 'clients/$id');
  }
}
