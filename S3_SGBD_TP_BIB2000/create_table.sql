-- Active: 1794902618134@@127.0.0.1@5432@bib2000@public

CREATE TYPE etatouvrage AS enum('Neuf', 'Utilisé', 'Abimé');

CREATE TABLE Utilisateur(
   login VARCHAR(20),
   motDePasse VARCHAR(20) NOT NULL,
   nom VARCHAR(20) NOT NULL,
   mail VARCHAR(50) NOT NULL,
   role VARCHAR(50) NOT NULL,
   PRIMARY KEY(login)
);

CREATE TABLE genre(
   codeGenre VARCHAR(13),
   genre VARCHAR(30) NOT NULL,
   PRIMARY KEY(codeGenre)
);

CREATE TABLE auteur(
   idAuteur INT,
   nom VARCHAR(20) NOT NULL,
   dateNaissance DATE NOT NULL,
   PRIMARY KEY(idAuteur)
);

CREATE TABLE abonne(
   numero SERIAL,
   nom VARCHAR(20) NOT NULL,
   mail VARCHAR(50) NOT NULL,
   prenom VARCHAR(20) NOT NULL,
   motDePasse VARCHAR(50) NOT NULL,
   telephone VARCHAR(10),
   dateInscription DATE NOT NULL DEFAULT NOW(),
   actif BOOLEAN NOT NULL DEFAULT TRUE,
   login VARCHAR(20) NOT NULL,
   PRIMARY KEY(numero),
   FOREIGN KEY(login) REFERENCES Utilisateur(login)
);

CREATE TABLE ouvrage(
   isbn VARCHAR(13),
   titre VARCHAR(50) NOT NULL,
   datePublication DATE NOT NULL,
   presentStock BOOLEAN NOT NULL DEFAULT true,
   codeGenre VARCHAR(13) NOT NULL,
   PRIMARY KEY(isbn),
   FOREIGN KEY(codeGenre) REFERENCES genre(codeGenre)
);

CREATE TABLE reservation(
   numero SERIAL,
   isbn VARCHAR(13),
   date_ TIMESTAMP,
   dateRetraitMax TIMESTAMP NOT NULL,
   PRIMARY KEY(numero, isbn, date_),
   FOREIGN KEY(numero) REFERENCES abonne(numero),
   FOREIGN KEY(isbn) REFERENCES ouvrage(isbn)
);

CREATE TABLE emprunt(
   numero SERIAL,
   isbn VARCHAR(13),
   date_ TIMESTAMP,
   dateRetourMax TIMESTAMP NOT NULL,
   dateRetour TIMESTAMP,
   etatOuvrageEmp etatouvrage NOT NULL,
   etatOuvrageRes etatouvrage,
   PRIMARY KEY(numero, isbn, date_),
   FOREIGN KEY(numero) REFERENCES abonne(numero),
   FOREIGN KEY(isbn) REFERENCES ouvrage(isbn)
);

CREATE TABLE contribution(
   isbn VARCHAR(13),
   idAuteur INT,
   contribution TEXT,
   PRIMARY KEY(isbn, idAuteur),
   FOREIGN KEY(isbn) REFERENCES ouvrage(isbn),
   FOREIGN KEY(idAuteur) REFERENCES auteur(idAuteur)
);

CREATE TABLE message(
   
);