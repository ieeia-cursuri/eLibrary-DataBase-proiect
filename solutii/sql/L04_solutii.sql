-- =====================================================================
-- Solutiile exercitiilor din Lucrarea 4 care se pot rula pe datele de
-- lucru. Toate inserarile se anuleaza la final (ROLLBACK), ca datele sa
-- ramana cele din Anexa B. Nu sunt incluse: 4.8 (erori intentionate),
-- 4.10 (doua sesiuni), 4.13 (import din fisier), 4.14 (COMMIT) si 4.15.
-- =====================================================================

-- 4.1
INSERT INTO edituri (denumire, oras) VALUES ('Litera', 'București');
SELECT denumire, oras, tara FROM edituri WHERE denumire = 'Litera';

-- 4.2
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara)
VALUES ('Slavici', 'Ioan', 1848, 1925, 'România');

-- 4.3
INSERT INTO carti (titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini)
VALUES ('Moara cu noroc',
        (SELECT pk_editura FROM edituri WHERE denumire = 'Litera'),
        (SELECT pk_domeniu FROM domenii WHERE cod_domeniu = 'ROM'),
        1881, 160);

INSERT INTO carti_autori (pk_carte, pk_autor, ordine)
VALUES ((SELECT pk_carte FROM carti WHERE titlu = 'Moara cu noroc'),
        (SELECT pk_autor FROM autori WHERE nume = 'Slavici' AND prenume = 'Ioan'),
        1);

-- 4.4
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, raft)
VALUES ('BIB-0100', (SELECT pk_carte FROM carti WHERE titlu = 'Moara cu noroc'), TRUNC(SYSDATE), 32.50, 'R1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, raft)
VALUES ('BIB-0101', (SELECT pk_carte FROM carti WHERE titlu = 'Moara cu noroc'), TRUNC(SYSDATE), 32.50, 'R1');

-- 4.5
INSERT INTO cititori (nume, prenume, email, pk_categorie)
VALUES ('Studentescu', 'Ana', 'ana.studentescu@exemplu.ro',
        (SELECT pk_categorie FROM categorii_cititori WHERE denumire = 'Student'));

-- 4.7
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, data_imprumut, data_scadenta)
SELECT (SELECT pk_exemplar FROM exemplare WHERE cod_inventar = 'BIB-0100'),
       c.pk_cititor,
       TRUNC(SYSDATE),
       TRUNC(SYSDATE) + cat.zile_imprumut
FROM   cititori c
JOIN   categorii_cititori cat ON cat.pk_categorie = c.pk_categorie
WHERE  c.email = 'ana.studentescu@exemplu.ro';

-- 4.9
INSERT INTO cititori (nume, prenume, pk_categorie, data_inscriere, activ)
VALUES ('Test', 'Default', 4, DEFAULT, DEFAULT);

-- 4.12 (INSERT ALL genereaza o singura valoare de identitate pentru ambele
-- randuri si esueaza cu ORA-00001; varianta corecta: INSERT ... SELECT)
INSERT INTO domenii (cod_domeniu, denumire)
SELECT 'IST', 'Istorie' FROM dual UNION ALL
SELECT 'ART', 'Artă'    FROM dual;

-- 4.6 numarul de linii, dupa exercitiile de mai sus
SELECT 'edituri' AS tabela, COUNT(*) AS nr FROM edituri
UNION ALL SELECT 'autori', COUNT(*) FROM autori
UNION ALL SELECT 'carti', COUNT(*) FROM carti
UNION ALL SELECT 'exemplare', COUNT(*) FROM exemplare
UNION ALL SELECT 'cititori', COUNT(*) FROM cititori
UNION ALL SELECT 'imprumuturi', COUNT(*) FROM imprumuturi
UNION ALL SELECT 'domenii', COUNT(*) FROM domenii;

ROLLBACK;

-- 4.11 (comanda DDL: se ruleaza dupa ROLLBACK, apoi copia se sterge)
BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE carti_engleza PURGE';
EXCEPTION
  WHEN OTHERS THEN NULL;
END;
/
CREATE TABLE carti_engleza AS SELECT * FROM carti WHERE limba = 'engleză';

SELECT constraint_name, constraint_type, search_condition
FROM   user_constraints
WHERE  table_name = 'CARTI_ENGLEZA';

DROP TABLE carti_engleza PURGE;
