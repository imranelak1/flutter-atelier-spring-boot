import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/commande.dart';
import '../providers/commande_provider.dart';
import '../providers/client_provider.dart';
import '../providers/produit_provider.dart';
import 'common.dart';

class CommandeScreen extends StatefulWidget {
  const CommandeScreen({super.key});
  @override
  State<CommandeScreen> createState() => _CommandeScreenState();
}

class _CommandeScreenState extends State<CommandeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<CommandeProvider>().loadCommandes();
    });
  }

  Future<void> nouvelle() async {
    final clients = context.read<ClientProvider>();
    final produits = context.read<ProduitProvider>();
    await Future.wait([
      clients.loadClients(),
      produits.filterByCategorie(null),
    ]);
    if (!mounted) return;
    if (clients.error != null || produits.error != null) {
      informer(context, clients.error ?? produits.error!);
    } else if (clients.items.isEmpty || produits.items.isEmpty) {
      informer(
        context,
        'Ajoutez au moins un produit et un client au préalable.',
      );
    } else {
      await ouvrirFormulaire(context, const _SaisieCommande());
    }
  }

  @override
  Widget build(BuildContext context) {
    final commandes = context.watch<CommandeProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Comptoir')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Liste<Commande>(
              titre: 'Commandes',
              vide: 'Les nouvelles commandes apparaîtront ici.',
              provider: commandes,
              rafraichir: commandes.loadCommandes,
              ajouter: nouvelle,
              bouton: 'Nouvelle commande',
              ligne: (c) => Ligne(
                nom: 'N°${c.id}  ·  ${c.client.nom}',
                detail:
                    '${c.date.toLocal().toString().substring(0, 16)}\n${c.produits.map((p) => p.nom).join(', ')}',
                icone: Icons.receipt_long_outlined,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SaisieCommande extends StatefulWidget {
  const _SaisieCommande();
  @override
  State<_SaisieCommande> createState() => _SaisieCommandeState();
}

class _SaisieCommandeState extends State<_SaisieCommande> {
  int? clientId;
  final ids = <int>{};
  @override
  Widget build(BuildContext context) {
    final clients = context.watch<ClientProvider>().clients;
    final produits = context.watch<ProduitProvider>().produits;
    return Fiche(
      titre: 'Nouvelle commande',
      champs: [
        DropdownButtonFormField<int>(
          decoration: const InputDecoration(labelText: 'Client'),
          isExpanded: true,
          initialValue: clientId,
          items: [
            for (final c in clients)
              DropdownMenuItem(value: c.id, child: Text(c.nom)),
          ],
          onChanged: (v) => clientId = v,
          validator: (v) => v == null ? 'Choisissez un client' : null,
        ),
        FormField<Set<int>>(
          validator: (_) =>
              ids.isEmpty ? 'Sélectionnez au moins un produit' : null,
          builder: (field) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Produits', style: Theme.of(context).textTheme.titleMedium),
              if (field.hasError)
                Text(
                  field.errorText!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              for (final p in produits)
                CheckboxListTile(
                  title: Text(p.nom),
                  subtitle: Text('${p.prix.toStringAsFixed(2)} DH'),
                  value: ids.contains(p.id),
                  onChanged: (checked) {
                    if (checked == true) {
                      ids.add(p.id!);
                    } else {
                      ids.remove(p.id);
                    }
                    field.didChange(ids);
                  },
                ),
            ],
          ),
        ),
      ],
      save: () =>
          context.read<CommandeProvider>().addCommande(clientId!, ids.toList()),
    );
  }
}
