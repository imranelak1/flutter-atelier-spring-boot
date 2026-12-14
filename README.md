# Comptoir | Atelier Flutter et Spring Boot

Comptoir relie une application Flutter à une API REST pour gérer les produits, leurs catégories et les clients d’une boutique. Après chaque modification, l’écran relit les données du serveur. Un quatrième écran permet de créer une commande pour un client et de consulter les commandes enregistrées.

<p>
  <img src="docs/produits.png" width="180" alt="Stock et filtre par catégorie">
  <img src="docs/modification.png" width="180" alt="Modification du clavier">
  <img src="docs/categories.png" width="180" alt="Classement en trois catégories">
  <img src="docs/commande.png" width="180" alt="Commande de deux articles">
</p>

Ces captures montrent le rendu des widgets Flutter avec des données de démonstration. La [liste des clients](docs/clients.png) complète ce parcours.

## Lancer le projet

Utiliser un JDK 17 ou 21, Maven 3.9 ou ultérieur et Flutter 3.50 avec Dart 3.14. Le projet contient les cibles Android, iOS et Web. Le lancement dans Chrome permet d’essayer le parcours sans émulateur.

Dans un premier terminal à la racine du dépôt, compiler le serveur et le démarrer avec les commandes suivantes.

```sh
cd backend
mvn package
java -jar target/gestion-1.0.0.jar
```

