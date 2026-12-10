-- =====================================================================
-- Lucrarea 1. Mediul de lucru: conectarea la baza de date
-- Exemplele ghidate (pasii 3 si 6). In SQL Developer: Ctrl+Enter pe o
-- comanda (rezultat in grila) sau F5 pentru tot scriptul (Script Output).
-- =====================================================================

-- Pasul 3. Primele comenzi: cine sunt, unde sunt conectat, ce data este
SELECT USER AS cont,
       SYS_CONTEXT('USERENV', 'CON_NAME') AS baza_de_date,
       SYS_CONTEXT('USERENV', 'SID')      AS sesiune,
       SYSDATE                            AS data_curenta
FROM   dual;

-- Pasul 6. Ce stie baza de date despre voi (dictionarul de date)
SELECT username, account_status, default_tablespace, created FROM user_users;

-- drepturile active in sesiune
SELECT * FROM session_privs ORDER BY privilege;

SELECT tablespace_name, max_bytes / 1024 / 1024 AS cota_mb FROM user_ts_quotas;

SELECT COUNT(*) AS nr_tabele FROM user_tables;
