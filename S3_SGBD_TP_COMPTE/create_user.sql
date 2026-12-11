DROP ROLE biblio;
DROP ROLE usr_cnxauth;
DROP ROLE usr_abonne;
DROP ROLE usr_biblio;
DROP ROLE usr_gestionnaire;

CREATE ROLE usr_cnxauth LOGIN PASSWORD '132';
CREATE ROLE usr_gestionnaire LOGIN PASSWORD '132';
CREATE ROLE usr_biblio LOGIN PASSWORD '132';
CREATE ROLE usr_abonne LOGIN PASSWORD '132';

GRANT SELECT ON TABLE utilisateur TO usr_cnxauth;

CREATE ROLE role_geationnaire;
GRANT ALL ON TABLE utilisateur to role_geationnaire;
GRANT ALL ON TABLE ouvrage to role_geationnaire;
GRANT SELECT ON TABLE emprunt to role_geationnaire;