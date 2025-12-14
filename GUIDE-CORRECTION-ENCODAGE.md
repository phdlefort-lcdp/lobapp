# Guide de Correction des Problèmes d'Encodage

## Problème

Les données dans la base contiennent des caractères mal encodés comme :
- `Marie-Hï¿½lï¿½ne` au lieu de `Marie-Hélène`
- `François` au lieu de `François`
- etc.

Le caractère `ï¿½` (replacement character) apparaît quand un caractère UTF-8 multi-byte a été mal interprété.

## Solutions

### Option 1 : Correction automatique (recommandée)

1. **Vérifier d'abord les problèmes** :
   ```powershell
   .\fix-encoding.ps1 -VerifyOnly
   ```

2. **Tester sur un échantillon** :
   ```powershell
   .\query.ps1 -File "test-encoding-fix.sql"
   ```
   Cela vous montrera les différentes méthodes de correction et leurs résultats.

3. **Corriger toutes les tables** :
   ```powershell
   .\fix-encoding.ps1
   ```
   ⚠️ **ATTENTION** : Cette opération modifie les données. Assurez-vous d'avoir une sauvegarde !

### Option 2 : Correction manuelle table par table

Si vous préférez corriger table par table, utilisez le fichier `fix-encoding-manual.sql` :

```powershell
.\query.ps1 -File "fix-encoding-manual.sql"
```

Vous pouvez modifier ce fichier pour ne corriger que les tables/colonnes que vous souhaitez.

### Option 3 : Correction ciblée pour une table spécifique

Pour corriger uniquement la table `sen_ameli` (sénateurs) :

```sql
-- Se connecter à la base
.\query.ps1

-- Puis exécuter :
UPDATE sen_ameli
SET nomuse = convert_from(convert_to(nomuse, 'LATIN1'), 'UTF8')
WHERE nomuse ~ 'ï¿½';

UPDATE sen_ameli
SET prenomuse = convert_from(convert_to(prenomuse, 'LATIN1'), 'UTF8')
WHERE prenomuse ~ 'ï¿½';
```

## Vérification après correction

Pour vérifier qu'il ne reste plus de problèmes :

```powershell
.\fix-encoding.ps1 -VerifyOnly
```

Ou manuellement :

```sql
SELECT COUNT(*) 
FROM sen_ameli 
WHERE nomuse ~ 'ï¿½' OR prenomuse ~ 'ï¿½';
```

## Tables principales à corriger

Les tables les plus importantes contenant des données textuelles :

1. **sen_ameli** - Sénateurs (colonnes: `nomuse`, `prenomuse`, `nomtec`)
2. **amdsen** - Association amendements-sénateurs (colonnes: `nomuse`, `prenomuse`)
3. **com_ameli** - Commissions (colonnes: `lib`, `lil`)
4. **grppol_ameli** - Groupes politiques (colonnes: `libcou`, `lilcou`)
5. **amd** - Amendements (colonnes: `dis`, `obj`, `mot`, `libgrp`, etc.)

## Si la méthode standard ne fonctionne pas

Si `convert_from(convert_to(...))` ne fonctionne pas, essayez :

1. **Méthode alternative** : Utiliser `SET client_encoding` lors de l'export/import
2. **Recréer la base** : Si possible, recréer la base avec le bon encodage dès le départ
3. **Correction caractère par caractère** : Utiliser des remplacements directs pour les séquences connues

## Sauvegarde

⚠️ **IMPORTANT** : Toujours faire une sauvegarde avant de corriger :

```powershell
docker exec ameli_postgres pg_dump -U postgres ameli > backup_$(Get-Date -Format "yyyyMMdd_HHmmss").sql
```

## Notes techniques

- Le problème vient souvent d'un double encodage UTF-8
- Les caractères UTF-8 multi-byte (é, è, à, etc.) ont été mal interprétés
- La correction reconvertit depuis LATIN1 vers UTF-8
- Certains caractères peuvent être irrécupérables si l'information a été perdue
