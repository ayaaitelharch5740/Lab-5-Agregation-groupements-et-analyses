-- ====================================================================
-- Lab 5 - Agrégation et analyse de données
-- Date : 2025-06-19
-- Base : bibliotheque
-- ====================================================================

-- ====================================================================
-- ÉTAPE 1 : CONNEXION ET SÉLECTION DE LA BASE
-- ====================================================================

USE bibliotheque;

-- ====================================================================
-- ÉTAPE 2 : DÉCOUVERTE DES FONCTIONS D'AGRÉGATION
-- ====================================================================

-- 2.1 - Compter le nombre total d'abonnés
SELECT COUNT(*) AS total_abonnes
FROM abonne;

-- 2.2 - Calculer la moyenne de prêts par abonné
SELECT AVG(nb) AS moyenne_emprunts
FROM (
  SELECT COUNT(*) AS nb
  FROM emprunt
  GROUP BY abonne_id
) AS sous;

-- 2.3 - Déterminer le prix moyen des ouvrages (si la colonne prix_unitaire existe)
-- NOTE: Cette requête est commentée car la colonne prix_unitaire n'existe pas dans la structure actuelle
-- SELECT AVG(prix_unitaire) AS prix_moyen
-- FROM ouvrage;

-- À la place, on peut compter le nombre total d'ouvrages
SELECT COUNT(*) AS total_ouvrages
FROM ouvrage;

-- ====================================================================
-- ÉTAPE 3 : UTILISATION DE GROUP BY
-- ====================================================================

-- 3.1 - Lister pour chaque abonné le nombre d'emprunts
SELECT abonne_id, COUNT(*) AS nbre
FROM emprunt
GROUP BY abonne_id;

-- 3.2 - Afficher pour chaque auteur le nombre d'ouvrages écrits
SELECT auteur_id, COUNT(*) AS total_ouvrages
FROM ouvrage
GROUP BY auteur_id;

-- ====================================================================
-- ÉTAPE 4 : FILTRER LES GROUPES AVEC HAVING
-- ====================================================================

-- 4.1 - Ne conserver que les abonnés ayant effectué au moins 3 emprunts
SELECT abonne_id, COUNT(*) AS nbre
FROM emprunt
GROUP BY abonne_id
HAVING COUNT(*) >= 3;

-- 4.2 - Afficher les auteurs avec plus de 5 ouvrages
SELECT auteur_id, COUNT(*) AS total_ouvrages
FROM ouvrage
GROUP BY auteur_id
HAVING total_ouvrages > 5;

-- ====================================================================
-- ÉTAPE 5 : JOINTURES ET AGRÉGATS COMBINÉS
-- ====================================================================

-- 5.1 - Pour chaque abonné, afficher son nom et son nombre d'emprunts
SELECT a.nom, COUNT(e.abonne_id) AS emprunts
FROM abonne a
LEFT JOIN emprunt e ON e.abonne_id = a.id
GROUP BY a.id, a.nom;

-- 5.2 - Pour chaque auteur, afficher son nom et le nombre total d'emprunts de ses ouvrages
SELECT au.nom, COUNT(e.ouvrage_id) AS total_emprunts
FROM auteur au
JOIN ouvrage o ON o.auteur_id = au.id
LEFT JOIN emprunt e ON e.ouvrage_id = o.id
GROUP BY au.id, au.nom;

-- ====================================================================
-- ÉTAPE 6 : ANALYSES PLUS COMPLEXES (RATIO, POURCENTAGE)
-- ====================================================================

-- 6.1 - Calculer le pourcentage d'ouvrages empruntés parmi tous les ouvrages
SELECT 
  ROUND(
    COUNT(CASE WHEN e.ouvrage_id IS NOT NULL THEN 1 END) * 100 
    / COUNT(DISTINCT o.id), 2
  ) AS pct_empruntes
FROM ouvrage o
LEFT JOIN emprunt e ON e.ouvrage_id = o.id;

