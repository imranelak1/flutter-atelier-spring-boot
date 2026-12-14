import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'common.dart';
import '../models/client.dart';
import '../providers/client_provider.dart';
import 'client_form_screen.dart';

class ClientListScreen extends StatelessWidget {
  const ClientListScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final clients = context.watch<ClientProvider>();
    return Liste<Client>(
      titre: 'Clients',
      vide: 'Ajoutez un client pour préparer une commande.',
      provider: clients,
      rafraichir: clients.loadClients,
      ajouter: () => ouvrirFormulaire(context, const ClientFormScreen()),
      ligne: (c) => Ligne(
        nom: c.nom,
        detail: '${c.email}\n${c.telephone}',
        icone: Icons.person_outline,
        onTap: () => ouvrirFormulaire(context, ClientFormScreen(client: c)),
        onDelete: () =>
            supprimer(context, c.nom, () => clients.deleteClient(c.id!)),
      ),
    );
  }
}
