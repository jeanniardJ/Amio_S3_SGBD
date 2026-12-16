-- Procédures, fonctions et triggers de réservation, d'emprunt et de notification.
 -- Stocke les messages à envoyer. envoye reste false tant qu'aucun système
-- externe n'a effectivement envoyé le message.

CREATE TABLE IF NOT EXISTS message (id_message integer GENERATED ALWAYS AS IDENTITY,
                                                                 date_envoi timestamp NOT NULL DEFAULT now(),
                                                                                                       message text NOT NULL,
                                                                                                                    adresse_mail_destinataire character varying(100) NOT NULL,
                                                                                                                                                                     envoye boolean NOT NULL DEFAULT false);


ALTER TABLE message ADD COLUMN IF NOT EXISTS envoye boolean NOT NULL DEFAULT false;

-- Procédure pour créer un message
-- Paramètres : adresse_destinataire, contenu

DROP FUNCTION IF EXISTS creer_message(CHARACTER VARYING, TEXT);


CREATE OR REPLACE FUNCTION creer_message(IN adresse_mail_destinataire CHARACTER VARYING, message TEXT) returns VOID AS '
    INSERT INTO message (adresse_mail_destinataire, message)
    VALUES (adresse_mail_destinataire, message)
' LANGUAGE SQL;

-- Select creer_message('toto@tutu.com', 'Bonjour toi');
 -- Procédure pour verifier l'activité d'un abonné

DROP FUNCTION IF EXISTS est_abonne_actif(INT);


CREATE OR REPLACE FUNCTION est_abonne_actif(numero_abonne INT) RETURNS BOOL AS '
    SELECT CASE
        WHEN (SELECT actif FROM abonne WHERE numero = numero_abonne) = TRUE THEN TRUE ELSE FALSE
    END
 ' LANGUAGE SQL;

-- SELECT est_abonne_actif(9999999);
-- Autorise le bibliothécaire à utilise la fonction
GRANT EXECUTE ON FUNCTION est_abonne_actif(INT) TO public;

-- Une réservation possède l'un des cinq états suivants :
-- EN_ATTENTE, ACTIVE, EXPIREE, HONOREE ou ANNULEE.

ALTER TABLE reservation ADD COLUMN IF NOT EXISTS statut_reservation character varying(10);


ALTER TABLE reservation
DROP CONSTRAINT IF EXISTS reservation_statut_check;


ALTER TABLE reservation ADD CONSTRAINT reservation_statut_check CHECK (statut_reservation IN ('EN_ATTENTE',
                                                                                              'ACTIVE',
                                                                                              'EXPIREE',
                                                                                              'HONOREE',
                                                                                              'ANNULEE'));


UPDATE reservation
SET statut_reservation = CASE
                             WHEN date_retrait_effectif IS NOT NULL THEN 'HONOREE'
                             WHEN date_retrait_max IS NOT NULL
                                  AND date_retrait_max < CURRENT_DATE THEN 'EXPIREE'
                             WHEN date_retrait_max IS NOT NULL THEN 'ACTIVE'
                             ELSE 'EN_ATTENTE'
                         END
WHERE statut_reservation IS NULL;


ALTER TABLE reservation
ALTER COLUMN statut_reservation
SET DEFAULT 'EN_ATTENTE';


ALTER TABLE reservation
ALTER COLUMN statut_reservation
SET NOT NULL;


CREATE INDEX IF NOT EXISTS idx_reservation_ouvrage_statut ON reservation (isbn_reservation, statut_reservation, date_demande_reservation);


CREATE INDEX IF NOT EXISTS idx_emprunt_retard ON emprunt (date_retour_effective, date_retour_max);

-- Retourne true si l'ouvrage existe, est en stock et n'a aucun emprunt non rendu.

CREATE OR REPLACE FUNCTION ps_ouvrage_est_disponible(p_isbn character) RETURNS boolean LANGUAGE sql STABLE AS $$
    SELECT COALESCE(
        (SELECT present_stock
         FROM ouvrage
         WHERE isbn = p_isbn),
        false
    )
    AND NOT EXISTS (
        SELECT 1
        FROM emprunt
        WHERE isbn_emprunt = p_isbn
          AND date_retour_effective IS NULL
    );
$$;

