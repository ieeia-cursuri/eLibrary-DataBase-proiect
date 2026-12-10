-- =====================================================================
-- Solutiile exercitiilor din Lucrarea 5 (Anexa C), extrase din
-- solutii/05-interogari-o-tabela.md. Se ruleaza automat in teste, pe datele de lucru.
-- =====================================================================

-- 5.1
SELECT denumire, oras FROM edituri ORDER BY denumire;

-- 5.2
SELECT titlu, an_aparitie FROM carti WHERE limba = 'engleză' ORDER BY titlu;

-- 5.3
SELECT titlu, an_aparitie FROM carti WHERE an_aparitie BETWEEN 1900 AND 1950 ORDER BY an_aparitie;

-- 5.4
SELECT nume, prenume FROM autori WHERE tara = 'România' ORDER BY nume, prenume;

-- 5.5
SELECT nume, prenume FROM cititori WHERE telefon IS NULL;

-- 5.6
SELECT cod_inventar, stare FROM exemplare WHERE stare IN ('DETERIORAT', 'PIERDUT', 'CASAT');

-- 5.7
SELECT titlu FROM carti WHERE titlu LIKE 'M%' OR titlu LIKE '%Database%' ORDER BY titlu;

-- 5.8
SELECT DISTINCT tara FROM autori ORDER BY tara;

-- 5.9
SELECT nume || ', ' || prenume || ' (' || NVL(TO_CHAR(an_nastere), '?') || '–'
       || NVL(TO_CHAR(an_deces), '?') || ')' AS autor
FROM   autori
ORDER  BY nume, prenume;

-- 5.10
SELECT nume, prenume, an_deces - an_nastere AS varsta_la_deces
FROM   autori
WHERE  an_deces IS NOT NULL
ORDER  BY varsta_la_deces DESC;

-- 5.11
SELECT UPPER(nume) || ' ' || SUBSTR(prenume, 1, 1) || '.' AS cititor,
       SUBSTR(email, INSTR(email, '@') + 1)               AS domeniu_email
FROM   cititori
ORDER  BY nume, prenume;

-- 5.12
SELECT pk_imprumut, pk_cititor, data_scadenta, data_returnare,
       data_returnare - data_scadenta AS zile_intarziere
FROM   imprumuturi
WHERE  data_returnare > data_scadenta
ORDER  BY zile_intarziere DESC, pk_imprumut
FETCH FIRST 10 ROWS ONLY;

-- 5.13
SELECT cod_inventar,
       TO_CHAR(data_achizitie, 'fmDD month YYYY', 'NLS_DATE_LANGUAGE = ROMANIAN') AS achizitionat,
       pret
FROM   exemplare
ORDER  BY data_achizitie DESC
FETCH FIRST 5 ROWS ONLY;

-- 5.14
SELECT nume, prenume, data_nasterii
FROM   cititori
WHERE  TO_CHAR(data_nasterii, 'DY', 'NLS_DATE_LANGUAGE = ENGLISH') = 'SUN';

-- 5.15
SELECT nume, prenume FROM autori ORDER BY nume;
SELECT nume, prenume FROM autori ORDER BY NLSSORT(nume, 'NLS_SORT = ROMANIAN');

-- 5.16
SELECT nume, prenume, data_inscriere
FROM   cititori
WHERE  data_inscriere >= ADD_MONTHS(TRUNC(SYSDATE), -12)
ORDER  BY data_inscriere;

-- 5.17
SELECT pk_imprumut, pk_exemplar, pk_cititor,
       TRUNC(SYSDATE) - data_imprumut AS zile_scurse,
       CASE
         WHEN data_scadenta >= TRUNC(SYSDATE)
           THEN 'în termen (mai sunt ' || (data_scadenta - TRUNC(SYSDATE)) || ' zile)'
         ELSE 'restant de ' || (TRUNC(SYSDATE) - data_scadenta) || ' zile'
       END AS situatie
FROM   imprumuturi
WHERE  data_returnare IS NULL
ORDER  BY data_scadenta;

-- 5.18
SELECT nume, prenume FROM cititori ORDER BY nume, prenume OFFSET 5 ROWS FETCH NEXT 5 ROWS ONLY;   -- pagina 2
SELECT nume, prenume FROM cititori ORDER BY nume, prenume OFFSET 15 ROWS FETCH NEXT 5 ROWS ONLY;  -- pagina 4

-- 5.19
SELECT titlu, REGEXP_COUNT(titlu, '[^ ]+') AS nr_cuvinte
FROM   carti
WHERE  REGEXP_COUNT(titlu, '[^ ]+') >= 3
ORDER  BY nr_cuvinte DESC, titlu;

-- 5.20
SELECT e.cod_inventar,
       e.raft || '/' || LPAD(e.pk_exemplar, 4, '0') || '/'
       || UPPER(SUBSTR((SELECT c.titlu FROM carti c WHERE c.pk_carte = e.pk_carte), 1, 3)) AS eticheta
FROM   exemplare e
ORDER  BY e.pk_exemplar;

-- 5.21
SELECT titlu, isbn, REGEXP_SUBSTR(isbn, '[^-]+', 1, 3) AS grup_3 FROM carti ORDER BY pk_carte;

-- modificarile facute de solutii se anuleaza, ca datele de lucru sa ramana neschimbate
ROLLBACK;
