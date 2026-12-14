-- Active: 1794902618134@@127.0.0.1@5432@bib2000@public
INSERT INTO genre (codeGenre, genre) VALUES
('ROMAN',    'Roman'),
('SF',       'Science-Fiction'),
('POLICE',   'Policier'),
('JEUNESSE', 'Jeunesse'),
('FANT',     'Fantastique'),
('POESIE',   'Poésie'),
('BD',       'Bande dessinée');

-- ===================== auteur =====================
INSERT INTO auteur (idAuteur, nom, dateNaissance) VALUES
(1,  'Camus',        '1913-11-07'),
(2,  'Hugo',         '1802-01-26'),
(3,  'Verne',        '1828-02-08'),
(4,  'Christie',     '1890-09-15'),
(5,  'Simenon',      '1903-09-12'),
(6,  'Saint-Exupery','1900-06-29'),
(7,  'Asimov',       '1920-01-02'),
(8,  'Tolkien',      '1892-01-03'),
(9,  'Baudelaire',   '1821-04-09'),
(10, 'Tournier',     '1925-07-27');

-- ===================== ouvrage =====================
INSERT INTO ouvrage (isbn, titre, datePublication, presentStock, codeGenre) VALUES
('9782070360024', 'L''Etranger',                    '1942-02-01', true,  'ROMAN'),
('9782070413968', 'Les Miserables',                 '1862-04-01', true,  'ROMAN'),
('9782266325446', 'Vingt mille lieues sous les mers','1870-03-28', true,  'SF'),
('9782266171579', 'Le Meurtre de Roger Ackroyd',    '1926-01-01', true,  'POLICE'),
('9782266312149', 'Maigret et la Dame du Lac',      '1953-01-01', true,  'POLICE'),
('9782070413975', 'Le Petit Prince',                '1943-04-30', true,  'JEUNESSE'),
('9782070360307', 'Germinal',                       '1885-01-15', false, 'ROMAN'),
('9782266325453', 'Le Seigneur des Anneaux',        '1954-07-29', true,  'FANT'),
('9782266171586', 'Les Fleurs du Mal',              '1857-07-01', true,  'POESIE'),
('9782070414019', 'Le Roi des Aulnes',              '1970-01-01', true,  'ROMAN'),
('9782266325477', 'Astrix chez les Bretons',        '1971-01-01', true,  'BD'),
('9782070414026', 'Voyage au Centre de la Terre',   '1864-01-01', true,  'SF');

-- ===================== contribution =====================
INSERT INTO contribution (isbn, idAuteur, contribution) VALUES
('9782070360024', 1,  'Auteur principal'),
('9782070413968', 2,  'Auteur principal'),
('9782266325446', 3,  'Auteur principal'),
('9782266171579', 4,  'Auteur principal'),
('9782266312149', 5,  'Auteur principal'),
('9782070413975', 6,  'Auteur principal'),
('9782070360307', 2,  'Auteur principal'),
('9782266325453', 8,  'Auteur principal'),
('9782266171586', 9,  'Auteur principal'),
('9782070414019', 10, 'Auteur principal'),
('9782266325477', 10, 'Scenariste'),
('9782070414026', 3,  'Auteur principal');

-- ===================== Utilisateur =====================
INSERT INTO Utilisateur (login, motDePasse, nom, mail, role) VALUES
('admin',    'admin123',  'Dupont',  'admin@biblio.fr',   'admin'),
('marie.l',  'marie123',  'Lefebvre','marie.l@gmail.com', 'bibliotheque'),
('jean.m',   'jean1234',  'Martin',  'jean.m@outlook.fr', 'abonne'),
('claire.d', 'claire12',  'Dubois',  'claire.d@free.fr',  'abonne'),
('pierre.b', 'pierre12',  'Bernard', 'pierre.b@gmail.com','abonne'),
('sofia.k',  'sofia123',  'Kowalski','sofia.k@gmail.com', 'abonne'),
('lucas.t',  'lucas123',  'Thomas',  'lucas.t@yahoo.fr',  'abonne'),
('emma.r',   'emma1234',  'Rousseau','emma.r@orange.fr',  'abonne');

