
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

-- créerune réservation d'un ouvrage pour un abonné

INSERT INTO reservation VALUES (2001, 9780000000012, )

-- rendre la réservation active quand l'ouvrage est restitué par l'abonné qui l'avait emprunté. ?

-- Annuler une réservation

BEGIN;
DELETE FROM reservation WHERE reserveur = 12 AND isbn_reservation = '9780000000012' AND date_demande_reservation = '2024-11-12';
SELECT * FROM reservation WHERE reserveur = 12 AND isbn_reservation = '9780000000012' AND date_demande_reservation = '2024-11-12';
ROLLBACK;

--=====================================
-- ENREGISTRER EMPRUNT et RESTITUION
--=====================================

-- Enregistrer l'emprunt d'un ouvrage par un abonné
BEGIN;
INSERT INTO emprunt (isbn_emprunt, emprunteur, date_retour_max) VALUES ('9780000000101', 101, NOW() + INTERVAL '15 days');
ROLLBACK;
-- Enregistrer la restitution de cet ouvrage par l'abonné


--======================
--RECHERCHER DES OUVRAGES  
--======================

-- par nom auteur

-- par genre

-- par titre

-- par genre (qui sont disponibles : en stock et non empruntés)

-- par année de parution et nom auteur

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





 
 







