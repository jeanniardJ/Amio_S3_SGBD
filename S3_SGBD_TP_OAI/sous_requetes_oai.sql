-- Active: 1794902618134@@127.0.0.1@5432@OAI

-------------------
-- Sous-requêtes --
-------------------

-- Q1 – Afficher le nom, la date d’embauche de tous les employés qui travaillent dans le même département que BLAKE (en excluant BLAKE).
SELECT ename, hiredate FROM emp WHERE deptno = (SELECT deptno FROM emp WHERE ename = 'BLAKE') AND ename <> 'BLAKE';
-- Q2 – Afficher le numéro et le nom de tous les employés qui ont un salaire supérieur à la moyenne. Trier les résultats par ordre de salaire décroissant.
SELECT empno, ename FROM emp;
-- Q3 – Ecrire une requête qui affichera le numéro et le nom de tous les employés qui travaillent avec une personne dont le nom contient un T (dans le même département).

-- Q4 – Afficher le nom, le numéro de département, le poste de tous les employés dont la localisation du département est DALLAS.

-- Q5 – Afficher le nom et le salaire de tous les employés dont KING est directement responsable.

-- Q6 – Afficher le numéro de département, le nom et le poste de tous les employés du département ventes : SALES.

-- Q7 – Modifier le requête de la question 3 pour afficher le numéro, le nom, le salaire de tous les employés dont le salaire est supérieur à la moyenne et qui travaillent avec une personne dont le nom contient un T.

-- Q8 – Déterminez le nombre de personnes ayant des subordonnés, sans en donner la liste. 
-- Contrainte : ne pas utiliser l'option DISTINCT dans la fonction COUNT.
