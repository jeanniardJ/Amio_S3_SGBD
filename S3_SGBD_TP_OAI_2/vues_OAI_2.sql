-- Q1 - Créer une vue appelée EMP_VU comprenant le numéro d’employé, le nom, le numéro de département de la table EMP. Afficher le contenu de cette vue.

CREATE OR REPLACE VIEW EMP_VU AS
SELECT EMPNO, ENAME, DEPTNO
FROM EMP;

-- Q2 - En utilisant la vue EMP_VU, créer une requête pour afficher les noms et les numéros de département de tous les employés.

SELECT ENAME, DEPTNO
FROM EMP_VU;

-- Q3 - Créer une vue DEPT_VU montrant tous les départements avec le numéro de département, le nom du département, le nombre d’employés du département. Afficher le contenu de cette vue.

CREATE OR REPLACE VIEW DEPT_VU AS
SELECT D.DEPTNO, D.DNAME, COUNT(E.EMPNO) AS NB_EMPLOYEES
FROM DEPT D
LEFT JOIN EMP E ON D.DEPTNO = E.DEPTNO
GROUP BY D.DEPTNO, D.DNAME;

SELECT * FROM DEPT_VU;

-- Q4 - Créer une vue SALGRADE_VU montrant tous les employés avec leur numéro, leur nom, leur salaire, leur poste et leur grade. En utilisant la vue SALGRADE_VU, compter le nombre d’employés par grade.

CREATE OR REPLACE VIEW SALGRADE_VU AS
SELECT E.EMPNO, E.ENAME, E.SAL, E.JOB, S.GRADE
FROM EMP E
JOIN SALGRADE S ON E.SAL BETWEEN S.LOSAL AND S.HISAL;

SELECT GRADE, COUNT(EMPNO) AS NB_EMPLOYEES
FROM SALGRADE_VU
GROUP BY GRADE;

-- Q5 – Créer une vue DEPT20_VU qui contiendra le numéro, le nom et le numéro de département de tous les employés du département 20.Interdire de modifier la colonne numéro de département à partir de cette vue. Afficher le contenu de la vue DEPT20_VU. Tenter de modifier le numéro de département de l‘employé SMITH (nouvelle valeur 30).

CREATE OR REPLACE VIEW DEPT20_VU AS
SELECT EMPNO, ENAME, DEPTNO
FROM EMP
WHERE DEPTNO = 20;

SELECT * FROM DEPT20_VU;