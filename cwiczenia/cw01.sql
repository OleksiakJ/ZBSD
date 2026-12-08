-- Cwiczenie 1

-- 1. Tworzenie tabel

CREATE TABLE regions (
    region_id   NUMBER(4)    PRIMARY KEY,
    region_name VARCHAR2(30)
);

CREATE TABLE countries (
    country_id   CHAR(2)      PRIMARY KEY,
    country_name VARCHAR2(50),
    region_id    NUMBER(4)
);

CREATE TABLE locations (
    location_id    NUMBER(6)    PRIMARY KEY,
    street_address VARCHAR2(60),
    postal_code    VARCHAR2(12),
    city           VARCHAR2(40) NOT NULL
);

CREATE TABLE departments (
    department_id   NUMBER(4)    PRIMARY KEY,
    department_name VARCHAR2(40) NOT NULL,
    manager_id      NUMBER(6),
    location_id     NUMBER(6)
);

CREATE TABLE jobs (
    job_id     VARCHAR2(10) PRIMARY KEY,
    job_title  VARCHAR2(40) NOT NULL,
    min_salary NUMBER(8,2),
    max_salary NUMBER(8,2)
);

CREATE TABLE employees (
    employee_id  NUMBER(6)    PRIMARY KEY,
    first_name   VARCHAR2(30),
    last_name    VARCHAR2(30) NOT NULL,
    email        VARCHAR2(50) NOT NULL UNIQUE,
    phone_number VARCHAR2(20),
    hire_date    DATE         NOT NULL,
    job_id       VARCHAR2(10) NOT NULL,
    salary       NUMBER(8,2)
);

CREATE TABLE job_history (
    employee_id   NUMBER(6),
    start_date    DATE,
    end_date      DATE NOT NULL,
    job_id        VARCHAR2(10) NOT NULL,
    department_id NUMBER(4),
    CONSTRAINT job_history_pk PRIMARY KEY (employee_id, start_date)
);

-- brakujace kolumny dodane przez ALTER TABLE
ALTER TABLE locations ADD (
    state_province VARCHAR2(30),
    country_id     CHAR(2)
);

ALTER TABLE employees ADD (
    commission_pct NUMBER(2,2),
    manager_id     NUMBER(6),
    department_id  NUMBER(4)
);

-- klucze obce
ALTER TABLE countries   ADD CONSTRAINT countries_reg_fk  FOREIGN KEY (region_id)     REFERENCES regions(region_id);
ALTER TABLE locations   ADD CONSTRAINT locations_c_fk    FOREIGN KEY (country_id)    REFERENCES countries(country_id);
ALTER TABLE departments ADD CONSTRAINT dept_loc_fk       FOREIGN KEY (location_id)   REFERENCES locations(location_id);
ALTER TABLE departments ADD CONSTRAINT dept_mgr_fk       FOREIGN KEY (manager_id)    REFERENCES employees(employee_id);
ALTER TABLE employees   ADD CONSTRAINT emp_job_fk        FOREIGN KEY (job_id)        REFERENCES jobs(job_id);
ALTER TABLE employees   ADD CONSTRAINT emp_dept_fk       FOREIGN KEY (department_id) REFERENCES departments(department_id);
ALTER TABLE employees   ADD CONSTRAINT emp_manager_fk    FOREIGN KEY (manager_id)    REFERENCES employees(employee_id);
ALTER TABLE job_history ADD CONSTRAINT jhist_emp_fk      FOREIGN KEY (employee_id)   REFERENCES employees(employee_id);
ALTER TABLE job_history ADD CONSTRAINT jhist_job_fk      FOREIGN KEY (job_id)        REFERENCES jobs(job_id);
ALTER TABLE job_history ADD CONSTRAINT jhist_dept_fk     FOREIGN KEY (department_id) REFERENCES departments(department_id);

-- min_salary mniejsze od max_salary co najmniej o 2000
ALTER TABLE jobs ADD CONSTRAINT jobs_salary_chk CHECK (min_salary <= max_salary - 2000);


-- 2. Rekordy do JOBS

INSERT INTO jobs VALUES ('IT_PROG', 'Programista',          4000, 10000);
INSERT INTO jobs VALUES ('SA_REP',  'Przedstawiciel handl.', 3000,  8000);
INSERT INTO jobs VALUES ('AC_ACC',  'Ksiegowy',              3500,  7000);
INSERT INTO jobs VALUES ('HR_MAN',  'Kierownik kadr',        6000, 12000);

-- ten nie przejdzie przez CHECK (roznica tylko 1000)
-- INSERT INTO jobs VALUES ('TEST', 'Test', 5000, 6000);


-- 3. Rekordy do EMPLOYEES

INSERT INTO employees (employee_id, first_name, last_name, email, phone_number, hire_date, job_id, salary)
VALUES (1, 'Anna', 'Kowalska', 'AKOWALSKA', '501-111-222', DATE '2020-03-01', 'AC_ACC', 5500);

INSERT INTO employees (employee_id, first_name, last_name, email, phone_number, hire_date, job_id, salary)
VALUES (2, 'Piotr', 'Nowak', 'PNOWAK', '502-333-444', DATE '2021-06-15', 'SA_REP', 4200);

INSERT INTO employees (employee_id, first_name, last_name, email, phone_number, hire_date, job_id, salary)
VALUES (3, 'Marta', 'Wisniewska', 'MWISNIEWSKA', '503-555-666', DATE '2022-01-10', 'SA_REP', 3900);

INSERT INTO employees (employee_id, first_name, last_name, email, phone_number, hire_date, job_id, salary)
VALUES (4, 'Tomasz', 'Lewandowski', 'TLEWANDOWSKI', '504-777-888', DATE '2019-09-02', 'AC_ACC', 4800);

COMMIT;


-- 4. Zmiana managera dla pracownikow 2 i 3

UPDATE employees
SET manager_id = 1
WHERE employee_id IN (2, 3);


-- 5. +500 do min i max pensji jesli nazwa zawiera 'b' lub 's'

UPDATE jobs
SET min_salary = min_salary + 500,
    max_salary = max_salary + 500
WHERE LOWER(job_title) LIKE '%b%'
   OR LOWER(job_title) LIKE '%s%';

COMMIT;

SELECT * FROM jobs;


-- 6. Usuniecie stanowisk z max_salary > 9000
-- (IT_PROG i HR_MAN - nikt ich nie ma, wiec klucz obcy nie blokuje)

DELETE FROM jobs
WHERE max_salary > 9000;

COMMIT;


-- 7. Usuniecie tabeli i odzyskanie jej z kosza

DROP TABLE job_history;

SELECT object_name, original_name, droptime FROM recyclebin;

FLASHBACK TABLE job_history TO BEFORE DROP;

SELECT * FROM job_history;

-- po DROP TABLE ... PURGE tabela nie trafia do kosza i nie da sie jej tak odzyskac
