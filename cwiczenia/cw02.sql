-- Cwiczenie 2

-- I. Usuniecie tabel

DROP TABLE job_history CASCADE CONSTRAINTS PURGE;
DROP TABLE employees   CASCADE CONSTRAINTS PURGE;
DROP TABLE departments CASCADE CONSTRAINTS PURGE;
DROP TABLE jobs        CASCADE CONSTRAINTS PURGE;
DROP TABLE locations   CASCADE CONSTRAINTS PURGE;
DROP TABLE countries   CASCADE CONSTRAINTS PURGE;
DROP TABLE regions     CASCADE CONSTRAINTS PURGE;
DROP TABLE job_grades  CASCADE CONSTRAINTS PURGE;
DROP TABLE products    CASCADE CONSTRAINTS PURGE;
DROP TABLE sales       CASCADE CONSTRAINTS PURGE;


-- II. Kopia tabel z HR + klucze

CREATE TABLE regions     AS SELECT * FROM hr.regions;
CREATE TABLE countries   AS SELECT * FROM hr.countries;
CREATE TABLE locations   AS SELECT * FROM hr.locations;
CREATE TABLE departments AS SELECT * FROM hr.departments;
CREATE TABLE jobs        AS SELECT * FROM hr.jobs;
CREATE TABLE employees   AS SELECT * FROM hr.employees;
CREATE TABLE job_history AS SELECT * FROM hr.job_history;
CREATE TABLE job_grades  AS SELECT * FROM hr.job_grades;
CREATE TABLE products    AS SELECT * FROM hr.products;
CREATE TABLE sales       AS SELECT * FROM hr.sales;

ALTER TABLE regions     ADD CONSTRAINT reg_pk   PRIMARY KEY (region_id);
ALTER TABLE countries   ADD CONSTRAINT cou_pk   PRIMARY KEY (country_id);
ALTER TABLE locations   ADD CONSTRAINT loc_pk   PRIMARY KEY (location_id);
ALTER TABLE departments ADD CONSTRAINT dept_pk  PRIMARY KEY (department_id);
ALTER TABLE jobs        ADD CONSTRAINT job_pk   PRIMARY KEY (job_id);
ALTER TABLE employees   ADD CONSTRAINT emp_pk   PRIMARY KEY (employee_id);
ALTER TABLE employees   ADD CONSTRAINT emp_email_uk UNIQUE (email);
ALTER TABLE job_history ADD CONSTRAINT jhist_pk PRIMARY KEY (employee_id, start_date);
ALTER TABLE job_grades  ADD CONSTRAINT grade_pk PRIMARY KEY (grade);
ALTER TABLE products    ADD CONSTRAINT prod_pk  PRIMARY KEY (product_id);
ALTER TABLE sales       ADD CONSTRAINT sale_pk  PRIMARY KEY (sale_id);

ALTER TABLE countries   ADD CONSTRAINT cou_reg_fk    FOREIGN KEY (region_id)     REFERENCES regions(region_id);
ALTER TABLE locations   ADD CONSTRAINT loc_cou_fk    FOREIGN KEY (country_id)    REFERENCES countries(country_id);
ALTER TABLE departments ADD CONSTRAINT dept_loc_fk   FOREIGN KEY (location_id)   REFERENCES locations(location_id);
ALTER TABLE departments ADD CONSTRAINT dept_mgr_fk   FOREIGN KEY (manager_id)    REFERENCES employees(employee_id);
ALTER TABLE employees   ADD CONSTRAINT emp_job_fk    FOREIGN KEY (job_id)        REFERENCES jobs(job_id);
ALTER TABLE employees   ADD CONSTRAINT emp_dept_fk   FOREIGN KEY (department_id) REFERENCES departments(department_id);
ALTER TABLE employees   ADD CONSTRAINT emp_mgr_fk    FOREIGN KEY (manager_id)    REFERENCES employees(employee_id);
ALTER TABLE job_history ADD CONSTRAINT jhist_emp_fk  FOREIGN KEY (employee_id)   REFERENCES employees(employee_id);
ALTER TABLE job_history ADD CONSTRAINT jhist_job_fk  FOREIGN KEY (job_id)        REFERENCES jobs(job_id);
ALTER TABLE job_history ADD CONSTRAINT jhist_dept_fk FOREIGN KEY (department_id) REFERENCES departments(department_id);
ALTER TABLE sales       ADD CONSTRAINT sale_emp_fk   FOREIGN KEY (employee_id)   REFERENCES employees(employee_id);
ALTER TABLE sales       ADD CONSTRAINT sale_prod_fk  FOREIGN KEY (product_id)    REFERENCES products(product_id);


-- III. Zapytania

-- 1.
SELECT last_name || ' ' || salary AS wynagrodzenie
FROM employees
WHERE department_id IN (20, 50)
  AND salary BETWEEN 2000 AND 7000
ORDER BY last_name;


-- 2. (kolumna podana przez uzytkownika, np. salary albo job_id)
SELECT hire_date, last_name, &&kolumna
FROM employees
WHERE manager_id IS NOT NULL
  AND EXTRACT(YEAR FROM hire_date) = 2005
ORDER BY &kolumna;

UNDEFINE kolumna


-- 3. (czesc imienia podana przez uzytkownika)
SELECT first_name || ' ' || last_name AS imie_nazwisko, salary, phone_number
FROM employees
WHERE SUBSTR(last_name, 3, 1) = 'e'
  AND UPPER(first_name) LIKE '%' || UPPER('&czesc_imienia') || '%'
