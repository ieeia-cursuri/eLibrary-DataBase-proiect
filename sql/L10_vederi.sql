-- =====================================================================
-- Lucrarea 10. Vederi, indecsi si drepturi de acces
-- Exemplele ghidate ale lucrarii, in ordinea din lectie (docs/10-vederi-indecsi-drepturi.md).
-- Se ruleaza in contul echipei (bib_6403_1). Partea echipei vecine este
-- in sql/L10_vederi_vecin.sql. Scriptul poate fi rulat din nou.
-- =====================================================================
SET SERVEROUTPUT ON

-- 10.2.1 O vedere pentru catalog
CREATE OR REPLACE VIEW v_catalog AS
SELECT c.pk_carte,
       c.titlu,
       (SELECT LISTAGG(a.prenume || ' ' || a.nume, ', ') WITHIN GROUP (ORDER BY ca.ordine)
        FROM   carti_autori ca JOIN autori a ON a.pk_autor = ca.pk_autor
        WHERE  ca.pk_carte = c.pk_carte)                                  AS autori,
       e.denumire                                                         AS editura,
       d.denumire                                                         AS domeniu,
       c.an_aparitie,
       c.limba,
       (SELECT COUNT(*) FROM exemplare x
        WHERE  x.pk_carte = c.pk_carte AND x.stare NOT IN ('PIERDUT', 'CASAT')) AS exemplare,
       (SELECT COUNT(*) FROM exemplare x
        WHERE  x.pk_carte = c.pk_carte AND x.stare NOT IN ('PIERDUT', 'CASAT')
        AND    NOT EXISTS (SELECT 1 FROM imprumuturi i
                           WHERE i.pk_exemplar = x.pk_exemplar AND i.data_returnare IS NULL)) AS disponibile
FROM   carti c
LEFT JOIN edituri e ON e.pk_editura = c.pk_editura
JOIN   domenii d    ON d.pk_domeniu = c.pk_domeniu;

SELECT titlu, autori, exemplare, disponibile
FROM   v_catalog
WHERE  domeniu = 'Roman'
ORDER  BY titlu;

-- 10.2.2 O vedere care restrictioneaza modificarile
CREATE OR REPLACE VIEW v_carti_engleza AS
SELECT pk_carte, isbn, titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini, limba
FROM   carti
WHERE  limba = 'engleză'
WITH CHECK OPTION;

-- eroare asteptata: ORA-01402 (blocul o afiseaza, ca scriptul sa continue)
BEGIN
  UPDATE v_carti_engleza SET limba = 'română' WHERE titlu = 'Clean Code';
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/

-- 10.2.3 Un index si planul de executie
-- (indexul se sterge daca a ramas de la o rulare anterioara)
BEGIN
  EXECUTE IMMEDIATE 'DROP INDEX ix_cititori_nume_upper';
EXCEPTION
  WHEN OTHERS THEN IF SQLCODE != -1418 THEN RAISE; END IF;
END;
/

CREATE INDEX ix_cititori_nume_upper ON cititori (UPPER(nume));

EXPLAIN PLAN FOR
SELECT * FROM cititori WHERE UPPER(nume) = 'IONESCU';

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);

-- 10.2.4 Drepturi de acces intre echipe
-- in contul bib_6403_1; continuarea, in contul bib_6403_2: sql/L10_vederi_vecin.sql
GRANT SELECT ON v_catalog TO bib_6403_2;
