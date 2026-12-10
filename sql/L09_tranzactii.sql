-- =====================================================================
-- Lucrarea 9. Modificarea datelor si tranzactii
-- Exemplele ghidate ale lucrarii, in ordinea din lectie (docs/09-modificari-tranzactii.md).
--
-- Scriptul NU schimba datele de lucru: fiecare grup de modificari se
-- incheie cu ROLLBACK. Comenzile care trebuie sa dea eroare sunt puse
-- intr-un bloc PL/SQL care afiseaza eroarea, ca scriptul sa continue.
-- Rulati-l cu F5 (Run Script), cu Autocommit dezactivat.
-- =====================================================================
SET SERVEROUTPUT ON

-- 9.2.1 Returnarea unei carti
-- pasul 1: SELECT cu aceeasi conditie ca viitorul UPDATE
SELECT i.pk_imprumut, i.data_imprumut, i.data_scadenta
FROM   imprumuturi i
JOIN   exemplare e ON e.pk_exemplar = i.pk_exemplar
WHERE  e.cod_inventar = 'BIB-0001'
AND    i.data_returnare IS NULL;

-- pasul 2: UPDATE (SQL Developer afiseaza numarul de linii modificate)
UPDATE imprumuturi
SET    data_returnare = TRUNC(SYSDATE)
WHERE  pk_exemplar = (SELECT pk_exemplar FROM exemplare WHERE cod_inventar = 'BIB-0001')
AND    data_returnare IS NULL;

-- 9.2.2 Prelungirea imprumuturilor
UPDATE imprumuturi i
SET    i.data_scadenta = i.data_scadenta + 7,
       i.observatii    = 'prelungit cu 7 zile'
WHERE  i.data_returnare IS NULL
AND    i.data_scadenta >= TRUNC(SYSDATE)
AND    i.pk_cititor IN (SELECT ci.pk_cititor
                        FROM   cititori ci
                        JOIN   categorii_cititori cat ON cat.pk_categorie = ci.pk_categorie
                        WHERE  cat.denumire = 'Cadru didactic');

SELECT pk_imprumut, pk_cititor, data_scadenta, observatii
FROM   imprumuturi
WHERE  observatii = 'prelungit cu 7 zile';

-- 9.2.3 Generarea penalitatilor (idempotenta: a doua rulare nu mai insereaza nimic)
INSERT INTO penalitati (pk_imprumut, suma, data_emitere)
SELECT i.pk_imprumut,
       (i.data_returnare - i.data_scadenta) * cat.penalitate_zi,
       i.data_returnare
FROM   imprumuturi i
JOIN   cititori ci            ON ci.pk_cititor = i.pk_cititor
JOIN   categorii_cititori cat ON cat.pk_categorie = ci.pk_categorie
WHERE  i.data_returnare > i.data_scadenta
AND    NOT EXISTS (SELECT 1 FROM penalitati p WHERE p.pk_imprumut = i.pk_imprumut);

-- 9.2.4 Stergerea datelor cu dependente (eroare asteptata: ORA-02292)
BEGIN
  DELETE FROM cititori WHERE email = 'andrei.popescu@exemplu.ro';
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/

-- anulam exemplele 9.2.1-9.2.3 INAINTE de CREATE TABLE: comanda DDL
-- de la 9.2.5 ar confirma automat tranzactia deschisa
ROLLBACK;

-- 9.2.5 Sincronizarea cu MERGE
-- (tabela intermediara se sterge daca a ramas de la o rulare anterioara)
BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE reguli_noi PURGE';
EXCEPTION
  WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

CREATE TABLE reguli_noi (denumire VARCHAR2(50), nr_max NUMBER(2), zile NUMBER(3), penalitate NUMBER(6,2));
INSERT INTO reguli_noi VALUES ('Student', 4, 14, 0.50);
INSERT INTO reguli_noi VALUES ('Masterand', 4, 21, 0.50);
INSERT INTO reguli_noi VALUES ('Extern', 2, 10, 1.50);

MERGE INTO categorii_cititori c
USING reguli_noi r
ON    (c.denumire = r.denumire)
WHEN MATCHED THEN
  UPDATE SET c.nr_max_imprumuturi = r.nr_max, c.zile_imprumut = r.zile, c.penalitate_zi = r.penalitate
WHEN NOT MATCHED THEN
  INSERT (denumire, nr_max_imprumuturi, zile_imprumut, penalitate_zi)
  VALUES (r.denumire, r.nr_max, r.zile, r.penalitate);

SELECT denumire, nr_max_imprumuturi, zile_imprumut, penalitate_zi
FROM   categorii_cititori
ORDER  BY denumire;

-- anulam MERGE-ul si stergem tabela intermediara
ROLLBACK;
DROP TABLE reguli_noi PURGE;

-- 9.2.6 Puncte de salvare
UPDATE imprumuturi SET data_returnare = TRUNC(SYSDATE)
WHERE  pk_exemplar = (SELECT pk_exemplar FROM exemplare WHERE cod_inventar = 'BIB-0014')
AND    data_returnare IS NULL;

SAVEPOINT dupa_returnare;

UPDATE exemplare SET stare = 'DETERIORAT' WHERE cod_inventar = 'BIB-0014';

SAVEPOINT dupa_stare;

-- suma negativa: incalca ck_penalitati_suma (eroare asteptata: ORA-02290)
BEGIN
  INSERT INTO penalitati (pk_imprumut, suma, data_emitere)
  VALUES ((SELECT MAX(pk_imprumut) FROM imprumuturi
           WHERE pk_exemplar = (SELECT pk_exemplar FROM exemplare WHERE cod_inventar = 'BIB-0014')),
          -50, TRUNC(SYSDATE));
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/

ROLLBACK TO dupa_stare;

-- returnarea si starea noua au ramas
SELECT e.cod_inventar, e.stare, i.pk_imprumut, i.data_returnare
FROM   exemplare e
JOIN   imprumuturi i ON i.pk_exemplar = e.pk_exemplar
WHERE  e.cod_inventar = 'BIB-0014'
ORDER  BY i.pk_imprumut DESC
FETCH FIRST 1 ROW ONLY;

-- in aplicatia reala aici ar urma COMMIT; in laborator pastram datele de referinta
ROLLBACK;
