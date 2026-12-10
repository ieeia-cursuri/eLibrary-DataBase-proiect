-- =====================================================================
-- Solutiile exercitiilor din Lucrarea 13 (Anexa C), extrase din
-- solutii/13-probleme-sinteza.md. Se ruleaza automat in teste, pe datele de lucru.
-- Inaintea fiecarei comenzi DDL se anuleaza modificarile de proba (DDL-ul ar confirma tranzactia).
-- =====================================================================

-- 13.1
SELECT ed.denumire,
       COUNT(DISTINCT c.pk_carte)    AS nr_carti,
       COUNT(DISTINCT e.pk_exemplar) AS nr_exemplare,
       COUNT(i.pk_imprumut)          AS nr_imprumuturi
FROM   edituri ed
LEFT JOIN carti c       ON c.pk_editura = ed.pk_editura
LEFT JOIN exemplare e   ON e.pk_carte = c.pk_carte
LEFT JOIN imprumuturi i ON i.pk_exemplar = e.pk_exemplar
GROUP  BY ed.pk_editura, ed.denumire
ORDER  BY nr_imprumuturi DESC, ed.denumire;

-- 13.2
SELECT a.nume, a.prenume,
       COUNT(*)                     AS nr_imprumuturi,
       COUNT(DISTINCT i.pk_cititor) AS nr_cititori
FROM   autori a
JOIN   carti_autori ca ON ca.pk_autor = a.pk_autor
JOIN   exemplare e     ON e.pk_carte = ca.pk_carte
JOIN   imprumuturi i   ON i.pk_exemplar = e.pk_exemplar
GROUP  BY a.pk_autor, a.nume, a.prenume
HAVING COUNT(*) >= 10
ORDER  BY nr_imprumuturi DESC;

-- 13.3
SELECT ci.nume, ci.prenume, COUNT(DISTINCT c.pk_domeniu) AS nr_domenii
FROM   cititori ci
JOIN   imprumuturi i ON i.pk_cititor = ci.pk_cititor
JOIN   exemplare e   ON e.pk_exemplar = i.pk_exemplar
JOIN   carti c       ON c.pk_carte = e.pk_carte
GROUP  BY ci.pk_cititor, ci.nume, ci.prenume
HAVING COUNT(DISTINCT c.pk_domeniu) >= 3
ORDER  BY nr_domenii DESC, ci.nume;

-- 13.4
WITH nr AS (
  SELECT cat.denumire AS categorie, ci.nume, ci.prenume, COUNT(*) AS nr_imprumuturi,
         RANK() OVER (PARTITION BY cat.pk_categorie ORDER BY COUNT(*) DESC) AS loc
  FROM   imprumuturi i
  JOIN   cititori ci            ON ci.pk_cititor = i.pk_cititor
  JOIN   categorii_cititori cat ON cat.pk_categorie = ci.pk_categorie
  GROUP  BY cat.pk_categorie, cat.denumire, ci.pk_cititor, ci.nume, ci.prenume
)
SELECT categorie, nume, prenume, nr_imprumuturi
FROM   nr
WHERE  loc = 1
ORDER  BY categorie;

-- 13.5
WITH trimestre AS (
  SELECT ADD_MONTHS(TRUNC(SYSDATE, 'Q'), -3 * LEVEL) AS inceput
  FROM   dual
  CONNECT BY LEVEL <= 3
)
SELECT c.titlu
FROM   carti c
JOIN   exemplare e   ON e.pk_carte = c.pk_carte
JOIN   imprumuturi i ON i.pk_exemplar = e.pk_exemplar
JOIN   trimestre t   ON i.data_imprumut >= t.inceput AND i.data_imprumut < ADD_MONTHS(t.inceput, 3)
GROUP  BY c.pk_carte, c.titlu
HAVING COUNT(DISTINCT t.inceput) = 3
ORDER  BY c.titlu;

