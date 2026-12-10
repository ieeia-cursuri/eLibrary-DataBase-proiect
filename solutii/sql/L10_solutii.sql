-- =====================================================================
-- Solutiile exercitiilor din Lucrarea 10 (Anexa C), extrase din
-- solutii/10-vederi-indecsi-drepturi.md. Se ruleaza automat in teste, pe datele de lucru.
-- Obiectele se sterg inainte de creare, deci fisierul poate fi rulat din nou.
-- Erorile intentionate (10.8, 10.9) sunt verificate intr-un bloc PL/SQL.
-- 10.10 si 10.11: partea echipei vecine este in L10_solutii_vecin.sql.
-- 10.12 fara inserarea confirmata (COMMIT) a unui imprumut de test.
-- Nu este inclus 10.15 (CREATE ROLE cere drepturi de administrator).
-- =====================================================================

-- 10.1
CREATE OR REPLACE VIEW v_imprumuturi_curente AS
SELECT i.pk_imprumut,
       ci.nume || ' ' || ci.prenume                    AS cititor,
       c.titlu,
       e.cod_inventar,
       i.data_imprumut,
       i.data_scadenta,
       GREATEST(TRUNC(SYSDATE) - i.data_scadenta, 0)   AS zile_intarziere
FROM   imprumuturi i
JOIN   cititori ci ON ci.pk_cititor = i.pk_cititor
JOIN   exemplare e ON e.pk_exemplar = i.pk_exemplar
JOIN   carti c     ON c.pk_carte = e.pk_carte
WHERE  i.data_returnare IS NULL;

-- 10.2
SELECT cititor, titlu, zile_intarziere
FROM   v_imprumuturi_curente
WHERE  zile_intarziere > 0
ORDER  BY zile_intarziere DESC;

-- 10.3
CREATE OR REPLACE VIEW v_cititori_public AS
SELECT ci.nume, ci.prenume, cat.denumire AS categorie
FROM   cititori ci
JOIN   categorii_cititori cat ON cat.pk_categorie = ci.pk_categorie
WHERE  ci.activ = 'D';

-- 10.4
SELECT view_name, text FROM user_views ORDER BY view_name;

-- 10.5
BEGIN
  EXECUTE IMMEDIATE 'DROP INDEX ix_imprumuturi_data';
EXCEPTION
  WHEN OTHERS THEN IF SQLCODE != -1418 THEN RAISE; END IF;
END;
/
CREATE INDEX ix_imprumuturi_data ON imprumuturi (data_imprumut);

SELECT index_name, index_type, uniqueness FROM user_indexes WHERE table_name = 'IMPRUMUTURI';
SELECT index_name, column_name, column_position FROM user_ind_columns WHERE table_name = 'IMPRUMUTURI';

-- 10.6
SELECT i.index_name, i.uniqueness,
       NVL2(c.constraint_name, 'creat de constrângerea ' || c.constraint_name, 'creat explicit') AS origine
FROM   user_indexes i
LEFT JOIN user_constraints c
       ON c.index_name = i.index_name AND c.table_name = i.table_name
WHERE  i.table_name = 'EXEMPLARE'
ORDER  BY i.index_name;

-- 10.7
CREATE OR REPLACE VIEW v_situatie_cititori AS
SELECT ci.pk_cititor, ci.nume, ci.prenume, cat.denumire AS categorie,
       NVL(i.in_curs, 0)  AS in_curs,
       NVL(i.restante, 0) AS restante,
       NVL(p.de_plata, 0) AS penalitati_neplatite,
       CASE
         WHEN ci.activ = 'D'
          AND NVL(i.in_curs, 0) < cat.nr_max_imprumuturi
          AND NVL(p.de_plata, 0) = 0
         THEN 'DA' ELSE 'NU'
       END AS poate_imprumuta
FROM   cititori ci
JOIN   categorii_cititori cat ON cat.pk_categorie = ci.pk_categorie
LEFT JOIN (SELECT pk_cititor,
                  COUNT(*) AS in_curs,
                  SUM(CASE WHEN data_scadenta < TRUNC(SYSDATE) THEN 1 ELSE 0 END) AS restante
           FROM   imprumuturi
           WHERE  data_returnare IS NULL
           GROUP  BY pk_cititor) i ON i.pk_cititor = ci.pk_cititor
LEFT JOIN (SELECT im.pk_cititor, SUM(pe.suma) AS de_plata
           FROM   penalitati pe
           JOIN   imprumuturi im ON im.pk_imprumut = pe.pk_imprumut
           WHERE  pe.data_plata IS NULL
           GROUP  BY im.pk_cititor) p ON p.pk_cititor = ci.pk_cititor;

-- 10.8
CREATE OR REPLACE VIEW v_exemplare_raft_t2 AS
SELECT pk_exemplar, cod_inventar, pk_carte, stare, pret, raft
FROM   exemplare
WHERE  raft = 'T2'
WITH CHECK OPTION;