-- Retourne true s'il existe une réservation ACTIVE pour l'ouvrage.

CREATE OR REPLACE FUNCTION ps_ouvrage_est_reserve(p_isbn character) RETURNS boolean LANGUAGE sql STABLE AS $$
    SELECT EXISTS (
        SELECT 1
        FROM reservation
        WHERE isbn_reservation = p_isbn
          AND statut_reservation = 'ACTIVE'
    );
$$;

-- Expire les réservations ACTIVE dont la date de retrait est antérieure à aujourd'hui,
-- puis tente d'activer la réservation EN_ATTENTE suivante pour chaque ouvrage touché.
-- Retourne le nombre de réservations expirées. Appelée par l'enregistrement d'une
-- réservation ou d'un emprunt; aucun déclenchement planifié n'est défini ici.

CREATE OR REPLACE FUNCTION ps_traiter_reservations_expirees() RETURNS integer LANGUAGE plpgsql AS $$
DECLARE
    v_nb integer := 0;
BEGIN
    UPDATE reservation
    SET statut_reservation = 'EXPIREE'
    WHERE statut_reservation = 'ACTIVE'
      AND date_retrait_max < CURRENT_DATE;

    GET DIAGNOSTICS v_nb = ROW_COUNT;

    PERFORM ps_activer_reservation_ouvrage(r.isbn_reservation)
    FROM (
        SELECT DISTINCT isbn_reservation
        FROM reservation
        WHERE statut_reservation = 'EXPIREE'
          AND date_retrait_max < CURRENT_DATE
    ) r;

    RETURN v_nb;
END;
$$;

-- Active la réservation EN_ATTENTE la plus ancienne si aucune réservation ACTIVE
-- n'existe pour cet ouvrage. Le délai de retrait est fixé à 15 jours et un message
-- non envoyé (envoye = false) est créé pour le réservataire.
 
CREATE OR REPLACE FUNCTION ps_activer_reservation_ouvrage(p_isbn character) RETURNS integer LANGUAGE plpgsql AS $$
DECLARE
    v_reservation reservation%ROWTYPE;
    v_adresse character varying(100);
BEGIN
    IF ps_ouvrage_est_reserve(p_isbn) THEN
        RETURN 0;
    END IF;

    SELECT r.*
    INTO v_reservation
    FROM reservation r
    WHERE r.isbn_reservation = p_isbn
      AND r.statut_reservation = 'EN_ATTENTE'
    ORDER BY r.date_demande_reservation, r.reserveur
    FOR UPDATE
    LIMIT 1;

    IF v_reservation.reserveur IS NULL THEN
        RETURN 0;
    END IF;

    UPDATE reservation
    SET statut_reservation = 'ACTIVE',
        date_retrait_max = CURRENT_DATE + 15,
        date_retrait_effectif = NULL
    WHERE reserveur = v_reservation.reserveur
      AND isbn_reservation = v_reservation.isbn_reservation
      AND date_demande_reservation = v_reservation.date_demande_reservation;

    SELECT mail
    INTO v_adresse
    FROM abonne
    WHERE numero = v_reservation.reserveur;

    IF v_adresse IS NOT NULL THEN
        INSERT INTO message (date_envoi, message, adresse_mail_destinataire, envoye)
        VALUES (
            now(),
            'Votre reservation est active. Retrait maximum prevu avant le '
                || to_char(CURRENT_DATE + 15, 'DD/MM/YYYY') || '.',
            v_adresse,
            false
        );
    END IF;

    RETURN 1;
END;
$$;

-- Enregistre une réservation pour un abonné actif. Refuse les doublons actifs/en
-- attente et toute réservation au-delà de trois réservations actives/en attente.
-- La réservation est ACTIVE (retrait sous 15 jours) si l'ouvrage est en stock,
-- non emprunté et sans réservation ACTIVE; elle est sinon EN_ATTENTE.
 
CREATE OR REPLACE FUNCTION ps_enregistrer_reservation(p_numero_abonne integer, p_isbn character) RETURNS reservation LANGUAGE plpgsql AS $$
DECLARE
    v_reservation reservation%ROWTYPE;
    v_nombre integer;
