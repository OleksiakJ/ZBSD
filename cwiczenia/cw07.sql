-- Cwiczenie 7 - funkcje
SET SERVEROUTPUT ON;

-- 1. Nazwa pracy dla id
CREATE OR REPLACE FUNCTION nazwa_pracy (
    p_job_id IN jobs.job_id%TYPE
) RETURN VARCHAR2
AS
    v_title jobs.job_title%TYPE;
BEGIN
    SELECT job_title
    INTO v_title
    FROM jobs
    WHERE job_id = p_job_id;

    RETURN v_title;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20001, 'Nie ma pracy o id ' || p_job_id);
END;
/

SELECT nazwa_pracy('IT_PROG') FROM dual;
SELECT nazwa_pracy('XX_BRAK') FROM dual;


-- 2. Roczne zarobki
CREATE OR REPLACE FUNCTION roczne_zarobki (
    p_employee_id IN employees.employee_id%TYPE
) RETURN NUMBER
AS
    v_salary employees.salary%TYPE;
    v_comm   employees.commission_pct%TYPE;
BEGIN
    SELECT salary, NVL(commission_pct, 0)
    INTO v_salary, v_comm
    FROM employees
    WHERE employee_id = p_employee_id;

    RETURN v_salary * 12 + v_salary * v_comm;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20002, 'Nie ma pracownika o id ' || p_employee_id);
END;
/

SELECT employee_id, last_name, salary, commission_pct, roczne_zarobki(employee_id) AS roczne
FROM employees
WHERE employee_id IN (100, 145, 150);


-- 3. Numer kierunkowy w nawiasie
CREATE OR REPLACE FUNCTION numer_kierunkowy (
    p_telefon IN VARCHAR2
) RETURN VARCHAR2
AS
BEGIN
    -- pierwsza grupa cyfr (moze byc z plusem) to numer kierunkowy
    RETURN REGEXP_REPLACE(TRIM(p_telefon), '^(\+?[0-9]+)', '(\1)');
END;
/

SELECT numer_kierunkowy('+48 601234567') FROM dual;
SELECT phone_number, numer_kierunkowy(phone_number) FROM employees WHERE ROWNUM <= 5;


-- 4. Pierwsza i ostatnia litera wielka, reszta mala
CREATE OR REPLACE FUNCTION pierwsza_ostatnia_wielka (
    p_tekst IN VARCHAR2
) RETURN VARCHAR2
AS
    v_dl NUMBER := LENGTH(p_tekst);
BEGIN
    IF p_tekst IS NULL THEN
        RETURN NULL;
    ELSIF v_dl = 1 THEN
        RETURN UPPER(p_tekst);
    END IF;

    RETURN UPPER(SUBSTR(p_tekst, 1, 1))
        || LOWER(SUBSTR(p_tekst, 2, v_dl - 2))
        || UPPER(SUBSTR(p_tekst, v_dl, 1));
END;
/

SELECT pierwsza_ostatnia_wielka('bazy DANYCH') FROM dual;
SELECT pierwsza_ostatnia_wielka('oracle') FROM dual;


-- 5. PESEL na date urodzenia
CREATE OR REPLACE FUNCTION pesel_data_urodzenia (
    p_pesel IN VARCHAR2
) RETURN VARCHAR2
AS
    v_rok     NUMBER;
    v_miesiac NUMBER;
    v_dzien   NUMBER;
    v_wiek    NUMBER;
BEGIN
    IF p_pesel IS NULL OR NOT REGEXP_LIKE(p_pesel, '^[0-9]{11}$') THEN
        RAISE_APPLICATION_ERROR(-20003, 'Niepoprawny PESEL: ' || p_pesel);
    END IF;

    v_rok     := TO_NUMBER(SUBSTR(p_pesel, 1, 2));
    v_miesiac := TO_NUMBER(SUBSTR(p_pesel, 3, 2));
    v_dzien   := TO_NUMBER(SUBSTR(p_pesel, 5, 2));

    -- do miesiaca dodaje sie 20 dla 2000-2099, 80 dla 1800-1899 itd.
    CASE
        WHEN v_miesiac BETWEEN 81 AND 92 THEN v_wiek := 1800; v_miesiac := v_miesiac - 80;
        WHEN v_miesiac BETWEEN 1  AND 12 THEN v_wiek := 1900;
        WHEN v_miesiac BETWEEN 21 AND 32 THEN v_wiek := 2000; v_miesiac := v_miesiac - 20;
        WHEN v_miesiac BETWEEN 41 AND 52 THEN v_wiek := 2100; v_miesiac := v_miesiac - 40;
        WHEN v_miesiac BETWEEN 61 AND 72 THEN v_wiek := 2200; v_miesiac := v_miesiac - 60;
        ELSE RAISE_APPLICATION_ERROR(-20003, 'Niepoprawny miesiac w PESEL: ' || p_pesel);
    END CASE;

    RETURN TO_CHAR(TO_DATE((v_wiek + v_rok) || '-' || v_miesiac || '-' || v_dzien, 'YYYY-MM-DD'), 'YYYY-MM-DD');
END;
/

-- 1985-04-15
SELECT pesel_data_urodzenia('85041512345') FROM dual;
-- 2002-07-08
SELECT pesel_data_urodzenia('02270812345') FROM dual;
-- blad
SELECT pesel_data_urodzenia('12345') FROM dual;


-- 6. Liczba pracownikow i departamentow w kraju
CREATE OR REPLACE FUNCTION kraj_statystyki (
    p_country_name IN countries.country_name%TYPE
) RETURN VARCHAR2
AS
    v_country_id countries.country_id%TYPE;
    v_pracownicy NUMBER;
    v_departamenty NUMBER;
BEGIN
    SELECT country_id
    INTO v_country_id
    FROM countries
    WHERE UPPER(country_name) = UPPER(p_country_name);

    SELECT COUNT(*)
    INTO v_departamenty
    FROM departments d
    JOIN locations l ON l.location_id = d.location_id
    WHERE l.country_id = v_country_id;

    SELECT COUNT(*)
    INTO v_pracownicy
    FROM employees e
    JOIN departments d ON d.department_id = e.department_id
    JOIN locations l ON l.location_id = d.location_id
    WHERE l.country_id = v_country_id;

    RETURN 'Pracownicy: ' || v_pracownicy || ', departamenty: ' || v_departamenty;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20004, 'Nie ma kraju o nazwie ' || p_country_name);
END;
/

SELECT kraj_statystyki('Canada') FROM dual;
SELECT kraj_statystyki('Germany') FROM dual;
SELECT kraj_statystyki('Polska') FROM dual;


-- 7. Identyfikator dostepu
CREATE OR REPLACE FUNCTION identyfikator_dostepu (
    p_employee_id IN employees.employee_id%TYPE
) RETURN VARCHAR2
AS
    v_imie     employees.first_name%TYPE;
    v_nazwisko employees.last_name%TYPE;
    v_telefon  VARCHAR2(30);
BEGIN
    SELECT first_name, last_name, REGEXP_REPLACE(phone_number, '[^0-9]', '')
    INTO v_imie, v_nazwisko, v_telefon
    FROM employees
    WHERE employee_id = p_employee_id;

    RETURN SUBSTR(v_nazwisko, 1, 3)
        || SUBSTR(v_telefon, -4)
        || SUBSTR(v_imie, 1, 1);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20005, 'Nie ma pracownika o id ' || p_employee_id);
END;
/

SELECT employee_id, first_name, last_name, phone_number, identyfikator_dostepu(employee_id) AS id_dostepu
FROM employees
WHERE ROWNUM <= 5;
