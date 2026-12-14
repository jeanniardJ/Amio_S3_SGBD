-- Active: 1794902618134@@127.0.0.1@5432@bib2001
-- ============ GENRE ============
INSERT INTO genre (code_genre, genre) VALUES
('TEC', 'Technologie');

-- ============ OUVRAGE ============
INSERT INTO ouvrage (isbn, titre, date_publication, code_genre) VALUES
('9782070421212', 'L''Étranger', '1942-02-01', 'ROM'),
('9782070360024', 'Le Petit Prince', '1943-04-06', 'ROM'),
('9782266129630', '1984', '1949-06-08', 'SF'),
('9782266324244', 'Dune', '1965-08-01', 'SF'),
('9782020084113', 'Les Misérables', '1862-04-01', 'ROM'),
('9782081214381', 'Sapiens : Une brève histoire de l''humanité', '2011-05-01', 'HIS'),
('9782253006638', 'Le Comte de Monte-Cristo', '1844-01-01', 'ROM'),
('9782330052626', 'Clean Code', '2008-01-01', 'TEC');

SELECT * FROM ouvrage WHERE isbn = '9782020084113';

UPDATE ouvrage SET present_stock = false WHERE isbn = '9782020084113';

SELECT * FROM ouvrage WHERE isbn = '9782020084113';

INSERT into contribution_auteur VALUES ('9782020084113', 35, 'Relecture');

SELECT * FROM contribution_auteur WHERE isbn_contrib = '9782020084113';

-- ============ EMPRUNT ============
INSERT INTO emprunt (date_emprunt, isbn_emprunt, emprunteur, date_retour_max, date_retour_effective, etat_restitution) VALUES
('2024-11-01', '9782070421212', 1, '2024-12-01', NULL, NULL),
('2024-10-15', '9782266129630', 2, '2024-11-15', '2024-11-10', 'UTILISE'),
('2024-11-20', '9782020084113', 3, '2024-12-20', NULL, NULL),
('2024-09-01', '9782266324244', 4, '2024-10-01', '2024-09-28', 'ABIME'),
('2024-11-25', '9782081214381', 5, '2024-12-25', NULL, NULL);

-- ============ RESERVATION ============
INSERT INTO reservation (reserveur, isbn_reservation, date_demande_reservation, date_retrait_max) VALUES
(1, '9782266324244', '2024-11-28', '2024-12-05'),
(2, '9782020084113', '2024-12-01', '2024-12-08'),
(5, '9782070421212', '2024-12-03', '2024-12-10');   