BEGIN
    PERFORM ps_traiter_reservations_expirees();

    IF NOT EXISTS (
        SELECT 1 FROM abonne
        WHERE numero = p_numero_abonne
          AND actif = true
    ) THEN
        RAISE EXCEPTION 'Abonne % inexistant ou inactive', p_numero_abonne;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM ouvrage WHERE isbn = p_isbn
    ) THEN
        RAISE EXCEPTION 'Ouvrage % inexistant', p_isbn;
    END IF;

    SELECT count(*)
    INTO v_nombre
    FROM reservation
    WHERE reserveur = p_numero_abonne
      AND statut_reservation IN ('ACTIVE', 'EN_ATTENTE');

    IF v_nombre >= 3 THEN
        RAISE EXCEPTION 'Limite de trois reservations active ou en attente depassee';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM reservation
        WHERE reserveur = p_numero_abonne
          AND isbn_reservation = p_isbn
          AND statut_reservation IN ('ACTIVE', 'EN_ATTENTE')
    ) THEN
        RAISE EXCEPTION 'Une reservation active ou en attente existe deja pour cet ouvrage';
    END IF;

    IF ps_ouvrage_est_disponible(p_isbn)
       AND NOT ps_ouvrage_est_reserve(p_isbn)
    THEN
        INSERT INTO reservation (
            reserveur,
            isbn_reservation,
            date_demande_reservation,
            date_retrait_max,
            statut_reservation
        )
        VALUES (
            p_numero_abonne,
            p_isbn,
            CURRENT_DATE,
            CURRENT_DATE + 15,
            'ACTIVE'
        )
        RETURNING * INTO v_reservation;
    ELSE
        INSERT INTO reservation (
            reserveur,
            isbn_reservation,
            date_demande_reservation,
            statut_reservation
        )
        VALUES (
            p_numero_abonne,
            p_isbn,
            CURRENT_DATE,
            'EN_ATTENTE'
        )
        RETURNING * INTO v_reservation;
    END IF;

    RETURN v_reservation;
END;
$$;

-- Annule uniquement la réservation EN_ATTENTE identifiée par l'abonné, l'ISBN
-- et la date de demande. Signale une erreur si aucune réservation correspondante
-- n'est dans cet état.
 
CREATE OR REPLACE FUNCTION ps_annuler_reservation(p_numero_abonne integer, p_isbn character, p_date_demande date) RETURNS boolean LANGUAGE plpgsql AS $$
BEGIN
    UPDATE reservation
    SET statut_reservation = 'ANNULEE'
    WHERE reserveur = p_numero_abonne
      AND isbn_reservation = p_isbn
      AND date_demande_reservation = p_date_demande
      AND statut_reservation = 'EN_ATTENTE';

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Reservation en attente introuvable';
    END IF;

    RETURN true;
END;
$$;

-- Désactive un abonné existant; retourne true, ou signale une erreur s'il n'existe pas.

CREATE OR REPLACE FUNCTION ps_desactiver_abonne(p_numero_abonne integer) RETURNS boolean LANGUAGE plpgsql AS $$
BEGIN
    UPDATE abonne
    SET actif = false
    WHERE numero = p_numero_abonne;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Abonne % inexistant', p_numero_abonne;
    END IF;

    RETURN true;
END;
$$;

-- Réactive un abonné existant; retourne true, ou signale une erreur s'il n'existe pas.

CREATE OR REPLACE FUNCTION ps_reactiver_abonne(p_numero_abonne integer) RETURNS boolean LANGUAGE plpgsql AS $$
BEGIN
    UPDATE abonne
    SET actif = true
    WHERE numero = p_numero_abonne;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Abonne % inexistant', p_numero_abonne;
    END IF;

    RETURN true;
END;
$$;

-- Fonction pour activer ou désactiver un abonné existant; retourne true, ou signale une erreur s'il n'existe pas.
-- Action = 'A' pour activer et 'D' pour désactiver

CREATE OR REPLACE FUNCTION switch_actif_abonne(p_numero_abonne integer, action_etat CHARACTER) RETURNS boolean LANGUAGE plpgsql AS $$
BEGIN

    IF action_etat NOT IN ('A', 'D') THEN
        RETURN FALSE;
    END IF;

    IF action_etat = 'A' THEN
        UPDATE abonne
        SET actif = true
        WHERE numero = p_numero_abonne;
    END IF;

    IF action_etat = 'D' THEN
        UPDATE abonne
        SET actif = FALSE
        WHERE numero = p_numero_abonne;
    END IF;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Abonne % inexistant', p_numero_abonne;
    END IF;

    RETURN true;
