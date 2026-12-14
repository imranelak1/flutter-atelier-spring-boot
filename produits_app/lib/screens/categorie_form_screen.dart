import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'common.dart';
import '../models/categorie.dart';
import '../providers/categorie_provider.dart';
import '../providers/produit_provider.dart';

class CategorieFormScreen extends StatelessWidget {
  const CategorieFormScreen({super.key, this.categorie});
  final Categorie? categorie;

  @override
  Widget build(BuildContext context) {
    final c = categorie;
    final categories = context.read<CategorieProvider>();
    final produits = context.read<ProduitProvider>();
    late String nom;
    late String description;
    return Fiche(
      titre: c == null ? 'Ajouter une catégorie' : 'Modifier la catégorie',
      champs: [
        TextFormField(
          initialValue: c?.nom,
          maxLength: 100,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'Nom de la catégorie',
            counterText: '',
          ),
          validator: nomRequis,
          onSaved: (v) => nom = v!.trim(),
        ),
        TextFormField(
          initialValue: c?.description,
          maxLength: 255,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Description',
            alignLabelWithHint: true,
          ),
          onSaved: (v) => description = v!.trim(),
        ),
      ],
      save: () async {
        final item = Categorie(id: c?.id, nom: nom, description: description);
        if (c == null) {
          await categories.addCategorie(item);
        } else {
          await categories.updateCategorie(item);
          await produits.loadProduits();
        }
      },
    );
  }
}