-- 6.2 - Identifier les 3 abonnés les plus actifs
SELECT a.nom, COUNT(*) AS nbre_emprunts
FROM abonne a
JOIN emprunt e ON e.abonne_id = a.id
GROUP BY a.id, a.nom
ORDER BY nbre_emprunts DESC
LIMIT 3;

-- ====================================================================
-- ÉTAPE 7 : SOUS-REQUÊTES ET CTE POUR L'AGRÉGATION
-- ====================================================================

-- 7.1 - Avec une CTE, lister les auteurs dont la moyenne d'emprunts par ouvrage dépasse 2
WITH stats AS (
  SELECT o.auteur_id, COUNT(e.ouvrage_id) AS emprunts, COUNT(DISTINCT o.id) AS ouvrages
  FROM ouvrage o
  LEFT JOIN emprunt e ON e.ouvrage_id = o.id
  GROUP BY o.auteur_id
)
SELECT s.auteur_id, s.emprunts / s.ouvrages AS moyenne
FROM stats s
WHERE s.emprunts / s.ouvrages > 2;

-- ====================================================================
-- ÉTAPE 8 : OPTIMISATION DES AGRÉGATIONS
-- ====================================================================

-- 8.1 - Ajouter un index sur emprunt(abonne_id) si non présent
-- Vérifier d'abord si l'index existe
SHOW INDEX FROM emprunt WHERE Key_name = 'idx_abonne_id';

-- Créer l'index s'il n'existe pas
CREATE INDEX idx_abonne_id ON emprunt(abonne_id);

-- 8.2 - Utiliser EXPLAIN pour analyser le coût des requêtes de regroupement
EXPLAIN SELECT abonne_id, COUNT(*) AS nbre
FROM emprunt
GROUP BY abonne_id;

-- Analyse d'une requête avec jointure
EXPLAIN SELECT a.nom, COUNT(e.abonne_id) AS emprunts
FROM abonne a
LEFT JOIN emprunt e ON e.abonne_id = a.id
GROUP BY a.id, a.nom;

-- ====================================================================
-- ÉTAPE 9 : EXERCICES PRATIQUES
-- ====================================================================

-- 9.1 - Trouver le nombre moyen d'emprunts par jour de la semaine
SELECT 
  DAYOFWEEK(date_debut) AS jour_semaine,
  CASE DAYOFWEEK(date_debut)
    WHEN 1 THEN 'Dimanche'
    WHEN 2 THEN 'Lundi'
    WHEN 3 THEN 'Mardi'
    WHEN 4 THEN 'Mercredi'
    WHEN 5 THEN 'Jeudi'
    WHEN 6 THEN 'Vendredi'
    WHEN 7 THEN 'Samedi'
  END AS nom_jour,
  COUNT(*) AS nombre_emprunts,
  ROUND(AVG(COUNT(*)) OVER (), 2) AS moyenne_generale
FROM emprunt
GROUP BY DAYOFWEEK(date_debut)
ORDER BY jour_semaine;

-- Version simplifiée sans moyenne générale
SELECT 
  CASE DAYOFWEEK(date_debut)
    WHEN 1 THEN 'Dimanche'
    WHEN 2 THEN 'Lundi'
    WHEN 3 THEN 'Mardi'
    WHEN 4 THEN 'Mercredi'
    WHEN 5 THEN 'Jeudi'
    WHEN 6 THEN 'Vendredi'
    WHEN 7 THEN 'Samedi'
  END AS jour,
  COUNT(*) AS nb_emprunts
FROM emprunt
GROUP BY DAYOFWEEK(date_debut)
ORDER BY DAYOFWEEK(date_debut);

-- 9.2 - Afficher pour chaque mois de l'année 2025 le total d'emprunts effectués
SELECT 
  MONTH(date_debut) AS mois,
  CASE MONTH(date_debut)
    WHEN 1 THEN 'Janvier'
    WHEN 2 THEN 'Février'
    WHEN 3 THEN 'Mars'
    WHEN 4 THEN 'Avril'
    WHEN 5 THEN 'Mai'
    WHEN 6 THEN 'Juin'
    WHEN 7 THEN 'Juillet'
    WHEN 8 THEN 'Août'
    WHEN 9 THEN 'Septembre'
    WHEN 10 THEN 'Octobre'
    WHEN 11 THEN 'Novembre'
    WHEN 12 THEN 'Décembre'
  END AS nom_mois,
  COUNT(*) AS total_emprunts
