# Cheat sheet — PostgreSQL & TP BIB2001

## 1. psql

| Commande | Effet |
| --- | --- |
| `psql -U postgres -d bib2001` | Se connecter à une base |
| `psql -d bib2001 -f script.sql` | Exécuter un script |
| `\l` / `\c base` | Lister les bases / changer de base |
| `\dt` / `\d table` | Lister les tables / décrire une table |
| `\dv` / `\df` / `\du` | Vues / fonctions / rôles |
| `\sf nom_fonction` | Afficher le code d'une fonction |
| `\i fichier.sql` | Exécuter un fichier depuis psql |
| `\x` | Affichage étendu (une colonne par ligne) |
| `\timing` | Afficher la durée des requêtes |
| `\q` | Quitter |

## 2. Requêtes

```sql
-- Restriction, tri, motif
SELECT * FROM ouvrage WHERE titre ILIKE '%secret%' ORDER BY date_publication DESC;

-- Jointure
SELECT DISTINCT o.*
FROM ouvrage o
JOIN contribution_auteur ca ON ca.isbn_contrib = o.isbn
JOIN auteur a ON a.id_auteur = ca.id_auteur
WHERE a.nom_auteur LIKE '%Vincent%';

-- Agrégat + filtre sur groupe
SELECT emprunteur, isbn_emprunt, count(*)
FROM emprunt
GROUP BY emprunteur, isbn_emprunt
HAVING count(*) > 1;

-- Sous-requête corrélée
SELECT * FROM ouvrage o
WHERE NOT EXISTS (SELECT 1 FROM emprunt e
                  WHERE e.isbn_emprunt = o.isbn AND e.date_retour_effective IS NULL);

-- CASE
SELECT CASE WHEN date_retour_effective IS NULL THEN 'A rendre'
            ELSE 'Rendu le ' || date_retour_effective END
FROM emprunt;
```

| À retenir | |
| --- | --- |
| `= NULL` est toujours faux | utiliser `IS NULL` / `IS NOT NULL` |
| `NOT IN (sous-requête)` avec un `NULL` dans la liste | ne renvoie rien : préférer `NOT EXISTS` |
| `LIKE` / `ILIKE` | sensible / insensible à la casse |
| `COALESCE(x, défaut)` | remplace un `NULL` |
| `string || string` | concaténation |

## 3. Dates

```sql
CURRENT_DATE                     -- date du jour
NOW()                            -- timestamp courant
CURRENT_DATE + 15                -- date + 15 jours
NOW() + INTERVAL '15 days'
EXTRACT(YEAR FROM date_publication)
date_retour_max - CURRENT_DATE   -- nombre de jours (entier)
to_char(d, 'DD/MM/YYYY')
d BETWEEN '2020-01-01' AND '2026-12-31'
```

## 4. Écriture et transactions

```sql
INSERT INTO ouvrage (isbn, titre, date_publication, code_genre)
VALUES ('9780000005001', 'La fin du monde', '2000-12-31', 'SF')
RETURNING *;

UPDATE abonne SET actif = false WHERE numero = 132;
DELETE FROM reservation WHERE date_retrait_max < now() AND date_retrait_effectif IS NULL;

BEGIN;        -- tester une modification sans la garder
  UPDATE ...;
  SELECT ...;
ROLLBACK;     -- ou COMMIT;
```

## 5. DDL

```sql
ALTER TABLE reservation ADD COLUMN IF NOT EXISTS statut_reservation varchar(10);
ALTER TABLE reservation ALTER COLUMN statut_reservation SET DEFAULT 'EN_ATTENTE';
ALTER TABLE reservation ALTER COLUMN statut_reservation SET NOT NULL;
ALTER TABLE reservation ADD CONSTRAINT reservation_statut_check
  CHECK (statut_reservation IN ('EN_ATTENTE','ACTIVE','EXPIREE','HONOREE','ANNULEE'));

CREATE TYPE etat AS ENUM ('NEUF', 'UTILISE', 'ABIME');   -- exemple de type énuméré
CREATE TABLE message (id_message integer GENERATED ALWAYS AS IDENTITY, ...);
CREATE INDEX IF NOT EXISTS idx_emprunt_retard ON emprunt (date_retour_effective, date_retour_max);

CREATE OR REPLACE VIEW ouvrages_disponibles_now AS SELECT ...;
EXPLAIN SELECT ...;   -- plan d'exécution
```

## 6. Rôles et droits

```sql
CREATE ROLE role_abonne;                                  -- groupe
GRANT SELECT ON TABLE emprunt, reservation TO role_abonne;
CREATE ROLE usr_abonne LOGIN PASSWORD 'motdepasse';       -- utilisateur
GRANT role_abonne TO usr_abonne;
GRANT EXECUTE ON FUNCTION est_abonne_actif(int) TO public;
REVOKE ... FROM ...;
```

## 7. Fonctions

### SQL (corps = une requête)

```sql
CREATE OR REPLACE FUNCTION ps_ouvrage_est_reserve(p_isbn character)
RETURNS boolean LANGUAGE sql STABLE AS $$
  SELECT EXISTS (SELECT 1 FROM reservation
                 WHERE isbn_reservation = p_isbn AND statut_reservation = 'ACTIVE');
$$;
```

### PL/pgSQL

