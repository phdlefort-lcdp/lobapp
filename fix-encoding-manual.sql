-- Script manuel pour corriger les problèmes d'encodage
-- Utilisez ce script si vous voulez corriger table par table manuellement

-- Exemple de correction pour une table spécifique
-- Remplacez 'nomuse' par le nom de votre colonne et 'sen_ameli' par votre table

-- Méthode 1: Correction directe avec UPDATE
-- Cette méthode corrige les caractères mal encodés en les reconvertissant

-- Exemple pour la table sen_ameli (sénateurs)
UPDATE sen_ameli
SET nomuse = convert_from(convert_to(nomuse, 'LATIN1'), 'UTF8')
WHERE nomuse ~ 'ï¿½';

UPDATE sen_ameli
SET prenomuse = convert_from(convert_to(prenomuse, 'LATIN1'), 'UTF8')
WHERE prenomuse ~ 'ï¿½';

UPDATE sen_ameli
SET nomtec = convert_from(convert_to(nomtec, 'LATIN1'), 'UTF8')
WHERE nomtec ~ 'ï¿½';

-- Exemple pour la table amdsen (association amendements-sénateurs)
UPDATE amdsen
SET nomuse = convert_from(convert_to(nomuse, 'LATIN1'), 'UTF8')
WHERE nomuse ~ 'ï¿½';

UPDATE amdsen
SET prenomuse = convert_from(convert_to(prenomuse, 'LATIN1'), 'UTF8')
WHERE prenomuse ~ 'ï¿½';

-- Exemple pour la table com_ameli (commissions)
UPDATE com_ameli
SET lib = convert_from(convert_to(lib, 'LATIN1'), 'UTF8')
WHERE lib ~ 'ï¿½';

UPDATE com_ameli
SET lil = convert_from(convert_to(lil, 'LATIN1'), 'UTF8')
WHERE lil ~ 'ï¿½';

-- Exemple pour la table grppol_ameli (groupes politiques)
UPDATE grppol_ameli
SET libcou = convert_from(convert_to(libcou, 'LATIN1'), 'UTF8')
WHERE libcou ~ 'ï¿½';

UPDATE grppol_ameli
SET lilcou = convert_from(convert_to(lilcou, 'LATIN1'), 'UTF8')
WHERE lilcou ~ 'ï¿½';

-- Pour les amendements (table amd) - colonnes dis et obj qui contiennent du HTML
-- ATTENTION: Ces colonnes peuvent être très volumineuses
UPDATE amd
SET dis = convert_from(convert_to(dis, 'LATIN1'), 'UTF8')
WHERE dis ~ 'ï¿½';

UPDATE amd
SET obj = convert_from(convert_to(obj, 'LATIN1'), 'UTF8')
WHERE obj ~ 'ï¿½';

-- Vérification après correction
-- Compter les lignes restantes avec des problèmes
SELECT 
    'sen_ameli' as table_name,
    COUNT(*) as rows_with_issues
FROM sen_ameli
WHERE nomuse ~ 'ï¿½' OR prenomuse ~ 'ï¿½' OR COALESCE(nomtec, '') ~ 'ï¿½';

SELECT 
    'amdsen' as table_name,
    COUNT(*) as rows_with_issues
FROM amdsen
WHERE COALESCE(nomuse, '') ~ 'ï¿½' OR COALESCE(prenomuse, '') ~ 'ï¿½';

-- Afficher quelques exemples corrigés
SELECT nomuse, prenomuse 
FROM sen_ameli 
WHERE nomuse LIKE '%élène%' OR prenomuse LIKE '%élène%'
LIMIT 10;