ORDER BY 1 DESC, 2 ASC;


-- 4.
SELECT first_name, last_name,
       ROUND(MONTHS_BETWEEN(SYSDATE, hire_date)) AS liczba_miesiecy,
       CASE
           WHEN ROUND(MONTHS_BETWEEN(SYSDATE, hire_date)) < 150 THEN salary * 0.1
           WHEN ROUND(MONTHS_BETWEEN(SYSDATE, hire_date)) < 200 THEN salary * 0.2
           ELSE salary * 0.3
       END AS wysokosc_dodatku
FROM employees
ORDER BY liczba_miesiecy;


-- 5.
SELECT department_id,
       SUM(salary) AS suma_zarobkow,
       ROUND(AVG(salary)) AS srednia_zarobkow
FROM employees
WHERE department_id IS NOT NULL
GROUP BY department_id
HAVING MIN(salary) > 5000;


-- 6.
SELECT e.last_name, e.department_id, d.department_name, e.job_id
FROM employees e
JOIN departments d ON d.department_id = e.department_id
JOIN locations l ON l.location_id = d.location_id
WHERE l.city = 'Toronto';


-- 7. Wspolpracownicy = osoby z tego samego departamentu
SELECT j.first_name || ' ' || j.last_name AS jennifer,
       w.first_name || ' ' || w.last_name AS wspolpracownik
FROM employees j
JOIN employees w ON w.department_id = j.department_id
                AND w.employee_id <> j.employee_id
WHERE j.first_name = 'Jennifer'
ORDER BY jennifer, wspolpracownik;


-- 8.
SELECT d.department_id, d.department_name
FROM departments d
WHERE NOT EXISTS (SELECT 1
                  FROM employees e
                  WHERE e.department_id = d.department_id)
ORDER BY d.department_id;


-- 9.
SELECT e.first_name, e.last_name, e.job_id, d.department_name, e.salary, g.grade
FROM employees e
LEFT JOIN departments d ON d.department_id = e.department_id
JOIN job_grades g ON e.salary BETWEEN g.min_salary AND g.max_salary
ORDER BY e.last_name;


-- 10.
SELECT first_name, last_name, salary
FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees)
ORDER BY salary DESC;


-- 11.
SELECT employee_id, first_name, last_name
FROM employees
WHERE department_id IN (SELECT department_id
                        FROM employees
                        WHERE LOWER(last_name) LIKE '%u%')
ORDER BY employee_id;


-- 12.
SELECT first_name, last_name, hire_date,
       ROUND(MONTHS_BETWEEN(SYSDATE, hire_date)) AS miesiecy_pracy
FROM employees
WHERE MONTHS_BETWEEN(SYSDATE, hire_date) > (SELECT AVG(MONTHS_BETWEEN(SYSDATE, hire_date))
                                            FROM employees)
ORDER BY hire_date;


-- 13.
SELECT d.department_name,
       COUNT(e.employee_id) AS liczba_pracownikow,
       ROUND(AVG(e.salary), 2) AS srednie_wynagrodzenie
FROM departments d
JOIN employees e ON e.department_id = d.department_id
GROUP BY d.department_name
ORDER BY liczba_pracownikow DESC;


-- 14. Mniej niz ktorykolwiek z IT, czyli mniej niz najmniej zarabiajacy w IT
SELECT first_name, last_name, salary
FROM employees
WHERE salary < ALL (SELECT e.salary
                    FROM employees e
                    JOIN departments d ON d.department_id = e.department_id
                    WHERE d.department_name = 'IT')
ORDER BY salary;


-- 15.
SELECT d.department_id, d.department_name
FROM departments d
WHERE EXISTS (SELECT 1
              FROM employees e
              WHERE e.department_id = d.department_id
                AND e.salary > (SELECT AVG(salary) FROM employees))
ORDER BY d.department_id;


-- 16.
SELECT j.job_id, j.job_title, ROUND(AVG(e.salary), 2) AS srednie_zarobki
FROM jobs j
JOIN employees e ON e.job_id = j.job_id
GROUP BY j.job_id, j.job_title
ORDER BY srednie_zarobki DESC
FETCH FIRST 5 ROWS ONLY;


-- 17.
SELECT r.region_name,
       COUNT(DISTINCT c.country_id) AS liczba_krajow,
       COUNT(e.employee_id) AS liczba_pracownikow
FROM regions r
LEFT JOIN countries c ON c.region_id = r.region_id
LEFT JOIN locations l ON l.country_id = c.country_id
LEFT JOIN departments d ON d.location_id = l.location_id
LEFT JOIN employees e ON e.department_id = d.department_id
GROUP BY r.region_name
ORDER BY r.region_name;


-- 18.
SELECT e.first_name, e.last_name, e.salary,
       m.last_name AS menedzer, m.salary AS pensja_menedzera
FROM employees e
JOIN employees m ON m.employee_id = e.manager_id
WHERE e.salary > m.salary;


-- 19.
SELECT TO_CHAR(hire_date, 'MM') AS miesiac,
       COUNT(*) AS liczba_pracownikow
FROM employees
GROUP BY TO_CHAR(hire_date, 'MM')
ORDER BY miesiac;


-- 20.
SELECT d.department_name, ROUND(AVG(e.salary), 2) AS srednie_wynagrodzenie
FROM departments d
JOIN employees e ON e.department_id = d.department_id
GROUP BY d.department_name
ORDER BY srednie_wynagrodzenie DESC
FETCH FIRST 3 ROWS ONLY;
