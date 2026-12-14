import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:produits_app/models/categorie.dart';
import 'package:produits_app/models/produit.dart';
import 'package:produits_app/services/api.dart';
import 'package:produits_app/services/produit_service.dart';

void main() {
  test(
    'Une catégorie référencée est envoyée par son identifiant seul',
    () async {
      const item = Produit(
        id: 5,
        nom: 'Écran',
        prix: 599.9,
        quantite: 7,
        categorie: Categorie(id: 3, nom: 'Électronique'),
      );
      final service = ProduitService(
        Api(
          MockClient((request) async {
            expect(request.method, 'PUT');
            expect(request.url.path, '/api/produits/5');
            expect(jsonDecode(request.body)['categorie'], {'id': 3});
            return http.Response.bytes(
              utf8.encode(
                jsonEncode({
                  'id': 5,
                  ...item.toJson(),
                  'categorie': {'id': 3, 'nom': 'Électronique'},
                }),
              ),
              200,
            );
          }),
        ),
      );
      final updated = await service.updateProduit(item);
      expect(updated.nom, 'Écran');
      expect(updated.categorie!.nom, 'Électronique');
    },
  );

  test('Le filtre par catégorie passe par le serveur', () async {
    final service = ProduitService(
      Api(
        MockClient((request) async {
          expect(request.url.path, '/api/produits/categorie/42');
          return http.Response('[]', 200);
        }),
      ),
    );
    expect(await service.fetchByCategorie(42), isEmpty);
  });

  test('Un refus de suppression remonte le message du serveur', () async {
    final api = Api(
      MockClient(
        (request) async => http.Response.bytes(
          utf8.encode('{"message":"Élément utilisé."}'),
          409,
        ),
      ),
    );
    await expectLater(
      ProduitService(api).deleteProduit(1),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          'Élément utilisé.',
        ),
      ),
    );
  });
}
