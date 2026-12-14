SET password_encryption = 'scram-sha-256';

DROP ROLE IF EXISTS usr_cnxauth;
DROP ROLE IF EXISTS usr_abonne;
DROP ROLE IF EXISTS usr_biblio;
DROP ROLE IF EXISTS usr_gestionnaire;

-- Rôle gestionnaire :
DROP ROLE IF EXISTS role_gestionnaire;
CREATE ROLE role_gestionnaire;
GRANT ALL ON TABLE ouvrage, auteur, contribution_auteur, genre, utilisateur TO role_gestionnaire;
GRANT SELECT ON TABLE emprunt TO role_gestionnaire;

-- Rôle bibliothécaire :
DROP ROLE IF EXISTS role_bibliotecaire;
CREATE ROLE role_bibliotecaire;
GRANT ALL ON TABLE emprunt, reservation, abonne TO role_bibliotecaire;

-- Rôle Abonne :
DROP ROLE IF EXISTS role_abonne;
CREATE ROLE role_abonne;
GRANT SELECT ON TABLE emprunt, reservation TO role_abonne;

-- Rôle Consultation ouvrages:
DROP ROLE IF EXISTS role_consultation;
CREATE ROLE role_consultation;
GRANT SELECT ON TABLE ouvrage, auteur, contribution_auteur, genre TO role_consultation;

CREATE ROLE usr_cnxauth LOGIN PASSWORD 'nouveau_mot_de_passe';
CREATE ROLE usr_gestionnaire LOGIN PASSWORD 'nouveau_mot_de_passe';
CREATE ROLE usr_biblio LOGIN PASSWORD 'nouveau_mot_de_passe';
CREATE ROLE usr_abonne LOGIN PASSWORD 'nouveau_mot_de_passe';

GRANT role_consultation TO usr_cnxauth;
GRANT role_abonne TO usr_abonne;
GRANT role_bibliothecaire TO usr_biblio;
GRANT role_gestionnaire TO usr_gestionnaire;

ALTER USER usr_abonne WITH PASSWORD 'nouveau_mot_de_passe';