UPDATE v_exemplare_raft_t2 SET pret = pret + 5 WHERE ROWNUM = 1;     -- reușește
BEGIN
  UPDATE v_exemplare_raft_t2 SET raft = 'T1' WHERE ROWNUM = 1;
  RAISE_APPLICATION_ERROR(-20001, 'ESEC: comanda trebuia refuzata cu ORA-01402');
EXCEPTION
  WHEN OTHERS THEN IF SQLCODE != -1402 THEN RAISE; END IF;
END;
/
ROLLBACK;

-- 10.9
CREATE OR REPLACE VIEW v_penalitati_citire AS
SELECT * FROM penalitati
WITH READ ONLY;

BEGIN
  UPDATE v_penalitati_citire SET suma = 0;
  RAISE_APPLICATION_ERROR(-20001, 'ESEC: comanda trebuia refuzata cu ORA-42399');
EXCEPTION
  WHEN OTHERS THEN IF SQLCODE != -42399 THEN RAISE; END IF;
END;
/
-- ORA-42399: cannot perform a DML operation on a read-only view

-- 10.10 (in contul echipei; partea vecinilor: L10_solutii_vecin.sql)
GRANT SELECT ON v_catalog TO bib_6403_2;
GRANT SELECT, INSERT ON rezervari TO bib_6403_2;
SELECT grantee, table_name, privilege FROM user_tab_privs_made ORDER BY table_name, privilege;

-- 10.12 (fara imprumutul de test confirmat cu COMMIT)
BEGIN
  EXECUTE IMMEDIATE 'DROP MATERIALIZED VIEW mv_statistici_lunare';
EXCEPTION
  WHEN OTHERS THEN IF SQLCODE != -12003 THEN RAISE; END IF;
END;
/

CREATE MATERIALIZED VIEW mv_statistici_lunare
BUILD IMMEDIATE
REFRESH COMPLETE ON DEMAND
AS
SELECT TRUNC(data_imprumut, 'MM') AS luna, COUNT(*) AS nr_imprumuturi
FROM   imprumuturi
GROUP  BY TRUNC(data_imprumut, 'MM');

EXEC DBMS_MVIEW.REFRESH('MV_STATISTICI_LUNARE')

SELECT * FROM mv_statistici_lunare ORDER BY luna;

-- 10.13
BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE jurnal_acces PURGE';
EXCEPTION
  WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

CREATE TABLE jurnal_acces AS
SELECT MOD(LEVEL, 5000) + 1                                       AS pk_cititor,
       SYSTIMESTAMP - NUMTODSINTERVAL(LEVEL * 7, 'MINUTE')         AS moment,
       CASE MOD(LEVEL, 3) WHEN 0 THEN 'CAUTARE' WHEN 1 THEN 'REZERVARE' ELSE 'LOGIN' END AS actiune
FROM   dual
CONNECT BY LEVEL <= 200000;

EXEC DBMS_STATS.GATHER_TABLE_STATS(USER, 'JURNAL_ACCES')

SET TIMING ON
EXPLAIN PLAN FOR SELECT * FROM jurnal_acces WHERE pk_cititor = 1234;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);          -- TABLE ACCESS FULL
SELECT COUNT(*) FROM jurnal_acces WHERE pk_cititor = 1234;

CREATE INDEX ix_jurnal_cititor ON jurnal_acces (pk_cititor);

EXPLAIN PLAN FOR SELECT * FROM jurnal_acces WHERE pk_cititor = 1234;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);          -- INDEX RANGE SCAN
SELECT COUNT(*) FROM jurnal_acces WHERE pk_cititor = 1234;

SET TIMING OFF
DROP TABLE jurnal_acces PURGE;

-- 10.14 (in solutie apare doar conditia; aici, interogarea completa)
SELECT * FROM imprumuturi
WHERE data_imprumut >= DATE '2026-03-18'
AND   data_imprumut <  DATE '2026-03-19';

-- 10.16
SELECT t.table_name,
       (SELECT COUNT(*) FROM user_tab_columns c WHERE c.table_name = t.table_name) AS coloane,
       (SELECT COUNT(*) FROM user_constraints k
        WHERE  k.table_name = t.table_name AND k.constraint_type = 'P')            AS pk,
       (SELECT COUNT(*) FROM user_constraints k
        WHERE  k.table_name = t.table_name AND k.constraint_type = 'R')            AS fk,
       (SELECT COUNT(*) FROM user_constraints k
        WHERE  k.table_name = t.table_name AND k.constraint_type = 'U')            AS uq,
       (SELECT COUNT(*) FROM user_constraints k
        WHERE  k.table_name = t.table_name AND k.constraint_type = 'C')            AS ck,
       (SELECT COUNT(*) FROM user_indexes i WHERE i.table_name = t.table_name)     AS indecsi
FROM   user_tables t
ORDER  BY t.table_name;

-- modificarile facute de solutii se anuleaza, ca datele de lucru sa ramana neschimbate
ROLLBACK;