L’API répond sur [localhost, port 8080](http://localhost:8080/api/produits). Au premier lancement, la liste des produits est vide. La base H2 en mémoire est réinitialisée à chaque arrêt du serveur.

Dans un second terminal, lancer le client Flutter depuis la racine du dépôt.

```sh
cd produits_app
flutter pub get
flutter run -d chrome
```

| Cible | Adresse de l’API |
| --- | --- |
| Chrome ou simulateur iOS | `http://localhost:8080/api` |
| Émulateur Android standard | `http://10.0.2.2:8080/api` |
| Téléphone de test | Adresse de la machine qui exécute Spring Boot, sur le même réseau |

L’application choisit l’adresse de l’émulateur Android automatiquement. Pour utiliser un appareil physique, sélectionner son identifiant avec `flutter devices` puis remplacer l’adresse d’exemple par celle de l’ordinateur.

```sh
flutter run --dart-define=API_URL=http://192.168.1.20:8080/api
```

Le serveur est prévu pour un atelier local. La console H2 est accessible à [cette adresse](http://localhost:8080/h2-console) avec le pilote H2, l’URL JDBC `jdbc:h2:mem:produitsdb`, l’utilisateur `sa` et un mot de passe vide. Seule la variante Android de débogage autorise le HTTP en clair. Pour une version distribuée, utiliser une API HTTPS sécurisée et désactiver la console H2.

## Démonstration

1. Dans **Catégories**, ajouter « Informatique », avec la description « Matériel et accessoires ».
2. Dans **Produits**, ajouter « Clavier » à 250 DH avec 10 unités et sélectionner cette catégorie. Le stock visible vaut 2 500 DH.
3. Sélectionner la catégorie dans le filtre. Toucher la ligne du clavier, changer le prix à 220 DH et le stock à 8. La valeur passe à 1 760 DH. Vérifier que les champs refusent les montants négatifs et les stocks fractionnaires.
4. Utiliser la corbeille puis **Annuler** pour conserver le produit. Un glissement vers le bas ou le bouton d’actualisation recharge la liste.
5. Dans **Clients**, ajouter une fiche avec un nom, une adresse électronique et un téléphone.
6. Ouvrir **Commandes** depuis l’icône de reçu en haut à droite. Choisir le client, cocher le clavier, puis enregistrer. Le serveur date la commande et renvoie les objets liés.
7. Essayer de supprimer la catégorie encore utilisée. L’API répond avec le statut 409 et l’application affiche le motif du refus.

Le défi « Commande » enregistre un ensemble de produits distincts. Cette association ne réserve aucune quantité et ne modifie pas le stock. Le modèle conserve les liens vers les fiches courantes des produits et des clients.

## Architecture

| Couche | Responsabilité |
| --- | --- |
| [Écrans](produits_app/lib/screens) | Formulaires, trois onglets, filtre, confirmation et messages |
| [Providers](produits_app/lib/providers) | Chargement, état d’erreur, mise à jour des listes et notification des widgets |
| [Services](produits_app/lib/services) | Requêtes avec `http`, délai maximal de 10 secondes et décodage UTF-8 |
| [Modèles](produits_app/lib/models) | Conversion entre les objets Dart et le JSON |
| [API Spring Boot](backend/src/main/java/ma/atelier/gestion) | Contrôleurs REST, validation des champs, résolution des relations et accès à H2 avec Spring Data JPA |

`MultiProvider` publie les modèles d’état dans [main.dart](produits_app/lib/main.dart). Un écran observe son provider avec `context.watch` et lui confie chaque action. Le service est le seul composant Flutter qui dialogue avec le serveur. Lors de deux changements de filtre rapprochés, le provider ignore la réponse la plus ancienne si elle arrive en dernier.

Côté serveur, les trois contrôleurs héritent des cinq opérations de [CrudController](backend/src/main/java/ma/atelier/gestion/controller/CrudController.java). Le contrôleur de produits charge la catégorie depuis son identifiant avant l’enregistrement. Envoyer une catégorie inconnue renvoie une erreur 404. Le montant est conservé en `BigDecimal` et le formulaire accepte le point ou la virgule.

## Contrat REST

Toutes les routes commencent par `/api`. Les ressources `produits`, `categories` et `clients` acceptent les cinq opérations suivantes.

| Méthode | Route | Succès |
| --- | --- | --- |
| GET | `/{ressource}` | 200 et liste JSON |
| GET | `/{ressource}/{id}` | 200 et objet JSON |
| POST | `/{ressource}` | 200 et objet créé avec son identifiant |
| PUT | `/{ressource}/{id}` | 200 et objet modifié |
| DELETE | `/{ressource}/{id}` | 204 sans corps |

Les statuts 400, 404 et 409 signalent respectivement une saisie invalide, une référence absente et un conflit de dépendances.

| Requête complémentaire | Résultat |
| --- | --- |
| `GET /api/produits/categorie/{id}` | Produits de la catégorie choisie |
| `POST /api/commandes` | Commande créée à partir de `{"clientId":1,"produitIds":[2,3]}` |
| `GET /api/commandes` | Commandes avec date, client et produits |

Une catégorie est facultative lors de la création d’un produit. Si elle existe, le client envoie seulement son identifiant.

```json
{
  "nom": "Clavier",
  "prix": 250,
  "quantite": 10,
  "categorie": { "id": 1 }
}
```

## Vérifications

Les [dix captures de l’exécution Postman avec Newman](postman/README.md) montrent les requêtes, les statuts HTTP et les réponses des parties A et A.5. Les 19 assertions ont réussi. Le [rapport HTML](postman/rapport.html) peut être téléchargé puis ouvert dans un navigateur pour examiner les détails.

Importer la [collection Postman](postman/Atelier.postman_collection.json) puis lancer ses deux dossiers dans l’ordre. Le dossier A crée, liste, consulte, modifie et supprime un produit. Le dossier A.5 crée une catégorie, y associe un produit, filtre la liste, crée une cliente et consulte les clients. Les scripts récupèrent les identifiants renvoyés par le serveur et vérifient les réponses. Cette séquence laisse un produit, une catégorie et une cliente de démonstration dans une base initialement vide.

Les commandes de test s’exécutent depuis la racine du dépôt.

```sh
(cd backend && mvn test)
(cd produits_app && flutter pub get && flutter analyze && flutter test)
```

Les tests du serveur utilisent MockMvc et H2. Ceux de Flutter utilisent un client HTTP simulé pour couvrir la navigation, les formulaires, la sérialisation, le filtrage, les commandes et le retour après une erreur réseau.

## Sources et outils

Le sujet de l’atelier FlutterG2 et les squelettes de code fournis par Pr. Hanae Sbai ont servi de base. Les dépendances sont recensées dans [pubspec.yaml](produits_app/pubspec.yaml) et [pom.xml](backend/pom.xml). OpenAI Codex a assisté la rédaction du code, des tests et de la documentation.