-- 13.6
WITH radacini AS (
  SELECT pk_domeniu, CONNECT_BY_ROOT denumire AS domeniu_principal
  FROM   domenii
  START WITH pk_domeniu_parinte IS NULL
  CONNECT BY PRIOR pk_domeniu = pk_domeniu_parinte
),
durate AS (
  SELECT r.domeniu_principal, i.data_returnare - i.data_imprumut AS zile
  FROM   imprumuturi i
  JOIN   exemplare e ON e.pk_exemplar = i.pk_exemplar
  JOIN   carti c     ON c.pk_carte = e.pk_carte
  JOIN   radacini r  ON r.pk_domeniu = c.pk_domeniu
  WHERE  i.data_returnare IS NOT NULL
)
SELECT domeniu_principal,
       ROUND(AVG(zile), 1)                                  AS durata_medie,
       ROUND(AVG(zile) - (SELECT AVG(zile) FROM durate), 1) AS diferenta_fata_de_medie
FROM   durate
GROUP  BY domeniu_principal
ORDER  BY durata_medie DESC;

-- 13.7
SELECT e.cod_inventar, c.titlu, ci.nume, ci.prenume, COUNT(*) AS de_cate_ori
FROM   imprumuturi i
JOIN   exemplare e ON e.pk_exemplar = i.pk_exemplar
JOIN   carti c     ON c.pk_carte = e.pk_carte
JOIN   cititori ci ON ci.pk_cititor = i.pk_cititor
GROUP  BY e.pk_exemplar, e.cod_inventar, c.titlu, ci.pk_cititor, ci.nume, ci.prenume
HAVING COUNT(*) >= 2
ORDER  BY de_cate_ori DESC, e.cod_inventar;

-- 13.8
WITH pe_luni AS (
  SELECT TO_CHAR(data_imprumut, 'YYYY-MM') AS luna, COUNT(*) AS nr
  FROM   imprumuturi
  WHERE  data_imprumut >= DATE '2026-01-01' AND data_imprumut < DATE '2027-01-01'
  GROUP  BY TO_CHAR(data_imprumut, 'YYYY-MM')
)
SELECT 'cele mai multe' AS tip, luna, nr FROM pe_luni WHERE nr = (SELECT MAX(nr) FROM pe_luni)
UNION ALL
SELECT 'cele mai puține', luna, nr FROM pe_luni WHERE nr = (SELECT MIN(nr) FROM pe_luni)
ORDER  BY tip, luna;

-- 13.9
SELECT ci.nume, ci.prenume, COUNT(DISTINCT TRUNC(i.data_imprumut, 'MM')) AS nr_luni
FROM   cititori ci
JOIN   imprumuturi i ON i.pk_cititor = ci.pk_cititor
WHERE  i.data_imprumut >= DATE '2026-02-01'
AND    i.data_imprumut <  DATE '2026-07-01'
GROUP  BY ci.pk_cititor, ci.nume, ci.prenume
HAVING COUNT(DISTINCT TRUNC(i.data_imprumut, 'MM')) >= 4
ORDER  BY nr_luni DESC, ci.nume;

-- 13.10
SELECT e.cod_inventar, c.titlu,
       NVL(SUM(GREATEST(LEAST(NVL(i.data_returnare, TRUNC(SYSDATE)), DATE '2026-01-01')
                        - GREATEST(i.data_imprumut, DATE '2025-01-01'), 0)), 0) AS zile_2025,
       ROUND(100 * NVL(SUM(GREATEST(LEAST(NVL(i.data_returnare, TRUNC(SYSDATE)), DATE '2026-01-01')
                        - GREATEST(i.data_imprumut, DATE '2025-01-01'), 0)), 0) / 365, 1) AS procent
FROM   exemplare e
JOIN   carti c ON c.pk_carte = e.pk_carte
LEFT JOIN imprumuturi i
       ON i.pk_exemplar = e.pk_exemplar
      AND i.data_imprumut < DATE '2026-01-01'
      AND NVL(i.data_returnare, TRUNC(SYSDATE)) > DATE '2025-01-01'
GROUP  BY e.pk_exemplar, e.cod_inventar, c.titlu
ORDER  BY procent DESC, e.cod_inventar;