END;
$$;


SELECT switch_actif_abonne(456, 'D');


SELECT switch_actif_abonne(456, 'A');


SELECT switch_actif_abonne(456, 'C');


SELECT *
FROM abonne
WHERE numero = 456;

-- ouvrage_est_emprunte(isbn) : bool
-- S'il existe un emprunt sans date de restitution renseigné, c'est que l'ouvrage est emprunté
 
CREATE OR REPLACE FUNCTION ouvrage_est_emprunte(isbn CHAR) RETURNS BOOLS LANGUAGE SQL AS '
    SELECT EXISTS (SELECT 1 FROM emprunt WHERE isbn_emprunt = isbn AND date_retour_effective IS NULL);
';

-- SELECT ouvrage_est_emprunte('');
-- Enregistre un emprunt uniquement pour un abonné actif et un ouvrage disponible.
-- Si une réservation ACTIVE existe, seul son réservataire peut emprunter l'ouvrage.
-- Le délai de retour est fixé à 15 jours.
 
CREATE OR REPLACE FUNCTION ps_enregistrer_emprunt(p_numero_abonne integer, p_isbn character) RETURNS emprunt LANGUAGE plpgsql AS $$
DECLARE
    v_emprunt emprunt%ROWTYPE;
BEGIN
    PERFORM ps_traiter_reservations_expirees();

    IF NOT est_abonne_actif(p_numero_abonne) THEN
        RAISE EXCEPTION 'Abonne % inexistant ou inactive', p_numero_abonne;
    END IF;

    IF NOT ps_ouvrage_est_disponible(p_isbn) THEN
        RAISE EXCEPTION 'Ouvrage % non disponible', p_isbn;
    END IF;

    IF ps_ouvrage_est_reserve(p_isbn)
       AND NOT EXISTS (
           SELECT 1
           FROM reservation
           WHERE isbn_reservation = p_isbn
             AND reserveur = p_numero_abonne
             AND statut_reservation = 'ACTIVE'
       )
    THEN
        RAISE EXCEPTION 'Ouvrage reserve pour un autre abonne';
    END IF;

    INSERT INTO emprunt (
        date_emprunt,
        isbn_emprunt,
        emprunteur,
        date_retour_max
    )
    VALUES (
        CURRENT_DATE,
        p_isbn,
        p_numero_abonne,
        CURRENT_DATE + 15
    )
    RETURNING * INTO v_emprunt;

    RETURN v_emprunt;
END;
$$;


SELECT ps_enregistrer_emprunt(200, '9782253006638');

-- Enregistre la restitution d'un emprunt actif à la date du jour et son état.
-- Le trigger de restitution active la prochaine réservation en attente; la fonction
-- appelle également ps_activer_reservation_ouvrage après la mise à jour.
 
CREATE OR REPLACE FUNCTION ps_enregistrer_restitution(p_date_emprunt date, p_numero_abonne integer, p_isbn character, p_etat_restitution etat_ouvrage) RETURNS emprunt LANGUAGE plpgsql AS $$
DECLARE
    v_emprunt emprunt%ROWTYPE;
BEGIN
    UPDATE emprunt
    SET date_retour_effective = CURRENT_DATE,
        etat_restitution = p_etat_restitution
    WHERE date_emprunt = p_date_emprunt
      AND emprunteur = p_numero_abonne
      AND isbn_emprunt = p_isbn
      AND date_retour_effective IS NULL
    RETURNING * INTO v_emprunt;

    IF v_emprunt.isbn_emprunt IS NULL THEN
        RAISE EXCEPTION 'Emprunt actif introuvable';
    END IF;

    PERFORM ps_activer_reservation_ouvrage(p_isbn);

    RETURN v_emprunt;
END;
$$;

-- Crée un message non envoyé (envoye = false) pour chaque emprunt non rendu dont
-- la date de retour maximale est inférieure ou égale à p_date_limite. Retourne
-- le nombre de messages créés; aucun envoi d'e-mail n'est effectué ici.

