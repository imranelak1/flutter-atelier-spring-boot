import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'common.dart';
import '../models/produit.dart';
import '../providers/categorie_provider.dart';
import '../providers/produit_provider.dart';
import 'produit_form_screen.dart';

class ProduitListScreen extends StatelessWidget {
  const ProduitListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final produits = context.watch<ProduitProvider>();
    final categories = context.watch<CategorieProvider>();
    final total = produits.produits.fold<int>(0, (sum, p) => sum + p.quantite);
    final valeurCentimes = produits.produits.fold<int>(
      0,
      (sum, p) => sum + (p.prix * 100).round() * p.quantite,
    );
    return Liste<Produit>(
      titre: 'Produits',
      vide: produits.categorieId == null
          ? 'Ajoutez votre premier produit.'
          : 'Aucun produit dans cette catégorie.',
      provider: produits,
      rafraichir: () async {
        await categories.loadCategories();
        if (!categories.categories.any((c) => c.id == produits.categorieId)) {
          await produits.filterByCategorie(null);
        } else {
          await produits.loadProduits();
        }
      },
      ajouter: () => ouvrirFormulaire(context, const ProduitFormScreen()),
      entete: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!produits.isLoading &&
              produits.error == null &&
              produits.items.isNotEmpty)
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
              margin: const EdgeInsets.only(bottom: 14),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 20,
                runSpacing: 12,
                children: [
                  _Indicateur(titre: 'Unités en stock', valeur: '$total'),
                  _Indicateur(
                    titre: 'Valeur du stock',
                    valeur: '${(valeurCentimes / 100).toStringAsFixed(2)} DH',
                  ),
                ],
              ),
            ),
          if (categories.error != null)
            TextButton.icon(
              onPressed: categories.loadCategories,
              icon: const Icon(Icons.sync),
              label: const Text('Recharger les catégories'),
            ),
          if (categories.categories.isNotEmpty)
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  ChoiceChip(
                    label: const Text('Toutes'),
                    selected: produits.categorieId == null,
                    onSelected: (_) => produits.filterByCategorie(null),
                  ),
                  for (final c in categories.categories)
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ChoiceChip(
                        label: Text(c.nom),
                        selected: produits.categorieId == c.id,
                        onSelected: (on) =>
                            produits.filterByCategorie(on ? c.id : null),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
      ligne: (p) => Ligne(
        nom: p.nom,
        icone: Icons.inventory_2_outlined,
        detail:
            '${p.prix.toStringAsFixed(2)} DH  ·  Stock ${p.quantite}\n${p.categorie?.nom ?? 'Sans catégorie'}',
        onTap: () => ouvrirFormulaire(context, ProduitFormScreen(produit: p)),
        onDelete: () =>
            supprimer(context, p.nom, () => produits.deleteProduit(p.id!)),
      ),
    );
  }
}

class _Indicateur extends StatelessWidget {
  const _Indicateur({required this.titre, required this.valeur});
  final String titre;
  final String valeur;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(titre, style: const TextStyle(color: Color(0xffbde7d4))),
      const SizedBox(height: 4),
      Text(
        valeur,
        style: const TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    ],
  );
}
