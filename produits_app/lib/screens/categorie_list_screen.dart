import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'common.dart';
import '../models/categorie.dart';
import '../providers/categorie_provider.dart';
import '../providers/produit_provider.dart';
import 'categorie_form_screen.dart';

class CategorieListScreen extends StatelessWidget {
  const CategorieListScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final categories = context.watch<CategorieProvider>();
    final produits = context.read<ProduitProvider>();
    return Liste<Categorie>(
      titre: 'Catégories',
      vide: 'Créez une catégorie pour regrouper vos produits.',
      provider: categories,
      rafraichir: categories.loadCategories,
      ajouter: () => ouvrirFormulaire(context, const CategorieFormScreen()),
      ligne: (c) => Ligne(
        nom: c.nom,
        detail: c.description.isEmpty ? 'Sans description' : c.description,
        icone: Icons.category_outlined,
        onTap: () =>
            ouvrirFormulaire(context, CategorieFormScreen(categorie: c)),
        onDelete: () => supprimer(context, c.nom, () async {
          await categories.deleteCategorie(c.id!);
          if (produits.categorieId == c.id) {
            await produits.filterByCategorie(null);
          }
        }),
      ),
    );
  }
}
