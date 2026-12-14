-- Procédure stoker de type fonction
-- CREATE FUNCTION mouvement (IN compte_origine CHARACTER VARYING, IN compte_destination CHARACTER VARYING, IN montant DOUBLE PRECISION) RETURNS DOUBLE PRECISION AS '
-- UPDATE compte SET solde = solde - $3 WHERE numero = compte_origine;
-- UPDATE comptee SET solde = solde + $3 WHERE numero = compte_destination;
-- SELECT solde FROM compte WHERE numero = compte_destination;
-- '
-- LANGUAGE SQL;

-- SELECT mouvement('C1', 'C2', 100);

-- CREATE FUNCTION mouvement(compte_origine VARCHAR, compte_destination VARCHAR, montant DOUBLE PRECISION) RETURNS DOUBLE PRECISION AS $$
-- UPDATE compte SET solde = solde - montant WHERE numero = compte_origine;
-- UPDATE compte SET solde = solde + montant WHERE numero = compte_destination;
-- SELECT solde FROM compte WHERE numero = compte_destination;
-- $$ LANGUAGE SQL;

-- CREATE PROCEDURE mouvement(compte_origine VARCHAR, compte_destination VARCHAR, montant DOUBLE PRECISION)
-- LANGUAGE SQL
-- AS $$
-- UPDATE compte SET solde = solde - montant WHERE numero = compte_origine;
-- UPDATE compte SET solde = solde + montant WHERE numero = compte_destination;
-- $$;

-- CALL mouvement('C1', 'C2', 100);

-- CREATE PROCEDURE mouvement(compte_origine VARCHAR, compte_destination VARCHAR, montant DOUBLE PRECISION)
-- LANGUAGE plpgsql
-- AS $$
-- BEGIN
-- UPDATE compte SET solde = solde - montant WHERE numero = compte_origine;
-- UPDATE compte SET solde = solde + montant WHERE numero = compte_destination;
-- END;
-- $$;

-- CALL mouvement('C1', 'C2', 100);