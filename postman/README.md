# Collection Postman · résultats de l’atelier

Les dix requêtes ont été exécutées sur le serveur Spring Boot local avec Newman, le moteur en ligne de commande de Postman. Les 19 assertions ont réussi. Chaque image reproduit la sortie détaillée du terminal pour une requête. Les échanges complets figurent dans le [journal texte](execution.txt) et dans le [rapport HTML à télécharger](rapport.html).

Pour reproduire la séquence sur une base H2 vide, démarrer le serveur sur le port 8080 puis exécuter la commande depuis la racine du dépôt. La variable `baseUrl` permet de choisir un autre port, ici 18392 pendant les tests.

```sh
npx newman run postman/Atelier.postman_collection.json --verbose
```

## 01 · Créer le produit

![01 · Créer le produit](captures/01.png)

## 02 · Lister les produits

![02 · Lister les produits](captures/02.png)

## 03 · Lire le produit

![03 · Lire le produit](captures/03.png)

## 04 · Modifier le produit

![04 · Modifier le produit](captures/04.png)

## 05 · Supprimer le produit

![05 · Supprimer le produit](captures/05.png)

## 06 · Créer la catégorie

![06 · Créer la catégorie](captures/06.png)

## 07 · Associer un produit à la catégorie

![07 · Associer un produit à la catégorie](captures/07.png)

## 08 · Filtrer les produits par catégorie

![08 · Filtrer les produits par catégorie](captures/08.png)

## 09 · Créer la cliente

![09 · Créer la cliente](captures/09.png)

## 10 · Lister les clients

![10 · Lister les clients](captures/10.png)
