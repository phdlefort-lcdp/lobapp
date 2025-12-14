-- Script pour corriger les problèmes d'encodage dans la base de données
-- Problème: caractères mal encodés comme "Marie-Hï¿½lï¿½ne" au lieu de "Marie-Hélène"
-- Solution: conversion d'encodage pour corriger le double encodage UTF-8

-- Fonction pour corriger l'encodage d'une chaîne
-- Cette fonction corrige les caractères mal encodés en reconvertissant depuis LATIN1 vers UTF-8
CREATE OR REPLACE FUNCTION fix_encoding(text_value TEXT)
RETURNS TEXT AS $$
DECLARE
    result TEXT;
BEGIN
    -- Si la valeur est NULL, retourner NULL
    IF text_value IS NULL THEN
        RETURN NULL;
    END IF;
    
    -- Si la chaîne ne contient pas de caractères mal encodés, la retourner telle quelle
    IF text_value !~ 'ï¿½' THEN
        RETURN text_value;
    END IF;
    
    -- Tenter de corriger en convertissant depuis LATIN1 vers UTF-8
    -- Le problème vient souvent d'un UTF-8 mal interprété comme LATIN1 puis ré-encodé
    BEGIN
        -- Méthode principale: conversion LATIN1 -> UTF8
        result := convert_from(convert_to(text_value, 'LATIN1'), 'UTF8');
        
        -- Vérifier que le résultat ne contient plus de caractères mal encodés
        IF result ~ 'ï¿½' THEN
            -- Si ça n'a pas fonctionné, essayer une autre méthode
            -- Parfois il faut faire la conversion dans l'autre sens
            BEGIN
                result := convert_from(convert_to(text_value, 'UTF8'), 'LATIN1');
            EXCEPTION WHEN OTHERS THEN
                -- Si ça échoue aussi, retourner la valeur originale
                RETURN text_value;
            END;
        END IF;
        
        RETURN result;
    EXCEPTION WHEN OTHERS THEN
        -- Si la conversion échoue, retourner la valeur originale
        RETURN text_value;
    END;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- Fonction pour corriger toutes les colonnes textuelles d'une table
CREATE OR REPLACE FUNCTION fix_table_encoding(p_table_name TEXT)
RETURNS VOID AS $$
DECLARE
    col_record RECORD;
    update_query TEXT;
    affected_rows INTEGER;
BEGIN
    -- Parcourir toutes les colonnes de type texte de la table
    FOR col_record IN 
        SELECT column_name, data_type
        FROM information_schema.columns
        WHERE table_schema = 'public'
          AND table_name = p_table_name
          AND data_type IN ('text', 'character varying', 'varchar', 'character', 'char')
    LOOP
        -- Construire la requête UPDATE
        update_query := format(
            'UPDATE %I SET %I = fix_encoding(%I) WHERE %I ~ ''ï¿½''',
            p_table_name,
            col_record.column_name,
            col_record.column_name,
            col_record.column_name
        );
        
        -- Exécuter la mise à jour
        EXECUTE update_query;
        GET DIAGNOSTICS affected_rows = ROW_COUNT;
        
        -- Afficher le résultat
        RAISE NOTICE 'Table: %, Colonne: %, Lignes corrigées: %', 
            p_table_name, col_record.column_name, affected_rows;
    END LOOP;
END;
$$ LANGUAGE plpgsql;

-- Liste des tables principales avec des colonnes textuelles à corriger
-- Vous pouvez exécuter cette fonction pour chaque table

-- Exemple d'utilisation pour les tables principales:
-- SELECT fix_table_encoding('sen_ameli');  -- Sénateurs (nomuse, prenomuse, etc.)
-- SELECT fix_table_encoding('amdsen');     -- Association amendements-sénateurs
-- SELECT fix_table_encoding('com_ameli');  -- Commissions
-- SELECT fix_table_encoding('grppol_ameli'); -- Groupes politiques
-- SELECT fix_table_encoding('amd');        -- Amendements (dis, obj, etc.)
-- SELECT fix_table_encoding('ses');        -- Sessions

-- Script pour corriger toutes les tables automatiquement
DO $$
DECLARE
    table_record RECORD;
BEGIN
    -- Parcourir toutes les tables de la base
    FOR table_record IN 
        SELECT tablename
        FROM pg_tables
        WHERE schemaname = 'public'
        ORDER BY tablename
    LOOP
        RAISE NOTICE 'Traitement de la table: %', table_record.tablename;
        PERFORM fix_table_encoding(table_record.tablename);
    END LOOP;
    
    RAISE NOTICE 'Correction terminée pour toutes les tables';
END $$;

-- Vérification: compter les lignes avec des problèmes d'encodage restants
-- (à exécuter après la correction pour vérifier)
/*
SELECT 
    'sen_ameli' as table_name,
    COUNT(*) as rows_with_encoding_issues
FROM sen_ameli
WHERE nomuse ~ 'ï¿½' OR prenomuse ~ 'ï¿½' OR nomtec ~ 'ï¿½'
UNION ALL
SELECT 
    'amdsen',
    COUNT(*)
FROM amdsen
WHERE nomuse ~ 'ï¿½' OR prenomuse ~ 'ï¿½'
UNION ALL
SELECT 
    'com_ameli',
    COUNT(*)
FROM com_ameli
WHERE lib ~ 'ï¿½' OR lil ~ 'ï¿½'
UNION ALL
SELECT 
    'grppol_ameli',
    COUNT(*)
FROM grppol_ameli
WHERE libcou ~ 'ï¿½' OR lilcou ~ 'ï¿½';
*/
