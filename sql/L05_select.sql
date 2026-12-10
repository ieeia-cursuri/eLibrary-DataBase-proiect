-- =====================================================================
-- Lucrarea 5. Interogari pe o singura tabela
-- Exemplele ghidate ale lucrarii, in ordinea din lectie (docs/05-interogari-o-tabela.md).
-- =====================================================================

-- 5.2.1 Filtrare si ordonare
SELECT titlu, an_aparitie, nr_pagini, limba
FROM   carti
WHERE  an_aparitie > 2000
ORDER  BY an_aparitie DESC, titlu;

-- 5.2.2 Valori lipsa
SELECT nume, prenume, tara
FROM   autori
WHERE  an_nastere IS NULL
ORDER  BY nume;

-- 5.2.3 Cautare in text, indiferent de majuscule
SELECT titlu, an_aparitie
FROM   carti
WHERE  UPPER(titlu) LIKE '%CRIM%';

-- 5.2.4 Expresii calculate si CASE
SELECT cod_inventar,
       pret,
       ROUND(pret) AS pret_rotunjit,
       CASE
         WHEN pret < 50  THEN 'ieftin'
         WHEN pret < 200 THEN 'mediu'
         ELSE 'scump'
       END AS categorie_pret
FROM   exemplare
WHERE  raft = 'T2'
ORDER  BY pret DESC, cod_inventar;

-- 5.2.5 Lucrul cu date calendaristice
SELECT pk_imprumut, pk_exemplar, pk_cititor,
       TO_CHAR(data_imprumut, 'DD.MM.YYYY') AS imprumutat,
       data_returnare - data_imprumut      AS zile_la_cititor
FROM   imprumuturi
WHERE  data_imprumut >= DATE '2026-03-01'
AND    data_imprumut <  DATE '2026-04-01'
ORDER  BY data_imprumut;

-- 5.2.6 Primele N linii
SELECT titlu, nr_pagini
FROM   carti
ORDER  BY nr_pagini DESC
FETCH FIRST 5 ROWS ONLY;
