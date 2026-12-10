-- =====================================================================
-- Solutiile exercitiilor din Lucrarea 1 (cele care se rezolva cu SQL).
-- Se ruleaza automat in teste: trebuie sa mearga fara erori.
-- =====================================================================

-- 1.2
SELECT USER                          AS cont,
       TO_CHAR(SYSDATE, 'DD.MM.YYYY') AS data_curenta,
       TO_CHAR(SYSDATE, 'HH24:MI:SS') AS ora_curenta
FROM   dual;

-- 1.3
SELECT 17 / 4             AS impartire,
       MOD(17, 4)         AS rest,
       POWER(2, 10)       AS doi_la_zece,
       ROUND(SQRT(2), 4)  AS radical_din_2
FROM   dual;

-- 1.4
SELECT 'Bine ați venit, ' || USER || '!' AS mesaj FROM dual;

-- 1.8 (dupa conectarea din SQL*Plus; SHOW USER este o comanda SQL*Plus)
SHOW USER
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS baza_conectabila FROM dual;

-- 1.9
SELECT * FROM session_privs ORDER BY privilege;

-- 1.10 (blocul initial sterge tabela, daca a ramas de la o rulare anterioara)
BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE test_l1 PURGE';
EXCEPTION
  WHEN OTHERS THEN NULL;
END;
/
CREATE TABLE test_l1 (x NUMBER);
INSERT INTO test_l1 VALUES (1);
INSERT INTO test_l1 VALUES (2);
SELECT * FROM test_l1;
DROP TABLE test_l1;

SELECT object_name, original_name, droptime FROM user_recyclebin;
FLASHBACK TABLE test_l1 TO BEFORE DROP;
SELECT * FROM test_l1;

DROP TABLE test_l1 PURGE;

-- 1.11
SELECT tablespace_name,
       bytes                     AS octeti_folositi,
       max_bytes / 1024 / 1024   AS cota_mb
FROM   user_ts_quotas;
