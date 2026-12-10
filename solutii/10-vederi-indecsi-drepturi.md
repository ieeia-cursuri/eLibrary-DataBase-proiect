# Soluții – Lucrarea 10. Vederi, indecși și drepturi de acces

Exercițiile sunt în [lecția 10](../docs/10-vederi-indecsi-drepturi.md). Interogările de mai jos sunt și în [sql/L10_solutii.sql](sql/L10_solutii.sql), rulate de testele proiectului.

**10.1**

```sql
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
```

**10.2**

```sql
SELECT cititor, titlu, zile_intarziere
FROM   v_imprumuturi_curente
WHERE  zile_intarziere > 0
ORDER  BY zile_intarziere DESC;
```

**10.3**

```sql
CREATE OR REPLACE VIEW v_cititori_public AS
SELECT ci.nume, ci.prenume, cat.denumire AS categorie
FROM   cititori ci
JOIN   categorii_cititori cat ON cat.pk_categorie = ci.pk_categorie
WHERE  ci.activ = 'D';
```

**10.4**

```sql
SELECT view_name, text FROM user_views ORDER BY view_name;
```

**10.5**

```sql
CREATE INDEX ix_imprumuturi_data ON imprumuturi (data_imprumut);

SELECT index_name, index_type, uniqueness FROM user_indexes WHERE table_name = 'IMPRUMUTURI';
SELECT index_name, column_name, column_position FROM user_ind_columns WHERE table_name = 'IMPRUMUTURI';
```

**10.6**

```sql
SELECT i.index_name, i.uniqueness,
       NVL2(c.constraint_name, 'creat de constrângerea ' || c.constraint_name, 'creat explicit') AS origine
FROM   user_indexes i
LEFT JOIN user_constraints c
       ON c.index_name = i.index_name AND c.table_name = i.table_name
WHERE  i.table_name = 'EXEMPLARE'
ORDER  BY i.index_name;
```

Indecșii cheii primare și ai constrângerii `UNIQUE` pe `cod_inventar` sunt creați automat; `ix_exemplare_carte` (pe cheia străină) este creat explicit în Anexa A.

**10.7**

```sql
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
```

Împrumuturile și penalitățile se agregă **separat**, în subinterogări, înainte de joncțiune; altfel s-ar înmulți reciproc (exercițiul 7.16).

**10.8**

```sql
CREATE OR REPLACE VIEW v_exemplare_raft_t2 AS
SELECT pk_exemplar, cod_inventar, pk_carte, stare, pret, raft
FROM   exemplare
WHERE  raft = 'T2'
WITH CHECK OPTION;

UPDATE v_exemplare_raft_t2 SET pret = pret + 5 WHERE ROWNUM = 1;     -- reușește
UPDATE v_exemplare_raft_t2 SET raft = 'T1' WHERE ROWNUM = 1;         -- ORA-01402
ROLLBACK;
```

**10.9**

```sql
CREATE OR REPLACE VIEW v_penalitati_citire AS
SELECT * FROM penalitati
WITH READ ONLY;

UPDATE v_penalitati_citire SET suma = 0;
-- ORA-42399: cannot perform a DML operation on a read-only view
```

**10.10**

```sql
-- în contul vostru
GRANT SELECT ON v_catalog TO bib_6403_2;
GRANT SELECT, INSERT ON rezervari TO bib_6403_2;

-- în contul echipei vecine
INSERT INTO bib_6403_1.rezervari (pk_carte, pk_cititor, data_rezervare, stare)
VALUES (5, 3, TRUNC(SYSDATE), 'ACTIVA');
COMMIT;

-- în contul vostru
SELECT grantee, table_name, privilege FROM user_tab_privs_made ORDER BY table_name;
SELECT * FROM rezervari WHERE data_rezervare = TRUNC(SYSDATE);   -- rezervarea inserată de vecini
```

După verificare, ștergeți rezervarea de test, ca datele să rămână cele de referință.

**10.11**

```sql
REVOKE INSERT ON rezervari FROM bib_6403_2;
```

