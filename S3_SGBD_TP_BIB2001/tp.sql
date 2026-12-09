
--====================
-- GERER OUVRAGES
--====================

--Création d'un nouvel ouvrage

insert into ouvrage (isbn, titre, date_publication, code_genre)
values  ('9780000005001', 'La fin du monde', '2000-12-31', 'SF');

select * from ouvrage where isbn = '9780000005001';

-- Ajouter des contributeurs à l'ouvrage
insert into contribution_auteur  values('9780000005001', 225, 'Relecture');
insert into contribution_auteur  values('9780000005001', 240, 'Auteur principal');


-- Sortie du stock d'un ouvrage
update ouvrage set present_stock = false where isbn = '9780000004901';

select * from ouvrage where isbn = '9780000004901';


--====================
-- GERER ABONNES
--====================

-- créer un nouvel abonné

INSERT INTO abonne (mot_passe, nom, prenom, telephone, mail, cree_par) VALUES ('pass123', 'Blalba', 'Toto', 0616545646, 'abonne132@mail.fr', 'biblio02')

SELECT * FROM abonne WHERE mail = 'abonne132@mail.fr' AND nom = 'Blalba';

-- desactiver un abonnéexistant

UPDATE abonne SET actif = false WHERE numero = 132;

SELECT * FROM abonne WHERE numero = 132;

-- Metre à jour l'adresse mail d'un abonné

SELECT * FROM abonne WHERE nom = 'Blalba' AND prenom = 'Toto' AND mail = 'abonne132@mail.fr';

UPDATE abonne SET mail = 'abonne132954@mail.fr' WHERE nom = 'Blalba' AND prenom = 'Toto' AND mail = 'abonne132@mail.fr';

SELECT * FROM abonne WHERE mail = 'abonne132954@mail.fr';

--==========================
-- ENREGISTRER RESERVATION
--==========================

-- créer une réservation d'un ouvrage pour un abonné

INSERT INTO reservation VALUES (2001, 9780000000012);

SELECT * FROM reservation WHERE date_demande_reservation >= '2026-12-09';

SELECT * FROM reservation WHERE reserveur = 2001 ORDER BY date_demande_reservation;

-- rendre la réservation active quand l'ouvrage est restitué par l'abonné qui l'avait emprunté. ?
BEGIN;

UPDATE reservation set date_retrait_max = NOW() + INTERVAL '15 days'
WHERE isbn_reservation = '9780000000012' 
AND date_retrait_max = NULL 
AND date_demande_reservation = (SELECT min(date_demande_reservation) FROM reservation 
WHERE isbn_reservation = '9780000000012' AND date_retrait_max IS NULL);
ROLLBACK;

-- ajoute date_retrait_effectif pour les réservations

ALTER TABLE reservation ADD COLUMN date_retrait_effectif DATE;

-- épurer les réservations périmés qui n'ont pas donné lieu à un retrait effectif:

DELETE FROM reservation WHERE date_retrait_max < now() AND date_retrait_effectif IS NULL;

-- supprimer une réservation

BEGIN;
DELETE FROM reservation WHERE reserveur = 12 AND isbn_reservation = '9780000000012' AND date_demande_reservation = '2024-11-12';
SELECT * FROM reservation WHERE reserveur = 12 AND isbn_reservation = '9780000000012' AND date_demande_reservation = '2024-11-12';
ROLLBACK;

--=====================================
-- ENREGISTRER EMPRUNT et RESTITUION
--=====================================

SELECT e.* FROM emprunt e WHERE NOT EXISTS (SELECT 1 FROM emprunt e2 WHERE e2.isbn_emprunt = '9780000000110' AND e2.date_emprunt <= '2026-12-05' AND (e2.date_retour_effective IS NULL OR e2.date_retour_effective < '2026-12-05'));

-- tous les ouvrages disponibles au 05/12/2026

SELECT * FROM ouvrage 
WHERE isbn NOT IN (SELECT isbn_emprunt FROM emprunt 
WHERE date_emprunt <= '2026-12-05' 
AND (date_retour_effective IS NULL OR date_retour_effective > '2026-12-05'));

-- Enregistrer l'emprunt d'un ouvrage par un abonné
BEGIN;
INSERT INTO emprunt (isbn_emprunt, emprunteur, date_retour_max) VALUES ('9780000000101', 101, NOW() + INTERVAL '15 days');
ROLLBACK;
-- Enregistrer la restitution de cet ouvrage par l'abonné

UPDATE emprunt SET date_retour_effective = '2026-12-18', etat_restitution = 'ABIME' WHERE date_emprunt = '2026-12-05' AND isbn_emprunt = '9780000000101' AND emprunteur = 101;

--======================
--RECHERCHER DES OUVRAGES  
--======================
    
-- par nom auteur
SELECT DISTINCT ouvrage.* FROM ouvrage 
JOIN contribution_auteur ON isbn_contrib = isbn 
JOIN auteur ON auteur.id_auteur = contribution_auteur.id_auteur
WHERE nom_auteur LIKE '%Vincent%';
-- par genre
SELECT * FROM ouvrage 
JOIN genre ON genre.code_genre = ouvrage.code_genre
WHERE genre LIKE '%Art%';
-- par titre
SELECT * FROM ouvrage WHERE titre LIKE '%secret%';

-- par genre (qui sont disponibles : en stock et non empruntés)
SELECT DATE( NOW() );
SELECT isbn_emprunt FROM emprunt WHERE date_retour_effective >= DATE( NOW() );

SELECT * FROM ouvrage 
JOIN genre ON genre.code_genre = ouvrage.code_genre
WHERE genre.genre LIKE '%Art%' 
AND ouvrage.present_stock = true 
AND NOT EXISTS (
    SELECT 1 FROM emprunt 
    WHERE emprunt.isbn_emprunt = ouvrage.isbn 
    AND emprunt.date_retour_effective IS NULL
);
-- par année de parution et nom auteur
SELECT * FROM ouvrage WHERE DATE(date_publication) = '1945';
-- etc.


--=================================================
--CONSULTER HISTORIQUE DES EMPRUNTS D'UN ABONNE
--=================================================

-- historique d'une période

-- emprunts en cours d'un abonné

-- nombre d'emprunts en cours d'un abonné

-- ouvrages emrpuntés plusieurs fois par un même abonné


--=================================================
--RELANCER RETARDATAIRE
--=================================================

-- lister les ouvrages empruntés qui n'ont pas été restitués à temps

-- lister les ouvrages empruntés qui devront être restitués d'ici trois jours





 
 