FROM emprunt
WHERE YEAR(date_debut) = 2025
GROUP BY MONTH(date_debut)
ORDER BY mois;

-- 9.3 - Repérer les ouvrages jamais empruntés et compter leur nombre
-- Version 1 : Lister les ouvrages jamais empruntés
SELECT o.id, o.titre, a.nom AS auteur
FROM ouvrage o
JOIN auteur a ON o.auteur_id = a.id
LEFT JOIN emprunt e ON e.ouvrage_id = o.id
WHERE e.ouvrage_id IS NULL;

-- Version 2 : Compter uniquement le nombre d'ouvrages jamais empruntés
SELECT COUNT(*) AS ouvrages_jamais_empruntes
FROM ouvrage o
LEFT JOIN emprunt e ON e.ouvrage_id = o.id
WHERE e.ouvrage_id IS NULL;

-- ====================================================================
-- REQUÊTES BONUS POUR L'ANALYSE
-- ====================================================================

-- Statistiques globales de la bibliothèque
SELECT 
  (SELECT COUNT(*) FROM auteur) AS total_auteurs,
  (SELECT COUNT(*) FROM ouvrage) AS total_ouvrages,
  (SELECT COUNT(*) FROM abonne) AS total_abonnes,
  (SELECT COUNT(*) FROM emprunt) AS total_emprunts,
  (SELECT COUNT(*) FROM emprunt WHERE date_fin IS NULL) AS emprunts_en_cours;

-- Top 5 des ouvrages les plus empruntés
SELECT o.titre, a.nom AS auteur, COUNT(e.ouvrage_id) AS nb_emprunts
FROM ouvrage o
JOIN auteur a ON o.auteur_id = a.id
LEFT JOIN emprunt e ON e.ouvrage_id = o.id
GROUP BY o.id, o.titre, a.nom
ORDER BY nb_emprunts DESC
LIMIT 5;

-- Taux de retour des emprunts (emprunts clos vs en cours)
SELECT 
  COUNT(CASE WHEN date_fin IS NOT NULL THEN 1 END) AS emprunts_clos,
  COUNT(CASE WHEN date_fin IS NULL THEN 1 END) AS emprunts_en_cours,
  ROUND(
    COUNT(CASE WHEN date_fin IS NOT NULL THEN 1 END) * 100.0 
    / COUNT(*), 2
  ) AS taux_retour_pct
FROM emprunt;

-- Durée moyenne d'emprunt (pour les emprunts clos)
SELECT 
  ROUND(AVG(DATEDIFF(date_fin, date_debut)), 2) AS duree_moyenne_jours
FROM emprunt
WHERE date_fin IS NOT NULL;

-- Analyse mensuelle détaillée pour 2025
SELECT 
  MONTH(date_debut) AS mois,
  COUNT(*) AS nb_emprunts,
  COUNT(DISTINCT abonne_id) AS nb_abonnes_actifs,
  COUNT(DISTINCT ouvrage_id) AS nb_ouvrages_empruntes
FROM emprunt
WHERE YEAR(date_debut) = 2025
GROUP BY MONTH(date_debut)
ORDER BY mois;

-- Identifier les abonnés inactifs (aucun emprunt)
SELECT a.id, a.nom, a.email
FROM abonne a
LEFT JOIN emprunt e ON e.abonne_id = a.id
WHERE e.abonne_id IS NULL;

-- Répartition des emprunts par disponibilité des ouvrages
SELECT 
  o.disponible,
  CASE 
    WHEN o.disponible = 1 THEN 'Disponible'
    ELSE 'Indisponible'
  END AS statut,
  COUNT(e.ouvrage_id) AS nb_emprunts_total
FROM ouvrage o
LEFT JOIN emprunt e ON e.ouvrage_id = o.id
GROUP BY o.disponible;

-- ====================================================================
-- FIN DU SCRIPT
-- ====================================================================