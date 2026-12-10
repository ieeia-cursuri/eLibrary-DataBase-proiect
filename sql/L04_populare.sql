-- =====================================================================
-- Lucrarea 4. Popularea bazei de date
-- Exemplele ghidate 4.2.2-4.2.4, pe datele de lucru din Anexa B
-- (sql/lab_Anexa_B_date.sql). Exemplul 4.2.1 se ruleaza pe tabelele
-- goale, imediat dupa Anexa A (vezi lectia 4).
-- Scriptul nu schimba datele de lucru: modificarile se anuleaza.
-- =====================================================================

-- 4.2.2 Numarul de linii din fiecare tabela
SELECT 'domenii' AS tabela, COUNT(*) AS nr FROM domenii
UNION ALL SELECT 'edituri', COUNT(*) FROM edituri
UNION ALL SELECT 'autori', COUNT(*) FROM autori
UNION ALL SELECT 'carti', COUNT(*) FROM carti
UNION ALL SELECT 'carti_autori', COUNT(*) FROM carti_autori
UNION ALL SELECT 'exemplare', COUNT(*) FROM exemplare
UNION ALL SELECT 'categorii_cititori', COUNT(*) FROM categorii_cititori
UNION ALL SELECT 'cititori', COUNT(*) FROM cititori
UNION ALL SELECT 'bibliotecari', COUNT(*) FROM bibliotecari
UNION ALL SELECT 'imprumuturi', COUNT(*) FROM imprumuturi
UNION ALL SELECT 'rezervari', COUNT(*) FROM rezervari
UNION ALL SELECT 'penalitati', COUNT(*) FROM penalitati;

-- 4.2.3 Inserarea rezultatului unei interogari: un imprumut cu scadenta
-- calculata din categoria cititorului
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta)
SELECT (SELECT pk_exemplar FROM exemplare WHERE cod_inventar = 'BIB-0002'),
       c.pk_cititor,
       2,
       TRUNC(SYSDATE),
       TRUNC(SYSDATE) + cat.zile_imprumut
FROM   cititori c
JOIN   categorii_cititori cat ON cat.pk_categorie = c.pk_categorie
WHERE  c.email = 'paul.zaharia@exemplu.ro';

SELECT i.pk_imprumut, c.nume, c.prenume, i.data_imprumut, i.data_scadenta
FROM   imprumuturi i JOIN cititori c ON c.pk_cititor = i.pk_cititor
WHERE  c.email = 'paul.zaharia@exemplu.ro';

ROLLBACK;

-- 4.2.4 Copierea unei tabele pentru experimente
-- (blocul sterge copia ramasa de la o rulare anterioara)
BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE carti_copie PURGE';
EXCEPTION
  WHEN OTHERS THEN NULL;
END;
/
CREATE TABLE carti_copie AS SELECT * FROM carti;

SELECT constraint_name, constraint_type, search_condition
FROM   user_constraints
WHERE  table_name = 'CARTI_COPIE';

-- dupa experimente, copia se sterge
DROP TABLE carti_copie PURGE;
