#!/bin/bash
# Script d'initialisation unique pour PostgreSQL
# Crée le rôle opendata, configure pg_hba.conf et importe les données

set -e

# Créer le rôle opendata s'il n'existe pas
echo "Création du rôle opendata..."
psql -U postgres -d ameli -c 'CREATE ROLE opendata;' 2>/dev/null || true

# Configurer pg_hba.conf pour connexions externes
if [ -f /docker-entrypoint-initdb.d/pg_hba.conf ]; then
    echo "Configuration de pg_hba.conf pour les connexions externes..."
    cp /docker-entrypoint-initdb.d/pg_hba.conf /var/lib/postgresql/data/pg_hba.conf
    chown postgres:postgres /var/lib/postgresql/data/pg_hba.conf
    chmod 600 /var/lib/postgresql/data/pg_hba.conf
    echo "pg_hba.conf configuré avec succès"
fi

# Importer les données (si le fichier existe)
if [ -f /docker-entrypoint-initdb.d/init.sql ]; then
    echo "Import des données SQL..."
    set +e  # Ne pas arrêter en cas d'erreur SQL mineure
    psql -U postgres -d ameli -f /docker-entrypoint-initdb.d/init.sql
    set -e
    echo "Import terminé"
fi

echo "Initialisation terminée"
