-- Cwiczenie 6 - procedury
SET SERVEROUTPUT ON;

-- 1. Dodawanie stanowiska
CREATE OR REPLACE PROCEDURE dodaj_job (
    p_job_id    IN jobs.job_id%TYPE,
    p_job_title IN jobs.job_title%TYPE
) AS
BEGIN
    INSERT INTO jobs (job_id, job_title)
    VALUES (p_job_id, p_job_title);

    DBMS_OUTPUT.PUT_LINE('Dodano stanowisko ' || p_job_id);
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        DBMS_OUTPUT.PUT_LINE('Stanowisko ' || p_job_id || ' juz istnieje');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Blad: ' || SQLCODE || ' ' || SQLERRM);
END;
/

EXEC dodaj_job('IT_TEST', 'Tester oprogramowania');
EXEC dodaj_job('IT_TEST', 'Tester oprogramowania');
EXEC dodaj_job('ZA_DLUGIE_ID_123', 'Test');


-- 2. Zmiana job_title
-- UPDATE ktory nic nie zmieni nie rzuca bledu (SQLCODE = 0), wiec trzeba wlasny wyjatek
CREATE OR REPLACE PROCEDURE zmien_job_title (
    p_job_id    IN jobs.job_id%TYPE,
    p_job_title IN jobs.job_title%TYPE
) AS
    e_no_jobs_updated EXCEPTION;
BEGIN
    UPDATE jobs
    SET job_title = p_job_title
    WHERE job_id = p_job_id;

    IF SQL%ROWCOUNT = 0 THEN
        RAISE e_no_jobs_updated;
    END IF;

    DBMS_OUTPUT.PUT_LINE('Zmieniono nazwe stanowiska ' || p_job_id);
EXCEPTION
    WHEN e_no_jobs_updated THEN
        DBMS_OUTPUT.PUT_LINE('No Jobs updated - brak stanowiska ' || p_job_id);
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Blad: ' || SQLCODE || ' ' || SQLERRM);
END;
/

EXEC zmien_job_title('IT_TEST', 'Tester aplikacji');
EXEC zmien_job_title('XX_BRAK', 'Cokolwiek');


-- 3. Usuwanie stanowiska
CREATE OR REPLACE PROCEDURE usun_job (
    p_job_id IN jobs.job_id%TYPE
) AS
    e_no_jobs_deleted EXCEPTION;
    e_jest_uzywane    EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_jest_uzywane, -2292);
BEGIN
    DELETE FROM jobs
    WHERE job_id = p_job_id;

    IF SQL%ROWCOUNT = 0 THEN
        RAISE e_no_jobs_deleted;
    END IF;

    DBMS_OUTPUT.PUT_LINE('Usunieto stanowisko ' || p_job_id);
EXCEPTION
    WHEN e_no_jobs_deleted THEN
        DBMS_OUTPUT.PUT_LINE('No Jobs deleted - brak stanowiska ' || p_job_id);
    WHEN e_jest_uzywane THEN
        DBMS_OUTPUT.PUT_LINE('Nie mozna usunac ' || p_job_id || ' - sa przypisani pracownicy');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Blad: ' || SQLCODE || ' ' || SQLERRM);
END;
/

EXEC usun_job('IT_TEST');
EXEC usun_job('IT_TEST');
EXEC usun_job('IT_PROG');


-- 4. Zarobki i nazwisko pracownika
CREATE OR REPLACE PROCEDURE pobierz_pracownika (
    p_employee_id IN  employees.employee_id%TYPE,
    p_salary      OUT employees.salary%TYPE,
    p_last_name   OUT employees.last_name%TYPE
) AS
BEGIN
    SELECT salary, last_name
    INTO p_salary, p_last_name
    FROM employees
    WHERE employee_id = p_employee_id;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Nie ma pracownika o id ' || p_employee_id);
END;
/

DECLARE
    v_salary    employees.salary%TYPE;
    v_last_name employees.last_name%TYPE;
