import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:produits_app/main.dart';

void main() {
  late List<Map<String, dynamic>> produits;
  late List<Map<String, dynamic>> categories;
  late List<Map<String, dynamic>> clients;
  late List<Map<String, dynamic>> commandes;
  late MockClient api;
  bool offline = false;

  setUp(() {
    offline = false;
    categories = [
      {'id': 1, 'nom': 'Informatique', 'description': 'Matériel'},
    ];
    clients = [
      {
        'id': 1,
        'nom': 'Sara Alami',
        'email': 'sara@mail.com',
        'telephone': '0612345678',
      },
    ];
    produits = [
      {
        'id': 1,
        'nom': 'Clavier',
        'prix': 250,
        'quantite': 10,
        'categorie': categories.first,
      },
    ];
    commandes = [];
    api = MockClient((request) async {
      if (offline) throw http.ClientException('Indisponible');
      final path = request.url.pathSegments;
      final items = switch (path[1]) {
        'produits' => produits,
        'categories' => categories,
        'clients' => clients,
        'commandes' => commandes,
        _ => throw StateError(request.url.path),
      };
      final id = path.length > 2 ? int.tryParse(path.last) : null;
      http.Response response(Object body) =>
          http.Response.bytes(utf8.encode(jsonEncode(body)), 200);
      switch (request.method) {
        case 'GET':
          if (path.length == 4 && path[2] == 'categorie') {
            return response(
              items.where((e) => e['categorie']?['id'] == id).toList(),
            );
          }
          return response(items);
        case 'DELETE':
          items.removeWhere((e) => e['id'] == id);
          return http.Response('', 204);
        case 'POST':
        case 'PUT':
          final data = jsonDecode(request.body) as Map<String, dynamic>;
          data['id'] = id ?? items.length + 1;
          if (data['categorie'] != null) {
            data['categorie'] = categories.firstWhere(
              (e) => e['id'] == data['categorie']['id'],
            );
          }
          if (path[1] == 'commandes') {
            data['date'] = '2026-12-14T11:15:00Z';
            data['produits'] = produits
                .where((p) => data['produitIds'].contains(p['id']))
                .toList();
            data['client'] = clients.firstWhere(
              (c) => c['id'] == data['clientId'],
            );
          }
          if (id != null) items.removeWhere((e) => e['id'] == id);
          items.add(data);
          return response(data);
        default:
          return http.Response('Méthode incorrecte', 405);
      }
    });
  });

  Future<void> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MyApp(client: api));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    final text = find.text(label);
    await tester.ensureVisible(text.last);
    await tester.tap(text.last);
    await tester.pumpAndSettle();
  }

  testWidgets('Navigation dans les trois onglets', (tester) async {
    await start(tester);
    expect(find.text('Clavier'), findsOneWidget);
    expect(find.text('2500.00 DH'), findsOneWidget);
    await tap(tester, 'Catégories');
    expect(find.text('Matériel'), findsOneWidget);
    await tap(tester, 'Clients');
    expect(find.text('Sara Alami'), findsOneWidget);
  });

  testWidgets('Formulaire produit, filtre, modification puis suppression', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, 'Ajouter');
    await tap(tester, 'Enregistrer');
    expect(find.text('Nom requis'), findsOneWidget);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Écran');
    await tester.enterText(fields.at(1), '1590,90');
    await tester.enterText(fields.at(2), '2');
    await tap(tester, 'Sans catégorie');
    await tap(tester, 'Informatique');
    await tap(tester, 'Enregistrer');
    expect(produits.last['prix'], 1590.90);
    expect(produits.last['categorie']['nom'], 'Informatique');
    await tap(tester, 'Informatique');
    await tap(tester, 'Écran');
    await tester.enterText(fields.at(2), '5');
    await tap(tester, 'Enregistrer');
    expect(produits.last['quantite'], 5);
    await tester.tap(find.byTooltip('Supprimer Écran'));
    await tester.pumpAndSettle();
    await tap(tester, 'Annuler');
    expect(produits, hasLength(2));
    await tester.tap(find.byTooltip('Supprimer Écran'));
    await tester.pumpAndSettle();
    await tap(tester, 'Supprimer');
    expect(produits, hasLength(1));
  });

  testWidgets('Commande et consultation', (tester) async {
    await start(tester);
    await tester.tap(find.byTooltip('Commandes'));
    await tester.pumpAndSettle();
    await tap(tester, 'Nouvelle commande');
    await tap(tester, 'Enregistrer');
    expect(find.text('Choisissez un client'), findsOneWidget);
    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tap(tester, 'Sara Alami');
    await tap(tester, 'Clavier');
    await tap(tester, 'Enregistrer');
    expect(commandes.single['produitIds'], [1]);
    expect(find.textContaining('Sara Alami'), findsOneWidget);
  });

  testWidgets('Échec réseau puis relance', (tester) async {
    offline = true;
    await start(tester);
    expect(find.textContaining('Serveur inaccessible'), findsOneWidget);
    offline = false;
    await tap(tester, 'Réessayer');
    expect(find.text('Clavier'), findsOneWidget);
  });
}
