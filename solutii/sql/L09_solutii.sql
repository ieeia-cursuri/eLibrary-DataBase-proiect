-- =====================================================================
-- Solutiile exercitiilor din Lucrarea 9 (Anexa C), extrase din
-- solutii/09-modificari-tranzactii.md. Se ruleaza automat in teste, pe datele de lucru.
-- Nu este inclus 9.16 (doua sesiuni). COMMIT-ul din 9.17 este inlocuit cu ROLLBACK.
-- =====================================================================

-- 9.1
SELECT denumire, oras FROM edituri WHERE denumire = 'Paladin';
UPDATE edituri SET oras = 'Cluj-Napoca' WHERE denumire = 'Paladin';
SELECT denumire, oras FROM edituri WHERE denumire = 'Paladin';

-- 9.2
UPDATE carti SET titlu = UPPER(titlu) WHERE limba = 'engleză';

-- 9.3
UPDATE exemplare SET raft = 'S2' WHERE raft = 'S1';

-- 9.4
UPDATE exemplare SET pret = ROUND(pret * 1.10, 2) WHERE stare = 'NOU';

-- 9.5
UPDATE penalitati p
SET    p.data_plata = TRUNC(SYSDATE)
WHERE  p.data_plata IS NULL
AND    p.pk_imprumut IN (SELECT i.pk_imprumut
                         FROM   imprumuturi i
                         JOIN   cititori ci ON ci.pk_cititor = i.pk_cititor
                         WHERE  ci.nume = 'Rusu' AND ci.prenume = 'Alexandru');

-- 9.6
DELETE FROM rezervari WHERE stare = 'ANULATA';

-- 9.7
UPDATE imprumuturi
SET    data_returnare = TRUNC(SYSDATE)
WHERE  data_returnare IS NULL
AND    pk_cititor = (SELECT pk_cititor FROM cititori WHERE nume = 'Ionescu' AND prenume = 'Maria');

-- 9.8
UPDATE imprumuturi i
SET    i.data_scadenta = i.data_scadenta + 14,
       i.observatii    = TRIM(i.observatii || ' prelungire')
WHERE  i.data_returnare IS NULL
AND    i.data_scadenta >= TRUNC(SYSDATE)
AND    i.pk_cititor IN (SELECT ci.pk_cititor
                        FROM   cititori ci
                        JOIN   categorii_cititori cat ON cat.pk_categorie = ci.pk_categorie
                        WHERE  cat.denumire = 'Student');

-- 9.9
UPDATE cititori ci
SET    ci.activ = 'N'
WHERE  ci.activ = 'D'
AND    ci.data_inscriere < DATE '2025-01-01'
AND    NOT EXISTS (SELECT 1 FROM imprumuturi i
                   WHERE  i.pk_cititor = ci.pk_cititor
                   AND    i.data_imprumut >= DATE '2025-01-01');

-- 9.10
UPDATE rezervari r
SET    r.stare = 'ONORATA'
WHERE  r.stare = 'ACTIVA'
AND    EXISTS (SELECT 1
               FROM   imprumuturi i
               JOIN   exemplare e ON e.pk_exemplar = i.pk_exemplar
               WHERE  i.pk_cititor = r.pk_cititor
               AND    e.pk_carte = r.pk_carte
               AND    i.data_imprumut >= r.data_rezervare);

-- 9.12
DELETE FROM penalitati
WHERE  pk_imprumut IN (SELECT i.pk_imprumut
                       FROM   imprumuturi i JOIN exemplare e ON e.pk_exemplar = i.pk_exemplar
                       JOIN   carti c ON c.pk_carte = e.pk_carte
                       WHERE  c.titlu = 'Ion');
DELETE FROM imprumuturi
WHERE  pk_exemplar IN (SELECT e.pk_exemplar FROM exemplare e JOIN carti c ON c.pk_carte = e.pk_carte
                       WHERE c.titlu = 'Ion');