CREATE OR REPLACE FUNCTION ps_relancer_retardataire(p_date_limite date) RETURNS integer LANGUAGE plpgsql AS $$
DECLARE
    v_nb integer := 0;
BEGIN
    INSERT INTO message (date_envoi, message, adresse_mail_destinataire, envoye)
    SELECT
        now(),
        'Votre emprunt de l''ouvrage ' || e.isbn_emprunt
            || ' devait etre restitue avant le '
            || to_char(e.date_retour_max, 'DD/MM/YYYY') || '.',
        a.mail,
        false
    FROM emprunt e
    JOIN abonne a ON a.numero = e.emprunteur
    WHERE e.date_retour_effective IS NULL
      AND e.date_retour_max <= p_date_limite;

    GET DIAGNOSTICS v_nb = ROW_COUNT;
    RETURN v_nb;
END;
$$;

-- Recherche avec filtres optionnels : titre et auteur en correspondance partielle
-- insensible à la casse, année de publication et genre en correspondance exacte.

CREATE OR REPLACE FUNCTION ps_rechercher_ouvrage(p_titre_contient character varying DEFAULT NULL, p_nom_auteur_contient character varying DEFAULT NULL, p_annee_parution integer DEFAULT NULL, p_genre_exact character varying DEFAULT NULL) RETURNS TABLE (isbn character,
                                                                                                                                                                                                                                                                 titre character varying, date_publication date, code_genre character,
                                                                                                                                                                                                                                                                                                                            etat etat_ouvrage,
                                                                                                                                                                                                                                                                                                                            present_stock boolean) LANGUAGE sql STABLE AS $$
    SELECT DISTINCT
        o.isbn,
        o.titre,
        o.date_publication,
        o.code_genre,
        o.etat,
        o.present_stock
    FROM ouvrage o
    LEFT JOIN contribution_auteur ca ON ca.isbn_contrib = o.isbn
    LEFT JOIN auteur a ON a.id_auteur = ca.id_auteur
    LEFT JOIN genre g ON g.code_genre = o.code_genre
    WHERE (p_titre_contient IS NULL
           OR o.titre ILIKE '%' || p_titre_contient || '%')
      AND (p_nom_auteur_contient IS NULL
           OR a.nom_auteur ILIKE '%' || p_nom_auteur_contient || '%')
      AND (p_annee_parution IS NULL
           OR EXTRACT(YEAR FROM o.date_publication) = p_annee_parution)
      AND (p_genre_exact IS NULL
           OR g.genre = p_genre_exact);
$$;

-- Après insertion d'un emprunt, passe à HONOREE la réservation ACTIVE du même
-- ouvrage si l'emprunteur en est le réservataire.

CREATE OR REPLACE FUNCTION trg_emprunt_reservation() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    UPDATE reservation
    SET statut_reservation = 'HONOREE',
        date_retrait_effectif = COALESCE(date_retrait_effectif, CURRENT_DATE)
    WHERE isbn_reservation = NEW.isbn_emprunt
      AND reserveur = NEW.emprunteur
      AND statut_reservation = 'ACTIVE';

    RETURN NEW;
END;
$$;


DROP TRIGGER IF EXISTS emprunt_reservation_trg ON emprunt;


CREATE TRIGGER emprunt_reservation_trg AFTER
INSERT ON emprunt
FOR EACH ROW EXECUTE FUNCTION trg_emprunt_reservation();

-- À la restitution d'un emprunt, tente d'activer la réservation EN_ATTENTE la plus
-- ancienne de l'ouvrage si aucune réservation ACTIVE n'existe.

CREATE OR REPLACE FUNCTION trg_restitution_reservation() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF OLD.date_retour_effective IS NULL
       AND NEW.date_retour_effective IS NOT NULL
    THEN
        PERFORM ps_activer_reservation_ouvrage(NEW.isbn_emprunt);
    END IF;

    RETURN NEW;
END;
$$;


DROP TRIGGER IF EXISTS restitution_reservation_trg ON emprunt;


CREATE TRIGGER restitution_reservation_trg AFTER
UPDATE OF date_retour_effective ON emprunt
FOR EACH ROW EXECUTE FUNCTION trg_restitution_reservation();