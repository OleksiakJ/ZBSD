-- Cwiczenie 5 - bloki anonimowe
SET SERVEROUTPUT ON;

-- 1. i 2.
DECLARE
    numer_max   departments.department_id%TYPE;
    v_nazwa     departments.department_name%TYPE := 'EDUCATION';
BEGIN
    SELECT MAX(department_id)
    INTO numer_max
    FROM departments;

    DBMS_OUTPUT.PUT_LINE('Maksymalny numer departamentu: ' || numer_max);

    INSERT INTO departments (department_id, department_name)
    VALUES (numer_max + 10, v_nazwa);

    DBMS_OUTPUT.PUT_LINE('Dodano departament ' || v_nazwa || ' o numerze ' || (numer_max + 10));

    -- 2.
    UPDATE departments
    SET location_id = 3000
    WHERE department_id = numer_max + 10;
END;
/

SELECT * FROM departments ORDER BY department_id DESC;


-- 3.
CREATE TABLE nowa (
    wartosc VARCHAR2(10)
);

BEGIN
    FOR i IN 1..10 LOOP
        IF i NOT IN (4, 6) THEN
            INSERT INTO nowa VALUES (TO_CHAR(i));
        END IF;
    END LOOP;
    COMMIT;
END;
/

SELECT * FROM nowa;


-- 4.
DECLARE
    v_kraj countries%ROWTYPE;
BEGIN
    SELECT *
    INTO v_kraj
    FROM countries
    WHERE country_id = 'CA';

    DBMS_OUTPUT.PUT_LINE('Kraj: ' || v_kraj.country_name || ', region_id: ' || v_kraj.region_id);
END;
/


-- 5.
DECLARE
    v_job    jobs%ROWTYPE;
    v_licznik NUMBER := 0;
    CURSOR c_jobs IS
        SELECT * FROM jobs
        WHERE job_title LIKE '%Manager%';
BEGIN
    OPEN c_jobs;
    LOOP
        FETCH c_jobs INTO v_job;
        EXIT WHEN c_jobs%NOTFOUND;

        UPDATE jobs
        SET min_salary = min_salary * 1.05
        WHERE job_id = v_job.job_id;

        v_licznik := v_licznik + SQL%ROWCOUNT;
    END LOOP;
    CLOSE c_jobs;

    DBMS_OUTPUT.PUT_LINE('Zaktualizowano rekordow: ' || v_licznik);
END;
/

SELECT job_id, job_title, min_salary FROM jobs WHERE job_title LIKE '%Manager%';

-- 5a. cofniecie zmian
ROLLBACK;

SELECT job_id, job_title, min_salary FROM jobs WHERE job_title LIKE '%Manager%';


-- 6.
DECLARE
    v_job jobs%ROWTYPE;
BEGIN
    SELECT *
    INTO v_job
    FROM jobs
    WHERE max_salary = (SELECT MAX(max_salary) FROM jobs)
    FETCH FIRST 1 ROW ONLY;

    DBMS_OUTPUT.PUT_LINE('Stanowisko: ' || v_job.job_id || ' - ' || v_job.job_title);
    DBMS_OUTPUT.PUT_LINE('Min: ' || v_job.min_salary || ', max: ' || v_job.max_salary);
END;
/


-- 7.
DECLARE
    CURSOR c_kraje (p_region_id regions.region_id%TYPE) IS
        SELECT c.country_name,
               (SELECT COUNT(*)
                FROM employees e
                JOIN departments d ON d.department_id = e.department_id
                JOIN locations l ON l.location_id = d.location_id
                WHERE l.country_id = c.country_id) AS liczba_pracownikow
        FROM countries c
        WHERE c.region_id = p_region_id
        ORDER BY c.country_name;

    v_region regions.region_id%TYPE;
BEGIN
    -- w zaleznosci od wersji schematu HR Europe ma id 1 albo 10, wiec szukam po nazwie
    SELECT region_id INTO v_region
    FROM regions
    WHERE region_name = 'Europe';

    FOR r IN c_kraje(v_region) LOOP
        DBMS_OUTPUT.PUT_LINE(r.country_name || ': ' || r.liczba_pracownikow);
    END LOOP;
END;
/


-- 8.
DECLARE
    CURSOR c_pracownicy IS
        SELECT salary AS wynagrodzenie, last_name AS nazwisko
        FROM employees
        WHERE department_id = 50;
BEGIN
    FOR r IN c_pracownicy LOOP
        IF r.wynagrodzenie > 3100 THEN
            DBMS_OUTPUT.PUT_LINE(r.nazwisko || ' - nie dawac podwyzki');
        ELSE
            DBMS_OUTPUT.PUT_LINE(r.nazwisko || ' - dac podwyzke');
        END IF;
    END LOOP;
END;
/


-- 9.
DECLARE
    CURSOR c_prac (p_min NUMBER, p_max NUMBER, p_imie VARCHAR2) IS
        SELECT salary, first_name, last_name
        FROM employees
        WHERE salary BETWEEN p_min AND p_max
          AND UPPER(first_name) LIKE '%' || UPPER(p_imie) || '%'
        ORDER BY salary;
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- 1000-5000, imie zawiera a ---');
    FOR r IN c_prac(1000, 5000, 'a') LOOP
        DBMS_OUTPUT.PUT_LINE(r.first_name || ' ' || r.last_name || ' ' || r.salary);
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('--- 5000-20000, imie zawiera u ---');
    FOR r IN c_prac(5000, 20000, 'u') LOOP
        DBMS_OUTPUT.PUT_LINE(r.first_name || ' ' || r.last_name || ' ' || r.salary);
    END LOOP;
END;
/


-- 10.
CREATE TABLE statystyki_menedzerow (
    manager_id        NUMBER(6),
    liczba_podwladnych NUMBER,
    roznica_pensji    NUMBER(8,2)
);

DECLARE
    CURSOR c_men IS
        SELECT manager_id,
               COUNT(*) AS liczba,
               MAX(salary) - MIN(salary) AS roznica
        FROM employees
        WHERE manager_id IS NOT NULL
        GROUP BY manager_id;
BEGIN
    DELETE FROM statystyki_menedzerow;

    FOR r IN c_men LOOP
        INSERT INTO statystyki_menedzerow (manager_id, liczba_podwladnych, roznica_pensji)
        VALUES (r.manager_id, r.liczba, r.roznica);
    END LOOP;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Zapisano statystyki');
END;
/

SELECT * FROM statystyki_menedzerow ORDER BY manager_id;
