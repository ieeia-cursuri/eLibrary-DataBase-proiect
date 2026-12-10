-- =====================================================================
-- Solutiile exercitiilor din Lucrarea 7 (Anexa C), extrase din
-- solutii/07-grupare-rapoarte.md. Se ruleaza automat in teste, pe datele de lucru.
-- =====================================================================

-- 7.1
SELECT (SELECT COUNT(*) FROM carti)     AS nr_carti,
       (SELECT COUNT(*) FROM exemplare) AS nr_exemplare,
       (SELECT COUNT(*) FROM cititori)  AS nr_cititori
FROM   dual;

-- 7.2
SELECT MIN(an_aparitie)          AS cea_mai_veche,
       MAX(an_aparitie)          AS cea_mai_noua,
       ROUND(AVG(nr_pagini), 1)  AS pagini_medii
FROM   carti;

-- 7.3
SELECT limba, COUNT(*) AS nr_carti FROM carti GROUP BY limba ORDER BY nr_carti DESC;

-- 7.4
SELECT stare, COUNT(*) AS nr_exemplare FROM exemplare GROUP BY stare ORDER BY nr_exemplare DESC;

-- 7.5
SELECT cat.denumire, COUNT(ci.pk_cititor) AS nr_cititori
FROM   categorii_cititori cat
LEFT JOIN cititori ci ON ci.pk_categorie = cat.pk_categorie
GROUP  BY cat.pk_categorie, cat.denumire
ORDER  BY cat.denumire;

-- 7.6
SELECT raft, SUM(pret) AS valoare_totala, COUNT(*) AS nr_exemplare
FROM   exemplare
GROUP  BY raft
ORDER  BY raft;

-- 7.7
SELECT e.denumire, COUNT(*) AS nr_carti
FROM   carti c
JOIN   edituri e ON e.pk_editura = c.pk_editura
GROUP  BY e.pk_editura, e.denumire
ORDER  BY nr_carti DESC, e.denumire;

-- 7.8
SELECT d.denumire, COUNT(*) AS nr_carti
FROM   carti c
JOIN   domenii d ON d.pk_domeniu = c.pk_domeniu
GROUP  BY d.pk_domeniu, d.denumire
HAVING COUNT(*) >= 2
ORDER  BY nr_carti DESC;

-- 7.9
SELECT ci.nume, ci.prenume,
       COUNT(i.pk_imprumut) AS nr_imprumuturi,
       MIN(i.data_imprumut) AS primul,
       MAX(i.data_imprumut) AS ultimul
FROM   cititori ci
LEFT JOIN imprumuturi i ON i.pk_cititor = ci.pk_cititor
GROUP  BY ci.pk_cititor, ci.nume, ci.prenume
ORDER  BY nr_imprumuturi DESC;

-- 7.10
SELECT a.nume, a.prenume,
       COUNT(*) AS nr_carti,
       LISTAGG(c.titlu, '; ') WITHIN GROUP (ORDER BY c.an_aparitie) AS titluri
FROM   autori a
JOIN   carti_autori ca ON ca.pk_autor = a.pk_autor
JOIN   carti c         ON c.pk_carte = ca.pk_carte
GROUP  BY a.pk_autor, a.nume, a.prenume
HAVING COUNT(*) >= 2
ORDER  BY nr_carti DESC, a.nume;

-- 7.11
SELECT b.nume, b.prenume, COUNT(i.pk_imprumut) AS nr_imprumuturi_2026
FROM   bibliotecari b
LEFT JOIN imprumuturi i
       ON i.pk_bibliotecar = b.pk_bibliotecar
      AND i.data_imprumut >= DATE '2026-01-01'
      AND i.data_imprumut <  DATE '2027-01-01'
GROUP  BY b.pk_bibliotecar, b.nume, b.prenume
ORDER  BY nr_imprumuturi_2026 DESC;

-- 7.12
SELECT TO_CHAR(data_imprumut, 'YYYY-MM') AS luna, COUNT(*) AS nr_imprumuturi
FROM   imprumuturi
WHERE  data_imprumut >= DATE '2025-01-01' AND data_imprumut < DATE '2026-01-01'
GROUP  BY TO_CHAR(data_imprumut, 'YYYY-MM')
ORDER  BY luna;

-- 7.13
SELECT ci.nume, ci.prenume,
       COUNT(*)                                AS returnari_intarziate,
       SUM(i.data_returnare - i.data_scadenta) AS total_zile
FROM   imprumuturi i
JOIN   cititori ci ON ci.pk_cititor = i.pk_cititor
WHERE  i.data_returnare > i.data_scadenta
GROUP  BY ci.pk_cititor, ci.nume, ci.prenume
HAVING COUNT(*) >= 2
ORDER  BY total_zile DESC;

