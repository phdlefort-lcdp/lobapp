# Base de données Ameli avec PostgreSQL Docker

Ce projet configure une base de données PostgreSQL dans Docker avec les données Ameli provenant de data.gouv.fr.

## Prérequis

- Docker et Docker Compose installés
- PowerShell (Windows)

## Installation

1. **Télécharger et extraire les données** :
   ```powershell
   .\setup.ps1
   ```

2. **Démarrer PostgreSQL** :
   ```powershell
   docker-compose up -d
   ```

   Attendez quelques minutes que la base de données soit initialisée (le fichier SQL est volumineux, >200MB, cela peut prendre 2-5 minutes).
   
   Si le conteneur s'arrête après l'initialisation, redémarrez-le :
   ```powershell
   docker start ameli_postgres
   ```

3. **Vérifier que la base est prête** :
   ```powershell
   docker ps
   ```
   Le conteneur `ameli_postgres` doit être en cours d'exécution.

## Utilisation

### Connexion interactive

Pour accéder à la base de données de manière interactive :
```powershell
.\query.ps1
```

Ou directement avec Docker :
```powershell
docker exec -it ameli_postgres psql -U postgres -d ameli
```

### Exécuter une requête SQL

```powershell
.\query.ps1 -Query "SELECT COUNT(*) FROM table_name;"
```

### Exécuter un fichier SQL

```powershell
.\query.ps1 -File "ma_requete.sql"
```

### Exemples de requêtes

Une fois connecté, vous pouvez exécuter des requêtes SQL standard :

```sql
-- Lister les tables
\dt

-- Voir la structure d'une table
\d table_name

-- Compter les enregistrements
SELECT COUNT(*) FROM table_name;

-- Requête de sélection
SELECT * FROM table_name LIMIT 10;
```

Vous pouvez aussi exécuter le fichier d'exemples :
```powershell
.\query.ps1 -File "exemples-requetes.sql"
```

La base contient **29 tables** avec des données sur les activités du Sénat (commissions, séances, textes, etc.).

## Informations de connexion

- **Host**: localhost (ou l'IP de votre machine sur le réseau local)
- **Port**: 5433 (changé pour éviter le conflit avec PostgreSQL 16 local sur le port 5432)
- **Database**: ameli
- **User**: postgres
- **Password**: postgres
- **Encodage**: UTF8 (base de données)
- **Note sur les accents** : Les données source contiennent des caractères mal encodés. Pour un meilleur affichage dans DataGrip, configurez l'encodage client en LATIN1 dans les paramètres de connexion, ou utilisez `SET client_encoding = 'LATIN1';` dans vos requêtes.

### Connexion depuis DataGrip ou autres clients externes

Pour autoriser les connexions depuis des clients externes (DataGrip, DBeaver, etc.) :

1. **Si le conteneur existe déjà** :
   ```powershell
   .\apply-pg-hba.ps1
   ```

2. **Si vous recréez le conteneur** :
   La configuration `pg_hba.conf` sera automatiquement appliquée lors de l'initialisation.

Le fichier `pg_hba.conf` autorise les connexions depuis n'importe quelle adresse IP (0.0.0.0/0) avec authentification par mot de passe.

## Arrêter la base de données

```powershell
docker-compose down
```

Pour supprimer aussi les volumes (et donc les données) :
```powershell
docker-compose down -v
```

## Source des données

Les données proviennent de : https://www.data.gouv.fr/api/1/datasets/r/35253631-23d5-4237-b20b-d485ae3ee716

# lobapp
