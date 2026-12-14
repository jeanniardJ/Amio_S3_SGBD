-- Réservation :
-- 4 états : en attente ou active, expirée, honorée, annulée

-- Cycle de vie :

-- Enregistrement:
-- - un abonné souhaite réserver un ouvrage qui n'est pas disponible. (état: en attente)
-- - un abonné souhaite réserver un ouvrage qui est disponible s'il n'y a pas de réservation active pour l'ouvrage. (état: active avec date de retrait max)
-- Règle : Un abonné ne peut pas avoir plus de 3 réservations (active ou en attente) sinon c'est une erreur

-- Sur restitution :
-- s'il existe une réservation en attente pour l'ouvrage restitué, la réservation en attente la plus vielle devient active
-- L'abonné réserveur doit être prévenu 

-- Si délai de retrait max d'une réservation active est dépassé :
-- la réservation passe de l'état active à expirée 
-- s'il existe une réservation en attente pour l'ouvrage restitué, la réservation en attente la plus vielle devient active

-- Si Emprunt par le réserveur de l'ouvrage réservé :
-- la réservation passe de l'état active à honorée

-- Si annulation par le réserveur de sa réservation en attente :
-- la réservation passe de l'état en attente à annulée


-- ===============================================================================================================================

-- Table message : 
-- date envoi
-- message
-- adresse mail destinataire



-- Relancer retardataire (restitution en retard):
-- PS_relancer_retardataire(date_limite)
-- création de message d'avertisement dans la table message

-- Ps_desactiver_abonne(numero_abonne)
-- Ps_reactiver_abonne(numero_abonne)

-- ps_enregistrer_emprunt(numero_abonne, isbn)
-- - contrôler disponibilité
-- - contrôler que abonné est actif
-- - enregistrer emprunt

-- ps_enregistrer restitution(dateEmprunt, numero_abonne, isbn, etatRestitution)


-- ps_ouvrage_est_disponible(isbn) : booleen // n'est pas emprunté
-- ps_ouvrage_est_reserve(isbn) : booleen // il existe une réservatio active pour l'ouvrage


-- ps_rechercher_ouvrage(titreContient, nomAuteurContient, anneeParution, genreExact) // ces paramètres sont optionnel
