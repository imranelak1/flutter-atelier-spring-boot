import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'common.dart';
import '../models/categorie.dart';
import '../models/produit.dart';
import '../providers/categorie_provider.dart';
import '../providers/produit_provider.dart';

class ProduitFormScreen extends StatelessWidget {
  const ProduitFormScreen({super.key, this.produit});
  final Produit? produit;

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<CategorieProvider>();
    final produits = context.read<ProduitProvider>();
    final p = produit;
    final initial = categories.categories
        .where((c) => c.id == p?.categorie?.id)
        .firstOrNull;
    late String nom;
    late double prix;
    late int quantite;
    Categorie? categorie;

    return Fiche(
      titre: p == null ? 'Ajouter un produit' : 'Modifier le produit',
      champs: [
        TextFormField(
          initialValue: p?.nom,
          maxLength: 100,
          decoration: const InputDecoration(
            labelText: 'Nom du produit',
            counterText: '',
          ),
          textInputAction: TextInputAction.next,
          validator: nomRequis,
          onSaved: (v) => nom = v!.trim(),
        ),
        TextFormField(
          initialValue: p?.prix.toStringAsFixed(2),
          decoration: const InputDecoration(
            labelText: 'Prix',
            suffixText: 'DH',
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.next,
          validator: (v) =>
              RegExp(r'^\d{1,9}([.,]\d{1,2})?$').hasMatch(v?.trim() ?? '')
              ? null
              : 'Prix positif ou nul, deux décimales maximum',
          onSaved: (v) => prix = double.parse(v!.trim().replaceAll(',', '.')),
        ),
        TextFormField(
          initialValue: p?.quantite.toString(),
          decoration: const InputDecoration(labelText: 'Quantité'),
          keyboardType: TextInputType.number,
          validator: (v) {
            final n = int.tryParse(v?.trim() ?? '', radix: 10);
            if (n == null || n < 0 || n > 2147483647) {
              return 'Saisissez une quantité entière positive ou nulle';
            }
            return null;
          },
          onSaved: (v) => quantite = int.parse(v!.trim()),
        ),
        if (categories.error != null)
          TextButton(
            onPressed: categories.loadCategories,
            child: const Text('Recharger les catégories'),
          ),
        DropdownButtonFormField<Categorie>(
          key: ObjectKey(categories.categories),
          initialValue: initial,
          isExpanded: true,
          hint: Text(categories.isLoading ? 'Chargement…' : 'Sans catégorie'),
          decoration: const InputDecoration(labelText: 'Catégorie'),
          items: [
            const DropdownMenuItem<Categorie>(
              value: null,
              child: Text('Sans catégorie'),
            ),
            for (final c in categories.categories)
              DropdownMenuItem(value: c, child: Text(c.nom)),
          ],
          onChanged: categories.isLoading ? null : (_) {},
          validator: (_) => categories.isLoading || categories.error != null
              ? 'Chargez la liste avant de continuer'
              : null,
          onSaved: (v) => categorie = v,
        ),
      ],
      save: () async {
        final item = Produit(
          id: p?.id,
          nom: nom,
          prix: prix,
          quantite: quantite,
          categorie: categorie,
        );
        if (p == null) {
          await produits.addProduit(item);
        } else {
          await produits.updateProduit(item);
        }
      },
    );
  }
}
