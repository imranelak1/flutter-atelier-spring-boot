import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'common.dart';
import '../models/client.dart';
import '../providers/client_provider.dart';

class ClientFormScreen extends StatelessWidget {
  const ClientFormScreen({super.key, this.client});
  final Client? client;

  @override
  Widget build(BuildContext context) {
    final c = client;
    final clients = context.read<ClientProvider>();
    late String nom;
    late String email;
    late String telephone;
    return Fiche(
      titre: c == null ? 'Ajouter un client' : 'Modifier le client',
      champs: [
        TextFormField(
          initialValue: c?.nom,
          maxLength: 100,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'Nom du client',
            counterText: '',
          ),
          validator: nomRequis,
          onSaved: (v) => nom = v!.trim(),
        ),
        TextFormField(
          initialValue: c?.email,
          maxLength: 200,
          textInputAction: TextInputAction.next,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Adresse e-mail',
            counterText: '',
          ),
          validator: (v) =>
              RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v?.trim() ?? '')
              ? null
              : 'Adresse e-mail invalide',
          onSaved: (v) => email = v!.trim(),
        ),
        TextFormField(
          initialValue: c?.telephone,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: 'Téléphone'),
          validator: (v) =>
              RegExp(r'^\+?[0-9 ()-]{6,24}$').hasMatch(v?.trim() ?? '') &&
                  (v ?? '').replaceAll(RegExp(r'\D'), '').length >= 6
              ? null
              : 'Téléphone invalide',
          onSaved: (v) => telephone = v!.trim(),
        ),
      ],
      save: () async {
        final item = Client(
          id: c?.id,
          nom: nom,
          email: email,
          telephone: telephone,
        );
        if (c == null) {
          await clients.addClient(item);
        } else {
          await clients.updateClient(item);
        }
      },
    );
  }
}
