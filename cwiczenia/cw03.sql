-- Cwiczenie 3 - widoki

-- 1.
CREATE VIEW v_wysokie_pensje AS
SELECT *
FROM employees
WHERE salary > 6000;

SELECT * FROM v_wysokie_pensje;

-- 2.
CREATE OR REPLACE VIEW v_wysokie_pensje AS
SELECT *
FROM employees
WHERE salary > 12000;

SELECT * FROM v_wysokie_pensje;

-- 3.
DROP VIEW v_wysokie_pensje;

-- 4.
CREATE OR REPLACE VIEW v_finance AS
SELECT e.employee_id, e.last_name, e.first_name
FROM employees e
WHERE e.department_id = (SELECT d.department_id
                         FROM departments d
                         WHERE d.department_name = 'Finance');

SELECT * FROM v_finance;

-- 5.
CREATE OR REPLACE VIEW v_pensje_5_12 AS
SELECT employee_id, last_name, first_name, salary, job_id, email, hire_date
FROM employees
WHERE salary BETWEEN 5000 AND 12000;

SELECT * FROM v_pensje_5_12;

-- 6. Operacje przez widoki

-- a) dodawanie
-- przez v_finance sie nie da - w widoku brakuje kolumn NOT NULL (email, hire_date, job_id)
INSERT INTO v_finance (employee_id, last_name, first_name)
VALUES (300, 'Zielinski', 'Adam');
-- ORA-01400: cannot insert NULL into ("EMPLOYEES"."EMAIL")

-- przez v_pensje_5_12 sie da, bo sa wszystkie wymagane kolumny
INSERT INTO v_pensje_5_12 (employee_id, last_name, first_name, salary, job_id, email, hire_date)
VALUES (300, 'Zielinski', 'Adam', 7000, 'IT_PROG', 'AZIELINSKI', SYSDATE);

SELECT * FROM employees WHERE employee_id = 300;

-- b) edycja
UPDATE v_pensje_5_12
SET salary = 7500
WHERE employee_id = 300;

UPDATE v_finance
SET first_name = 'Daniel'
WHERE employee_id = 109;

SELECT * FROM v_finance;

-- c) usuwanie
DELETE FROM v_pensje_5_12
WHERE employee_id = 300;

SELECT * FROM employees WHERE employee_id = 300;

-- wniosek: przez proste widoki (jedna tabela, bez grupowania) mozna dodawac,
-- edytowac i usuwac, o ile przy INSERT widok zawiera kolumny NOT NULL

ROLLBACK;

-- 7.
CREATE OR REPLACE VIEW v_dzialy_stat AS
SELECT d.department_id,
       d.department_name,
       COUNT(e.employee_id) AS liczba_pracownikow,
       ROUND(AVG(e.salary), 2) AS srednia_pensja,
       MAX(e.salary) AS max_pensja
FROM departments d
JOIN employees e ON e.department_id = d.department_id
GROUP BY d.department_id, d.department_name
HAVING COUNT(e.employee_id) >= 4;

SELECT * FROM v_dzialy_stat;

-- a) nie da sie - widok z GROUP BY i funkcjami agregujacymi nie jest modyfikowalny
INSERT INTO v_dzialy_stat (department_id, department_name, liczba_pracownikow, srednia_pensja, max_pensja)
VALUES (999, 'Test', 5, 5000, 8000);
-- ORA-01779: cannot modify a column which maps to a non key-preserved table

-- 8. Widok z WITH CHECK OPTION (pensje 5000 - 12000)
CREATE OR REPLACE VIEW v_pensje_5_12_check AS
SELECT employee_id, last_name, first_name, salary, job_id, email, hire_date
FROM employees
WHERE salary BETWEEN 5000 AND 12000
WITH CHECK OPTION;

-- i) pensja w przedziale - dziala
INSERT INTO v_pensje_5_12_check (employee_id, last_name, first_name, salary, job_id, email, hire_date)
VALUES (301, 'Mazur', 'Ewa', 8000, 'SA_REP', 'EMAZUR', SYSDATE);

-- ii) pensja powyzej 12000 - blad
INSERT INTO v_pensje_5_12_check (employee_id, last_name, first_name, salary, job_id, email, hire_date)
VALUES (302, 'Krawczyk', 'Jan', 15000, 'SA_REP', 'JKRAWCZYK', SYSDATE);
-- ORA-01402: view WITH CHECK OPTION where-clause violation

ROLLBACK;

-- 9.
CREATE MATERIALIZED VIEW v_managerowie
BUILD IMMEDIATE
REFRESH COMPLETE ON DEMAND
AS
SELECT e.employee_id, e.first_name, e.last_name, d.department_name
FROM employees e
LEFT JOIN departments d ON d.department_id = e.department_id
WHERE e.employee_id IN (SELECT manager_id
                        FROM employees
                        WHERE manager_id IS NOT NULL);

SELECT * FROM v_managerowie;

-- odswiezenie: EXEC DBMS_MVIEW.REFRESH('V_MANAGEROWIE');

-- 10.
CREATE OR REPLACE VIEW v_najlepiej_oplacani AS
SELECT employee_id, first_name, last_name, salary
FROM employees
ORDER BY salary DESC
FETCH FIRST 10 ROWS ONLY;

SELECT * FROM v_najlepiej_oplacani;