BEGIN
    pobierz_pracownika(101, v_salary, v_last_name);
    DBMS_OUTPUT.PUT_LINE(v_last_name || ' zarabia ' || v_salary);

    pobierz_pracownika(9999, v_salary, v_last_name);
END;
/


-- 5. Dodawanie pracownika
CREATE SEQUENCE pracownicy_seq START WITH 1000 INCREMENT BY 1;

CREATE OR REPLACE PROCEDURE dodaj_pracownika (
    p_first_name    IN employees.first_name%TYPE,
    p_last_name     IN employees.last_name%TYPE,
    p_salary        IN employees.salary%TYPE      DEFAULT 3000,
    p_email         IN employees.email%TYPE       DEFAULT NULL,
    p_phone_number  IN employees.phone_number%TYPE DEFAULT NULL,
    p_hire_date     IN employees.hire_date%TYPE   DEFAULT SYSDATE,
    p_job_id        IN employees.job_id%TYPE      DEFAULT 'IT_PROG',
    p_manager_id    IN employees.manager_id%TYPE  DEFAULT 103,
    p_department_id IN employees.department_id%TYPE DEFAULT 60
) AS
    e_za_wysoka_pensja EXCEPTION;
    v_id employees.employee_id%TYPE;
BEGIN
    IF p_salary > 20000 THEN
        RAISE e_za_wysoka_pensja;
    END IF;

    v_id := pracownicy_seq.NEXTVAL;

    INSERT INTO employees (employee_id, first_name, last_name, email, phone_number,
                           hire_date, job_id, salary, manager_id, department_id)
    VALUES (v_id, p_first_name, p_last_name,
            NVL(p_email, UPPER(SUBSTR(p_first_name, 1, 1) || p_last_name) || v_id),
            p_phone_number, p_hire_date, p_job_id, p_salary, p_manager_id, p_department_id);

    DBMS_OUTPUT.PUT_LINE('Dodano pracownika o id ' || v_id);
EXCEPTION
    WHEN e_za_wysoka_pensja THEN
        DBMS_OUTPUT.PUT_LINE('Wynagrodzenie ' || p_salary || ' jest wyzsze niz 20000');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Blad: ' || SQLCODE || ' ' || SQLERRM);
END;
/

EXEC dodaj_pracownika('Jan', 'Kowalski');
EXEC dodaj_pracownika('Anna', 'Nowak', 8000, p_job_id => 'SA_REP', p_department_id => 80, p_manager_id => 145);
EXEC dodaj_pracownika('Piotr', 'Bogaty', 25000);

SELECT employee_id, first_name, last_name, email, salary, job_id, department_id
FROM employees
WHERE employee_id >= 1000;


-- 6. Srednia zarobkow podwladnych managera
CREATE OR REPLACE PROCEDURE srednia_podwladnych (
    p_manager_id IN  employees.manager_id%TYPE,
    p_srednia    OUT NUMBER
) AS
BEGIN
    SELECT ROUND(AVG(salary), 2)
    INTO p_srednia
    FROM employees
    WHERE manager_id = p_manager_id;

    IF p_srednia IS NULL THEN
        DBMS_OUTPUT.PUT_LINE('Manager ' || p_manager_id || ' nie ma podwladnych');
    END IF;
END;
/

DECLARE
    v_srednia NUMBER;
BEGIN
    srednia_podwladnych(100, v_srednia);
    DBMS_OUTPUT.PUT_LINE('Srednia dla managera 100: ' || v_srednia);

    srednia_podwladnych(107, v_srednia);
END;
/


-- 7. Podwyzka w departamencie
CREATE OR REPLACE PROCEDURE podwyzka_departament (
    p_department_id IN departments.department_id%TYPE,
    p_procent       IN NUMBER
) AS
    e_brak_departamentu EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_brak_departamentu, -2291);

    v_ile       NUMBER;
    v_nowa      employees.salary%TYPE;
    v_zmienione NUMBER := 0;