-- ===================== abonne =====================
INSERT INTO abonne (numero, nom, mail, prenom, motDePasse, telephone, dateInscription, actif, login) VALUES
(1, 'Martin',   'jean.m@outlook.fr', 'Jean',   'jean1234', '0612345678', '2025-09-01', true,  'jean.m'),
(2, 'Dubois',   'claire.d@free.fr',  'Claire', 'claire12', '0723456789', '2025-10-15', true,  'claire.d'),
(3, 'Bernard',  'pierre.b@gmail.com','Pierre', 'pierre12', '0698765432', '2026-01-10', false, 'pierre.b'),
(4, 'Kowalski', 'sofia.k@gmail.com', 'Sofia',  'sofia123', '0611223344', '2026-02-14', true,  'sofia.k'),
(5, 'Thomas',   'lucas.t@yahoo.fr',  'Lucas',  'lucas123', '0755667788', '2026-03-20', true,  'lucas.t'),
(6, 'Rousseau', 'emma.r@orange.fr',  'Emma',   'emma1234', '0633445566', '2026-05-08', true,  'emma.r');

-- ===================== reservation =====================
INSERT INTO reservation (numero, isbn, date_, dateRetraitMax) VALUES
(1, '9782266325446', '2026-11-20 10:30:00', '2026-11-27 10:30:00'),
(2, '9782070360024', '2026-12-01 14:00:00', '2026-12-08 14:00:00'),
(4, '9782266325453', '2026-12-08 09:00:00', '2026-12-15 09:00:00'),
(5, '9782070414019', '2026-12-09 11:30:00', '2026-12-16 11:30:00'),
(6, '9782266171586', '2026-12-10 14:00:00', '2026-12-17 14:00:00'),
(1, '9782266325477', '2026-12-11 10:00:00', '2026-12-18 10:00:00');

-- ===================== emprunt =====================
INSERT INTO emprunt (numero, isbn, date_, dateRetourMax, dateRetour, etatOuvrageEmp, etatOuvrageRes) VALUES
(1, '9782070413968', '2026-11-01 09:00:00', '2026-11-15 09:00:00', '2026-11-14 11:30:00', 'Neuf',     'Neuf');
INSERT INTO emprunt (numero, isbn, date_, dateRetourMax, dateRetour, etatOuvrageEmp, etatOuvrageRes) VALUES
(2, '9782266171579', '2026-11-10 15:00:00', '2026-11-24 15:00:00', NULL,                     'Neuf',     NULL);
INSERT INTO emprunt (numero, isbn, date_, dateRetourMax, dateRetour, etatOuvrageEmp, etatOuvrageRes) VALUES
(3, '9782070413975', '2026-10-01 10:00:00', '2026-10-15 10:00:00', '2026-10-20 16:00:00',   'Utilisé',  'Abimé');
INSERT INTO emprunt (numero, isbn, date_, dateRetourMax, dateRetour, etatOuvrageEmp, etatOuvrageRes) VALUES
(4, '9782070414026', '2026-10-15 09:30:00', '2026-10-29 09:30:00', '2026-11-01 15:00:00',   'Utilisé',  'Utilisé');
-- INSERT INTO emprunt (numero, isbn, date_, dateRetourMax, dateRetour, etatOuvrageEmp, etatOuvrageRes) VALUES
-- (5, '9782266325460', '2026-11-25 13:00:00', '2026-12-09 13:00:00', NULL,                     'Neuf',     NULL);
INSERT INTO emprunt (numero, isbn, date_, dateRetourMax, dateRetour, etatOuvrageEmp, etatOuvrageRes) VALUES
(6, '9782070360307', '2026-12-02 11:00:00', '2026-12-16 11:00:00', NULL,                     'Neuf',     NULL);   