DELETE FROM exemplare    WHERE pk_carte = (SELECT pk_carte FROM carti WHERE titlu = 'Ion');
DELETE FROM carti_autori WHERE pk_carte = (SELECT pk_carte FROM carti WHERE titlu = 'Ion');
DELETE FROM rezervari    WHERE pk_carte = (SELECT pk_carte FROM carti WHERE titlu = 'Ion');
DELETE FROM carti        WHERE titlu = 'Ion';
ROLLBACK;

-- CREATE TABLE (9.13, 9.14) confirma automat tranzactia: anulam intai modificarile 9.1-9.12
ROLLBACK;

-- 9.13
BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE preturi_noi PURGE';
EXCEPTION
  WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

CREATE TABLE preturi_noi (cod_inventar VARCHAR2(20), pret_nou NUMBER(8,2));
INSERT INTO preturi_noi VALUES ('BIB-0001', 45.00);
INSERT INTO preturi_noi VALUES ('BIB-0002', 45.00);
INSERT INTO preturi_noi VALUES ('BIB-0999', 99.00);

MERGE INTO exemplare e
USING preturi_noi p
ON    (e.cod_inventar = p.cod_inventar)
WHEN MATCHED THEN
  UPDATE SET e.pret = p.pret_nou;

-- anulam MERGE-ul si stergem tabela intermediara
ROLLBACK;
DROP TABLE preturi_noi PURGE;

-- 9.14
BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE imprumuturi_arhiva PURGE';
EXCEPTION
  WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

CREATE TABLE imprumuturi_arhiva AS
SELECT * FROM imprumuturi
WHERE  data_returnare >= DATE '2025-01-01' AND data_returnare < DATE '2026-01-01';

SELECT (SELECT COUNT(*) FROM imprumuturi_arhiva) AS copiate,
       (SELECT COUNT(*) FROM imprumuturi
        WHERE  data_returnare >= DATE '2025-01-01' AND data_returnare < DATE '2026-01-01') AS asteptate
FROM   dual;

DROP TABLE imprumuturi_arhiva PURGE;

-- 9.17
SAVEPOINT inainte_de_imprumut;

INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta)
SELECT (SELECT MIN(e.pk_exemplar)
        FROM   exemplare e JOIN carti c ON c.pk_carte = e.pk_carte
        WHERE  c.titlu = 'Dune'
        AND    e.stare NOT IN ('PIERDUT', 'CASAT', 'DETERIORAT')
        AND    NOT EXISTS (SELECT 1 FROM imprumuturi i
                           WHERE i.pk_exemplar = e.pk_exemplar AND i.data_returnare IS NULL)),
       ci.pk_cititor,
       2,
       TRUNC(SYSDATE),
       TRUNC(SYSDATE) + cat.zile_imprumut
FROM   cititori ci
JOIN   categorii_cititori cat ON cat.pk_categorie = ci.pk_categorie
WHERE  ci.nume = 'Zaharia' AND ci.prenume = 'Paul';

SAVEPOINT dupa_imprumut;

UPDATE rezervari
SET    stare = 'ONORATA'
WHERE  stare = 'ACTIVA'
AND    pk_carte   = (SELECT pk_carte FROM carti WHERE titlu = 'Dune')
AND    pk_cititor = (SELECT pk_cititor FROM cititori WHERE nume = 'Zaharia' AND prenume = 'Paul');

-- verificare; la nevoie: ROLLBACK TO dupa_imprumut  sau  ROLLBACK TO inainte_de_imprumut
-- (in solutie: COMMIT; in teste anulam, ca datele de lucru sa ramana neschimbate)
ROLLBACK;

-- 9.18
UPDATE imprumuturi i
SET    i.data_returnare = i.data_scadenta,
       i.observatii     = 'exemplar pierdut'
WHERE  i.data_returnare IS NULL
AND    i.pk_exemplar IN (SELECT pk_exemplar FROM exemplare WHERE stare = 'PIERDUT');

-- modificarile facute de solutii se anuleaza, ca datele de lucru sa ramana neschimbate
ROLLBACK;
