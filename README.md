# Amio_S3_SGBD

Travaux pratiques du module **SGBD (S3)** : requêtes SQL, vues, transactions, rôles,
fonctions et triggers sous **PostgreSQL**.

## Environnement

Le dépôt s'ouvre dans un **Dev Container** VS Code ([.devcontainer/](.devcontainer/)) :

- image `mcr.microsoft.com/devcontainers/base:trixie` avec `psql` et Node LTS ;
- le conteneur partage le réseau du conteneur **`S3_PostGresql`** (`network_mode: container:S3_PostGresql`),
  qui doit donc être démarré avant d'ouvrir le Dev Container ;
- le serveur est joignable sur `localhost:5432` (`PGHOST` / `PGPORT` déjà définis).

```bash
psql -U postgres -d bib2001                    # se connecter à une base
psql -U postgres -d bib2001 -f fichier.sql     # exécuter un script
```

Extensions VS Code installées : PostgreSQL (`ms-ossdata.vscode-pgsql`), Docker, Prettier
(formatage à l'enregistrement), pack de langue français, LanguageTool.

## Contenu

| Dossier | Base | Thème |
| --- | --- | --- |
| [S3_SGBD_TP_1](S3_SGBD_TP_1/) | — | (vide) |
| [S3_SGBD_TP_OAI](S3_SGBD_TP_OAI/) | `OAI` | `SELECT`, restrictions/tris, jointures, agrégats, sous-requêtes, transactions, fonctions |
| [S3_SGBD_TP_OAI_2](S3_SGBD_TP_OAI_2/) | `oai_2` | Création des tables `EMP`/`DEPT`/`SALGRADE` et vues |
| [S3_SGBD_TP_AVIATION](S3_SGBD_TP_AVIATION/) | aviation | Requêtes sur pilotes, avions et vols |
| [S3_SGBD_TP_CLINIQUE](S3_SGBD_TP_CLINIQUE/) | clinique | Jeu de données et requêtes (cliniques, services, spécialités) |
| [S3_SGBD_TP_BIB2000](S3_SGBD_TP_BIB2000/) | `bib2000` | Modèle de bibliothèque : création des tables et données |
| [S3_SGBD_TP_COMPTE](S3_SGBD_TP_COMPTE/) | `bib2001` | Rôles et utilisateurs (gestionnaire, bibliothécaire, abonné, consultation) |
| [S3_PROCEDURE_SK](S3_PROCEDURE_SK/) | — | Première procédure stockée : virement entre comptes (`mouvement`) |
| [S3_SGBD_TP_BIB2001](S3_SGBD_TP_BIB2001/) | `bib2001` | Bibliothèque : cas d'usage SQL, fonctions PL/pgSQL et triggers |

## TP BIB2001 — Bibliothèque

| Fichier | Rôle |
| --- | --- |
| [insert_datas.sql](S3_SGBD_TP_BIB2001/insert_datas.sql) | Données de test (genres, ouvrages, emprunts, réservations) |
| [tp.sql](S3_SGBD_TP_BIB2001/tp.sql) | Cas d'usage en SQL : ouvrages, abonnés, réservations, emprunts, recherche, historique, relances |
| [Procedures_et_triggers.sql](S3_SGBD_TP_BIB2001/Procedures_et_triggers.sql) | Table `message`, états de réservation, fonctions `ps_*` et triggers |

### Règles de gestion implémentées

- Une réservation est dans l'un des états `EN_ATTENTE`, `ACTIVE`, `EXPIREE`, `HONOREE`, `ANNULEE`.
- Un abonné **actif** peut avoir au plus **3** réservations `ACTIVE`/`EN_ATTENTE`, sans doublon sur un même ouvrage.
- Une réservation devient `ACTIVE` si l'ouvrage est en stock, non emprunté et sans autre réservation active ;
  le retrait doit avoir lieu sous **15 jours**, sinon elle passe `EXPIREE`.
- Seul le réservataire d'une réservation `ACTIVE` peut emprunter l'ouvrage ; l'emprunt passe la réservation à `HONOREE`.
- Un emprunt dure **15 jours**. À la restitution, la plus ancienne réservation `EN_ATTENTE` est activée
  et un message est créé pour l'abonné.
- Les relances de retard et les notifications sont stockées dans `message` (`envoye = false`) :
  aucun e-mail n'est réellement envoyé.

### Ordre d'exécution

1. Créer la base `bib2001` et ses tables (schéma fourni par l'enseignant).
2. `insert_datas.sql`
3. `tp.sql` contient `ALTER TABLE reservation ADD COLUMN date_retrait_effectif DATE;`, nécessaire avant le script suivant.
4. `Procedures_et_triggers.sql`

Voir [CHEATSHEET.md](CHEATSHEET.md) pour la liste des fonctions et un rappel de syntaxe PostgreSQL.