Din contul vecin, aceeași inserare produce acum `ORA-01031: insufficient privileges`. Dreptul `SELECT` pe `rezervari` a rămas, deci tabela este încă vizibilă.

**10.12**

```sql
CREATE MATERIALIZED VIEW mv_statistici_lunare
BUILD IMMEDIATE
REFRESH COMPLETE ON DEMAND
AS
SELECT TRUNC(data_imprumut, 'MM') AS luna, COUNT(*) AS nr_imprumuturi
FROM   imprumuturi
GROUP  BY TRUNC(data_imprumut, 'MM');

INSERT INTO imprumuturi (pk_exemplar, pk_cititor, data_imprumut, data_scadenta)
VALUES (2, 15, TRUNC(SYSDATE), TRUNC(SYSDATE) + 21);
COMMIT;

SELECT * FROM mv_statistici_lunare WHERE luna = TRUNC(SYSDATE, 'MM');       -- valoarea veche
SELECT COUNT(*) FROM imprumuturi WHERE data_imprumut >= TRUNC(SYSDATE, 'MM'); -- valoarea nouă

EXEC DBMS_MVIEW.REFRESH('MV_STATISTICI_LUNARE')

SELECT * FROM mv_statistici_lunare WHERE luna = TRUNC(SYSDATE, 'MM');       -- actualizată

-- curățenie: împrumutul de test nu trebuie să rămână în date
DELETE FROM imprumuturi WHERE pk_exemplar = 2 AND pk_cititor = 15 AND data_imprumut = TRUNC(SYSDATE);
COMMIT;
EXEC DBMS_MVIEW.REFRESH('MV_STATISTICI_LUNARE')
```

Împrumutul de test trebuie confirmat (`COMMIT`), deoarece reîmprospătarea vederii materializate citește doar datele confirmate.

**10.13**

```sql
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
```

Fiecare cititor are aproximativ 40 de linii din 200 000; fără index se citesc toate blocurile tabelei, cu index doar câteva. Costul estimat din plan scade de la câteva sute la câteva unități.

**10.14** Indexul conține valorile coloanei `data_imprumut`, nu valorile expresiei `TRUNC(data_imprumut)`. Varianta care poate folosi indexul compară coloana nemodificată cu un interval:

```sql
WHERE data_imprumut >= DATE '2026-03-18'
AND   data_imprumut <  DATE '2026-03-19'
```

Alternativ, un index pe expresie: `CREATE INDEX ... ON imprumuturi (TRUNC(data_imprumut))`.

**10.15**

```sql
-- rulat de administrator; schema bibliotecii este bib_6403_1
CREATE ROLE rol_cititor;
CREATE ROLE rol_bibliotecar;
CREATE ROLE rol_raportare;

GRANT SELECT ON bib_6403_1.v_catalog TO rol_cititor;

GRANT rol_cititor TO rol_bibliotecar;
GRANT SELECT                 ON bib_6403_1.cititori     TO rol_bibliotecar;
GRANT SELECT                 ON bib_6403_1.exemplare    TO rol_bibliotecar;
GRANT SELECT, INSERT, UPDATE ON bib_6403_1.imprumuturi  TO rol_bibliotecar;
GRANT SELECT, INSERT, UPDATE ON bib_6403_1.rezervari    TO rol_bibliotecar;
GRANT SELECT, INSERT, UPDATE ON bib_6403_1.penalitati   TO rol_bibliotecar;

GRANT SELECT ON bib_6403_1.mv_statistici_lunare TO rol_raportare;
GRANT SELECT ON bib_6403_1.v_situatie_cititori  TO rol_raportare;

CREATE USER ana_bibliotecar IDENTIFIED BY "Parola_Sigura_2026";
GRANT CREATE SESSION, rol_bibliotecar TO ana_bibliotecar;
```

Drepturile se acordă rolurilor, iar utilizatorii primesc roluri: la angajarea unui bibliotecar nou este suficientă o singură comandă `GRANT`.

**10.16**

```sql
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
```

Coloana `ck` include și restricțiile `NOT NULL`, care sunt memorate ca constrângeri `CHECK`.