-- 13.11
UPDATE exemplare e
SET    e.stare = 'CASAT'
WHERE  e.stare = 'DETERIORAT'
AND    NOT EXISTS (SELECT 1
                   FROM   imprumuturi i
                   WHERE  i.pk_exemplar = e.pk_exemplar
                   AND    (i.data_imprumut >= ADD_MONTHS(TRUNC(SYSDATE), -2)
                           OR i.data_returnare IS NULL));

SELECT * FROM istoric_stare_exemplare ORDER BY moment DESC;

-- 13.12
-- DDL-ul urmator ar confirma modificarile de proba: le anulam
ROLLBACK;
CREATE OR REPLACE PROCEDURE trimite_reamintiri
IS
  v_nr PLS_INTEGER := 0;
BEGIN
  FOR r IN (SELECT ci.nume, ci.prenume, c.titlu, i.data_scadenta
            FROM   imprumuturi i
            JOIN   cititori ci ON ci.pk_cititor = i.pk_cititor
            JOIN   exemplare e ON e.pk_exemplar = i.pk_exemplar
            JOIN   carti c     ON c.pk_carte = e.pk_carte
            WHERE  i.data_returnare IS NULL
            AND    i.data_scadenta BETWEEN TRUNC(SYSDATE) AND TRUNC(SYSDATE) + 3
            ORDER  BY i.data_scadenta)
  LOOP
    v_nr := v_nr + 1;
    DBMS_OUTPUT.PUT_LINE('Stimate/Stimată ' || r.prenume || ' ' || r.nume
                         || ', vă reamintim că exemplarul „' || r.titlu
                         || '” trebuie returnat până la ' || TO_CHAR(r.data_scadenta, 'DD.MM.YYYY') || '.');
  END LOOP;
  DBMS_OUTPUT.PUT_LINE(v_nr || ' mesaje trimise.');
END trimite_reamintiri;
/

-- 13.13
-- DDL-ul urmator ar confirma modificarile de proba: le anulam
ROLLBACK;
CREATE OR REPLACE FUNCTION scor_popularitate (p_pk_carte IN carti.pk_carte%TYPE)
RETURN NUMBER
IS
  v_imprumuturi NUMBER;
  v_rezervari   NUMBER;
  v_exemplare   NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_imprumuturi
  FROM   imprumuturi i JOIN exemplare e ON e.pk_exemplar = i.pk_exemplar
  WHERE  e.pk_carte = p_pk_carte
  AND    i.data_imprumut >= ADD_MONTHS(TRUNC(SYSDATE), -12);

  SELECT COUNT(*) INTO v_rezervari
  FROM   rezervari WHERE pk_carte = p_pk_carte AND stare = 'ACTIVA';

  SELECT COUNT(*) INTO v_exemplare
  FROM   exemplare
  WHERE  pk_carte = p_pk_carte AND stare NOT IN ('PIERDUT', 'CASAT', 'DETERIORAT');

  IF v_exemplare = 0 THEN
    RETURN NULL;                      -- scorul nu are sens fără exemplare
  END IF;
  RETURN ROUND((v_imprumuturi + 2 * v_rezervari) / v_exemplare, 2);
END scor_popularitate;
/

SELECT titlu, scor_popularitate(pk_carte) AS scor
FROM   carti
ORDER  BY scor DESC NULLS LAST
FETCH FIRST 5 ROWS ONLY;

-- 13.14
-- DDL-ul urmator ar confirma modificarile de proba: le anulam
ROLLBACK;
CREATE OR REPLACE TRIGGER trg_exemplare_casare_au
AFTER UPDATE OF stare ON exemplare
FOR EACH ROW
WHEN (NEW.stare = 'CASAT' AND OLD.stare <> 'CASAT')
BEGIN
  UPDATE rezervari r
  SET    r.stare = 'ANULATA'
  WHERE  r.pk_carte = :NEW.pk_carte
  AND    r.stare = 'ACTIVA'
  AND    NOT EXISTS (SELECT 1
                     FROM   exemplare e
                     WHERE  e.pk_carte = :NEW.pk_carte
                     AND    e.pk_exemplar <> :NEW.pk_exemplar
                     AND    e.stare NOT IN ('PIERDUT', 'CASAT', 'DETERIORAT'));
