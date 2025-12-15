# Lab 5 – Agrégation et analyse de données

## 📋 Objectif

Apprendre à synthétiser et analyser des données via les **fonctions d'agrégation**, les clauses **GROUP BY** et **HAVING**, et à combiner ces mécanismes avec des **jointures** et des **sous-requêtes** pour produire des rapports exploitables.

---

## 🔧 Prérequis

- Avoir exécuté les Labs 1 à 4
- La base `bibliotheque` doit être en place avec les tables :
  - `auteur` (id, nom)
  - `ouvrage` (id, titre, disponible, auteur_id)
  - `abonne` (id, nom, email)
  - `emprunt` (ouvrage_id, abonne_id, date_debut, date_fin)
- Accès à la CLI MySQL ou un outil équivalent

---

## 🚀 Exécution du lab

### Étape 1 : Connexion à MySQL

```bash
mysql -u root -p
```

Entrez votre mot de passe lorsque demandé.

### Étape 2 : Sélection de la base

```sql
USE bibliotheque;
```

### Étape 3 : Exécution du script complet

Vous pouvez exécuter toutes les requêtes du lab en une seule fois avec la commande suivante :

```bash
mysql -u root -p bibliotheque < lab5_aggregation.sql
```

Ou depuis la CLI MySQL :

```sql
SOURCE lab5_aggregation.sql;
```

### Étape 4 : Exportation des résultats

Pour sauvegarder tous les résultats dans un fichier texte :

```bash
mysql -u root -p bibliotheque < lab5_aggregation.sql > resultats_lab5.txt
```

---

## 📊 Structure du lab

Le script `lab5_aggregation.sql` est organisé en plusieurs sections :

### **Étape 2 : Fonctions d'agrégation de base**
- Comptage total d'abonnés
- Calcul de moyennes
- Statistiques globales

### **Étape 3 : Regroupement avec GROUP BY**
- Nombre d'emprunts par abonné
- Nombre d'ouvrages par auteur

### **Étape 4 : Filtrage des groupes avec HAVING**
- Abonnés avec au moins 3 emprunts
- Auteurs avec plus de 5 ouvrages

### **Étape 5 : Jointures et agrégats combinés**
- Nom des abonnés avec leur nombre d'emprunts
- Statistiques d'emprunts par auteur

### **Étape 6 : Analyses complexes**
- Calcul de pourcentages
- Identification des utilisateurs les plus actifs

### **Étape 7 : CTE (Common Table Expressions)**
- Requêtes avancées avec sous-requêtes nommées
- Calculs de moyennes complexes

### **Étape 8 : Optimisation**
- Création d'index pour améliorer les performances
- Analyse des requêtes avec EXPLAIN

### **Étape 9 : Exercices pratiques**
- Analyse par jour de la semaine
- Statistiques mensuelles pour 2025
- Identification des ouvrages non empruntés

### **Requêtes bonus**
- Statistiques globales de la bibliothèque
- Top 5 des ouvrages les plus empruntés
- Taux de retour des emprunts
- Durée moyenne d'emprunt
- Identification des abonnés inactifs

---

## 📈 Intérêt des agrégations pour le reporting

### **COUNT - Comptage**
Le comptage permet de quantifier rapidement des volumes : nombre d'abonnés, d'emprunts, d'ouvrages disponibles. C'est la base de tout tableau de bord pour suivre l'activité de la bibliothèque et identifier les tendances de fréquentation.

### **AVG - Moyenne**
Les moyennes révèlent des comportements types : nombre moyen d'emprunts par abonné, durée moyenne de prêt. Ces indicateurs aident à dimensionner les ressources (personnel, nombre d'exemplaires) et à détecter les anomalies (durées de prêt trop longues).

### **GROUP BY - Regroupement**
Le regroupement transforme des données brutes en informations exploitables par catégorie (par auteur, par abonné, par mois). Il permet de comparer les performances entre différents segments et d'identifier les meilleures pratiques ou les points d'amélioration.

### **HAVING - Filtrage des groupes**
HAVING affine l'analyse en ne conservant que les groupes significatifs (lecteurs assidus, auteurs prolifiques). Cela aide à cibler les actions marketing, à récompenser les meilleurs lecteurs ou à identifier les ouvrages à promouvoir.

### **Jointures + Agrégats**
La combinaison de jointures et d'agrégats enrichit les rapports avec des noms lisibles plutôt que des identifiants techniques. Les tableaux de bord deviennent plus compréhensibles pour les décideurs non-techniques (direction, élus).

### **Pourcentages et ratios**
Les indicateurs relatifs (taux d'emprunt, pourcentage de retours en retard) permettent de comparer des périodes ou des établissements de tailles différentes. Ils facilitent le pilotage et l'évaluation des politiques mises en place.

### **Analyses temporelles**
Les regroupements par jour, semaine ou mois identifient les pics d'activité et optimisent les horaires d'ouverture, la planification du personnel et les campagnes de communication ciblées.

### **CTE et sous-requêtes**
Les requêtes complexes organisent la logique métier en étapes claires et réutilisables. Elles simplifient la maintenance des rapports et permettent de créer des indicateurs composites sophistiqués sans dupliquer le code.

---

## 📦 Livrables

### 1. Script SQL
**Fichier** : `lab5_aggregation.sql`

Contient toutes les requêtes d'agrégation et de groupement organisées par étapes.

### 2. Résultats exportés
**Fichier** : `resultats_lab5.txt`

Exportez les résultats avec la commande suivante :

```bash
mysql -u root -p bibliotheque < lab5_aggregation.sql > resultats_lab5.txt
```

Ce fichier contiendra tous les tableaux de résultats générés par les requêtes.