BEGIN
    SELECT COUNT(*) INTO v_ile
    FROM departments
    WHERE department_id = p_department_id;

    IF v_ile = 0 THEN
        RAISE e_brak_departamentu;
    END IF;

    FOR r IN (SELECT e.employee_id, e.last_name, e.salary, j.min_salary, j.max_salary
              FROM employees e
              JOIN jobs j ON j.job_id = e.job_id
              WHERE e.department_id = p_department_id) LOOP

        v_nowa := ROUND(r.salary * (1 + p_procent / 100), 2);

        IF v_nowa BETWEEN r.min_salary AND r.max_salary THEN
            UPDATE employees
            SET salary = v_nowa
            WHERE employee_id = r.employee_id;
            v_zmienione := v_zmienione + 1;
        ELSE
            DBMS_OUTPUT.PUT_LINE(r.last_name || ': ' || v_nowa || ' poza widelkami '
                                 || r.min_salary || '-' || r.max_salary || ', bez zmian');
        END IF;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('Podwyzke dostalo ' || v_zmienione || ' pracownikow');
EXCEPTION
    WHEN e_brak_departamentu THEN
        DBMS_OUTPUT.PUT_LINE('ORA-02291: departament ' || p_department_id || ' nie istnieje');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Blad: ' || SQLCODE || ' ' || SQLERRM);
END;
/

EXEC podwyzka_departament(60, 10);
EXEC podwyzka_departament(9999, 10);
ROLLBACK;


-- 8. Przeniesienie pracownika
CREATE OR REPLACE PROCEDURE przenies_pracownika (
    p_employee_id       IN employees.employee_id%TYPE,
    p_new_department_id IN departments.department_id%TYPE
) AS
    e_brak_pracownika   EXCEPTION;
    e_brak_departamentu EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_brak_departamentu, -2291);
    v_ile NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_ile
    FROM employees
    WHERE employee_id = p_employee_id;

    IF v_ile = 0 THEN
        RAISE e_brak_pracownika;
    END IF;

    SELECT COUNT(*) INTO v_ile
    FROM departments
    WHERE department_id = p_new_department_id;

    IF v_ile = 0 THEN
        RAISE e_brak_departamentu;
    END IF;

    UPDATE employees
    SET department_id = p_new_department_id
    WHERE employee_id = p_employee_id;

    DBMS_OUTPUT.PUT_LINE('Pracownik ' || p_employee_id || ' przeniesiony do departamentu ' || p_new_department_id);
EXCEPTION
    WHEN e_brak_pracownika THEN
        DBMS_OUTPUT.PUT_LINE('Pracownik ' || p_employee_id || ' nie istnieje');
    WHEN e_brak_departamentu THEN
        DBMS_OUTPUT.PUT_LINE('Departament ' || p_new_department_id || ' nie istnieje');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Blad: ' || SQLCODE || ' ' || SQLERRM);
END;
/

EXEC przenies_pracownika(1000, 50);
EXEC przenies_pracownika(9999, 50);
EXEC przenies_pracownika(1000, 9999);


-- 9. Usuwanie departamentu
CREATE OR REPLACE PROCEDURE usun_departament (
    p_department_id IN departments.department_id%TYPE
) AS
    v_ile NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_ile
    FROM employees
    WHERE department_id = p_department_id;

    IF v_ile > 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Departament ma przypisanych pracownikow: ' || v_ile);
    END IF;

    DELETE FROM departments
    WHERE department_id = p_department_id;

    IF SQL%ROWCOUNT = 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Departament ' || p_department_id || ' nie istnieje');
    END IF;

    DBMS_OUTPUT.PUT_LINE('Usunieto departament ' || p_department_id);
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Blad: ' || SQLERRM);
END;
/

INSERT INTO departments (department_id, department_name) VALUES (500, 'Testowy');
EXEC usun_departament(500);
EXEC usun_departament(60);
EXEC usun_departament(9999);

ROLLBACK;
