-- Script de test pour identifier la meilleure méthode de correction d'encodage
-- Ce script teste différentes méthodes sur un échantillon de données

-- Afficher quelques exemples de données mal encodées
SELECT 
    'Exemples de données mal encodées' as info,
    nomuse,
    prenomuse
FROM sen_ameli
WHERE nomuse ~ 'ï¿½' OR prenomuse ~ 'ï¿½'
LIMIT 5;

-- Tester différentes méthodes de correction sur un échantillon
-- Méthode 1: Conversion LATIN1 -> UTF8
SELECT 
    'Méthode 1: LATIN1->UTF8' as method,
    nomuse as original,
    convert_from(convert_to(nomuse, 'LATIN1'), 'UTF8') as corrected
FROM sen_ameli
WHERE nomuse ~ 'ï¿½'
LIMIT 3;

-- Méthode 2: Remplacement direct des séquences mal encodées
-- Cette méthode remplace les séquences connues
SELECT 
    'Méthode 2: Remplacement direct' as method,
    nomuse as original,
    REPLACE(REPLACE(REPLACE(nomuse, 'ï¿½', 'é'), 'ï¿½', 'è'), 'ï¿½', 'à') as corrected
FROM sen_ameli
WHERE nomuse ~ 'ï¿½'
LIMIT 3;

-- Note: La méthode exacte dépend de comment les données ont été mal encodées
-- Il peut être nécessaire d'essayer plusieurs approches