```sql
CREATE OR REPLACE FUNCTION nom(p_a integer, p_b character)
RETURNS integer LANGUAGE plpgsql AS $$
DECLARE
  v_ligne emprunt%ROWTYPE;   -- type d'une ligne de table
  v_nb    integer := 0;
BEGIN
  IF condition THEN
    RAISE EXCEPTION 'Abonne % inexistant', p_a;   -- annule la transaction
  ELSIF autre THEN
    RETURN 0;
  END IF;

  SELECT * INTO v_ligne FROM emprunt WHERE ... LIMIT 1;
  UPDATE ... RETURNING * INTO v_ligne;
  PERFORM autre_fonction(p_b);          -- appel sans récupérer le résultat

  IF NOT FOUND THEN ... END IF;         -- la dernière requête n'a touché aucune ligne
  GET DIAGNOSTICS v_nb = ROW_COUNT;     -- nombre de lignes touchées
  RETURN v_nb;
END;
$$;
```

| Élément | |
| --- | --- |
| `RETURNS void` / `boolean` / `table_name` | rien / scalaire / une ligne |
| `RETURNS TABLE (col type, ...)` | plusieurs lignes, appel : `SELECT * FROM f(...)` |
| `p DEFAULT NULL` | paramètre optionnel ; appel nommé `f(p_titre_contient => 'x')` |
| `STABLE` | ne modifie pas la base (lecture seule) |
| `DROP FUNCTION IF EXISTS f(int);` | obligatoire si la signature ou le type de retour change |

### Triggers

```sql
CREATE OR REPLACE FUNCTION trg_xxx() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF OLD.date_retour_effective IS NULL AND NEW.date_retour_effective IS NOT NULL THEN
    PERFORM ps_activer_reservation_ouvrage(NEW.isbn_emprunt);
  END IF;
  RETURN NEW;            -- en BEFORE, RETURN NULL annule l'opération
END;
$$;

DROP TRIGGER IF EXISTS xxx_trg ON emprunt;
CREATE TRIGGER xxx_trg AFTER UPDATE OF date_retour_effective ON emprunt
FOR EACH ROW EXECUTE FUNCTION trg_xxx();
```

`NEW` : ligne après modification (`INSERT`/`UPDATE`). `OLD` : ligne avant (`UPDATE`/`DELETE`).

## 8. API du TP BIB2001

### États d'une réservation

```
EN_ATTENTE ──(ouvrage libéré)──> ACTIVE ──(emprunt par le réservataire)──> HONOREE
    │                              │
    └──(annulation)──> ANNULEE     └──(retrait_max dépassé)──> EXPIREE
```

### Fonctions

| Appel | Retour | Effet |
| --- | --- | --- |
| `ps_enregistrer_reservation(abonne, isbn)` | `reservation` | Crée une réservation `ACTIVE` (retrait J+15) ou `EN_ATTENTE`. Refuse : abonné inactif, ouvrage inconnu, doublon, plus de 3 réservations |
| `ps_annuler_reservation(abonne, isbn, date_demande)` | `boolean` | Passe une réservation `EN_ATTENTE` à `ANNULEE` |
| `ps_enregistrer_emprunt(abonne, isbn)` | `emprunt` | Emprunt de 15 jours si l'abonné est actif, l'ouvrage disponible et non réservé par un autre |
| `ps_enregistrer_restitution(date_emprunt, abonne, isbn, etat)` | `emprunt` | Retour à la date du jour + activation de la réservation suivante |
| `ps_relancer_retardataire(date_limite)` | `integer` | Crée un message par emprunt non rendu dont `date_retour_max <= date_limite` |
| `ps_rechercher_ouvrage(titre, auteur, annee, genre)` | table | Recherche multicritère, `NULL` = critère ignoré |
| `ps_traiter_reservations_expirees()` | `integer` | `ACTIVE` dépassées → `EXPIREE`, puis active les suivantes |
| `ps_activer_reservation_ouvrage(isbn)` | `integer` (0/1) | Active la plus ancienne `EN_ATTENTE` et crée un message |
| `ps_ouvrage_est_disponible(isbn)` | `boolean` | En stock et aucun emprunt non rendu |
| `ps_ouvrage_est_reserve(isbn)` | `boolean` | Une réservation `ACTIVE` existe |
| `est_abonne_actif(numero)` | `boolean` | Abonné actif ? |
| `ps_desactiver_abonne(numero)` / `ps_reactiver_abonne(numero)` | `boolean` | Change `actif` |
| `switch_actif_abonne(numero, 'A' \| 'D')` | `boolean` | Active / désactive ; `false` si action invalide |
| `creer_message(mail, texte)` | `void` | Ajoute un message à envoyer |

### Triggers

| Trigger | Quand | Effet |
| --- | --- | --- |
| `emprunt_reservation_trg` | `AFTER INSERT ON emprunt` | Réservation `ACTIVE` de l'emprunteur → `HONOREE` |
| `restitution_reservation_trg` | `AFTER UPDATE OF date_retour_effective ON emprunt` | Active la réservation suivante de l'ouvrage |

### Exemples

```sql
SELECT * FROM ps_enregistrer_reservation(12, '9780000000012');
SELECT ps_annuler_reservation(12, '9780000000012', CURRENT_DATE);
SELECT * FROM ps_enregistrer_emprunt(101, '9780000000101');
SELECT * FROM ps_enregistrer_restitution(CURRENT_DATE, 101, '9780000000101', 'ABIME');
SELECT ps_relancer_retardataire(CURRENT_DATE + 3);   -- retards + échéances sous 3 jours
SELECT * FROM ps_rechercher_ouvrage(p_nom_auteur_contient => 'vincent', p_annee_parution => 2000);
SELECT * FROM message WHERE envoye = false ORDER BY date_envoi;
```