-- 7.14
SELECT ci.nume, ci.prenume,
       SUM(p.suma)                                             AS total,
       SUM(CASE WHEN p.data_plata IS NOT NULL THEN p.suma ELSE 0 END) AS platit,
       SUM(CASE WHEN p.data_plata IS NULL     THEN p.suma ELSE 0 END) AS de_plata
FROM   penalitati p
JOIN   imprumuturi i ON i.pk_imprumut = p.pk_imprumut
JOIN   cititori ci   ON ci.pk_cititor = i.pk_cititor
GROUP  BY ci.pk_cititor, ci.nume, ci.prenume
ORDER  BY de_plata DESC, total DESC;

-- 7.15
SELECT d.denumire, ROUND(AVG(e.pret), 2) AS pret_mediu
FROM   exemplare e
JOIN   carti c   ON c.pk_carte = e.pk_carte
JOIN   domenii d ON d.pk_domeniu = c.pk_domeniu
GROUP  BY d.pk_domeniu, d.denumire
HAVING AVG(e.pret) > 100
ORDER  BY pret_mediu DESC;

-- 7.16
SELECT c.titlu, COUNT(e.pk_exemplar) AS exemplare, COUNT(ca.pk_autor) AS autori
FROM   carti c
LEFT JOIN exemplare e     ON e.pk_carte = c.pk_carte
LEFT JOIN carti_autori ca ON ca.pk_carte = c.pk_carte
GROUP  BY c.pk_carte, c.titlu;

SELECT c.titlu,
       (SELECT COUNT(*) FROM exemplare e     WHERE e.pk_carte = c.pk_carte)  AS exemplare,
       (SELECT COUNT(*) FROM carti_autori ca WHERE ca.pk_carte = c.pk_carte) AS autori
FROM   carti c
ORDER  BY c.titlu;

-- 7.17
SELECT cat.denumire,
       COUNT(*) AS imprumuturi_incheiate,
       ROUND(100 * SUM(CASE WHEN i.data_returnare > i.data_scadenta THEN 1 ELSE 0 END) / COUNT(*), 2)
         AS rata_intarziere
FROM   imprumuturi i
JOIN   cititori ci            ON ci.pk_cititor = i.pk_cititor
JOIN   categorii_cititori cat ON cat.pk_categorie = ci.pk_categorie
WHERE  i.data_returnare IS NOT NULL
GROUP  BY cat.pk_categorie, cat.denumire
ORDER  BY rata_intarziere DESC;

-- 7.18
SELECT TO_CHAR(data_imprumut, 'fmDay', 'NLS_DATE_LANGUAGE = ROMANIAN') AS zi,
       COUNT(*)                                                       AS nr_imprumuturi
FROM   imprumuturi
GROUP  BY TO_CHAR(data_imprumut, 'fmDay', 'NLS_DATE_LANGUAGE = ROMANIAN'),
          TRUNC(data_imprumut) - TRUNC(data_imprumut, 'IW')
ORDER  BY TRUNC(data_imprumut) - TRUNC(data_imprumut, 'IW');

-- 7.19
SELECT COALESCE(d3.denumire, d2.denumire, d1.denumire) AS domeniu_principal,
       COUNT(*)                                       AS nr_imprumuturi
FROM   imprumuturi i
JOIN   exemplare e  ON e.pk_exemplar = i.pk_exemplar
JOIN   carti c      ON c.pk_carte = e.pk_carte
JOIN   domenii d1   ON d1.pk_domeniu = c.pk_domeniu
LEFT JOIN domenii d2 ON d2.pk_domeniu = d1.pk_domeniu_parinte
LEFT JOIN domenii d3 ON d3.pk_domeniu = d2.pk_domeniu_parinte
GROUP  BY COALESCE(d3.denumire, d2.denumire, d1.denumire)
ORDER  BY nr_imprumuturi DESC;

-- 7.20
SELECT CASE WHEN GROUPING(c.limba) = 1 THEN 'TOTAL' ELSE c.limba END AS limba,
       CASE WHEN GROUPING(e.stare) = 1 THEN 'TOTAL' ELSE e.stare END AS stare,
       COUNT(*)                                                       AS nr_exemplare
FROM   exemplare e
JOIN   carti c ON c.pk_carte = e.pk_carte
GROUP  BY ROLLUP (c.limba, e.stare)
ORDER  BY GROUPING(c.limba), c.limba, GROUPING(e.stare), e.stare;

-- modificarile facute de solutii se anuleaza, ca datele de lucru sa ramana neschimbate
ROLLBACK;
