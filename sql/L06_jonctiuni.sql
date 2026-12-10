-- =====================================================================
-- Lucrarea 6. Jonctiuni: interogari pe mai multe tabele
-- Exemplele ghidate ale lucrarii, in ordinea din lectie (docs/06-jonctiuni.md).
-- =====================================================================

-- 6.2.1 Jonctiune interna: cartea, editura si domeniul
SELECT c.titlu, e.denumire AS editura, d.denumire AS domeniu
FROM   carti c
JOIN   edituri e ON e.pk_editura = c.pk_editura
JOIN   domenii d ON d.pk_domeniu = c.pk_domeniu
ORDER  BY d.denumire, c.titlu;

-- 6.2.2 Jonctiune externa: pastram toate cartile
SELECT c.titlu, NVL(e.denumire, '(fără editură)') AS editura
FROM   carti c
LEFT JOIN edituri e ON e.pk_editura = c.pk_editura
WHERE  c.pk_domeniu = 12
ORDER  BY c.titlu;

-- 6.2.3 Relatia mai-multi-la-mai-multi: carti si autori
SELECT c.titlu, ca.ordine, a.prenume || ' ' || a.nume AS autor
FROM   carti c
JOIN   carti_autori ca ON ca.pk_carte = c.pk_carte
JOIN   autori a        ON a.pk_autor  = ca.pk_autor
WHERE  c.pk_domeniu IN (12, 13)
ORDER  BY c.titlu, ca.ordine;

-- 6.2.4 Un drum lung: fisa unui imprumut
SELECT i.pk_imprumut,
       ci.nume || ' ' || ci.prenume AS cititor,
       c.titlu,
       ex.cod_inventar,
       b.nume AS bibliotecar,
       i.data_imprumut,
       i.data_returnare
FROM   imprumuturi i
JOIN   cititori ci     ON ci.pk_cititor     = i.pk_cititor
JOIN   exemplare ex    ON ex.pk_exemplar    = i.pk_exemplar
JOIN   carti c         ON c.pk_carte        = ex.pk_carte
LEFT JOIN bibliotecari b ON b.pk_bibliotecar = i.pk_bibliotecar
WHERE  i.data_imprumut >= DATE '2026-06-01'
AND    i.data_imprumut <  DATE '2026-07-01'
ORDER  BY i.data_imprumut;

-- 6.2.5 „Ce lipseste?”: jonctiune externa si IS NULL
SELECT a.nume, a.prenume
FROM   autori a
LEFT JOIN carti_autori ca ON ca.pk_autor = a.pk_autor
WHERE  ca.pk_autor IS NULL;

-- 6.2.6 Auto-jonctiunea: domeniul si domeniul parinte
SELECT d.cod_domeniu, d.denumire, p.denumire AS domeniu_parinte
FROM   domenii d
LEFT JOIN domenii p ON p.pk_domeniu = d.pk_domeniu_parinte
ORDER  BY p.denumire NULLS FIRST, d.denumire;

-- 6.2.7 Operatori pe multimi
SELECT pk_cititor FROM imprumuturi
INTERSECT
SELECT pk_cititor FROM rezervari
ORDER  BY 1;