END;
/

-- prima varianta (trigger de linie) ar da ORA-04091 la executie: o stergem
DROP TRIGGER trg_exemplare_casare_au;

-- DDL-ul urmator ar confirma modificarile de proba: le anulam
ROLLBACK;
CREATE OR REPLACE TRIGGER trg_exemplare_casare
FOR UPDATE OF stare ON exemplare
COMPOUND TRIGGER
  TYPE t_lista IS TABLE OF NUMBER INDEX BY PLS_INTEGER;
  g_carti t_lista;

  AFTER EACH ROW IS
  BEGIN
    IF :NEW.stare = 'CASAT' AND :OLD.stare <> 'CASAT' THEN
      g_carti(g_carti.COUNT + 1) := :NEW.pk_carte;
    END IF;
  END AFTER EACH ROW;

  AFTER STATEMENT IS
  BEGIN
    FOR k IN 1 .. g_carti.COUNT LOOP
      UPDATE rezervari r
      SET    r.stare = 'ANULATA'
      WHERE  r.pk_carte = g_carti(k)
      AND    r.stare = 'ACTIVA'
      AND    NOT EXISTS (SELECT 1 FROM exemplare e
                         WHERE  e.pk_carte = g_carti(k)
                         AND    e.stare NOT IN ('PIERDUT', 'CASAT', 'DETERIORAT'));
    END LOOP;
  END AFTER STATEMENT;
END trg_exemplare_casare;
/

-- 13.15
-- DDL-ul urmator ar confirma modificarile de proba: le anulam
ROLLBACK;
CREATE OR REPLACE VIEW v_raport_lunar AS
WITH luni AS (
  SELECT TRUNC(data_imprumut, 'MM') AS luna FROM imprumuturi
  UNION
  SELECT TRUNC(data_emitere, 'MM') FROM penalitati
  UNION
  SELECT TRUNC(data_plata, 'MM') FROM penalitati WHERE data_plata IS NOT NULL
),
impr AS (
  SELECT TRUNC(data_imprumut, 'MM') AS luna,
         COUNT(*)                   AS nr_imprumuturi,
         COUNT(DISTINCT pk_cititor) AS nr_cititori
  FROM   imprumuturi
  GROUP  BY TRUNC(data_imprumut, 'MM')
),
intarzieri AS (
  SELECT TRUNC(data_returnare, 'MM') AS luna, COUNT(*) AS nr_intarziate
  FROM   imprumuturi
  WHERE  data_returnare > data_scadenta
  GROUP  BY TRUNC(data_returnare, 'MM')
),
emise AS (
  SELECT TRUNC(data_emitere, 'MM') AS luna, SUM(suma) AS suma_emisa
  FROM   penalitati GROUP BY TRUNC(data_emitere, 'MM')
),
incasate AS (
  SELECT TRUNC(data_plata, 'MM') AS luna, SUM(suma) AS suma_incasata
  FROM   penalitati WHERE data_plata IS NOT NULL GROUP BY TRUNC(data_plata, 'MM')
)
SELECT TO_CHAR(l.luna, 'YYYY-MM')   AS luna,
       NVL(i.nr_imprumuturi, 0)     AS nr_imprumuturi,
       NVL(i.nr_cititori, 0)        AS nr_cititori,
       NVL(t.nr_intarziate, 0)      AS returnari_intarziate,
       NVL(e.suma_emisa, 0)         AS penalitati_emise,
       NVL(c.suma_incasata, 0)      AS penalitati_incasate
FROM   luni l
LEFT JOIN impr i       ON i.luna = l.luna
LEFT JOIN intarzieri t ON t.luna = l.luna
LEFT JOIN emise e      ON e.luna = l.luna
LEFT JOIN incasate c   ON c.luna = l.luna;

SELECT * FROM v_raport_lunar ORDER BY luna;

-- modificarile facute de solutii se anuleaza, ca datele de lucru sa ramana neschimbate
ROLLBACK;

-- triggerul 13.14 se sterge: testele verifica baza in starea din lectii
DROP TRIGGER trg_exemplare_casare;
