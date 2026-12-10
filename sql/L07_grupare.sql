-- =====================================================================
-- Lucrarea 7. Gruparea datelor si rapoarte statistice
-- Exemplele ghidate ale lucrarii, in ordinea din lectie (docs/07-grupare-rapoarte.md).
-- =====================================================================

-- 7.2.1 Numarul de exemplare pentru fiecare carte
SELECT c.titlu, COUNT(e.pk_exemplar) AS nr_exemplare
FROM   carti c
LEFT JOIN exemplare e ON e.pk_carte = c.pk_carte
GROUP  BY c.pk_carte, c.titlu
ORDER  BY nr_exemplare DESC, c.titlu
FETCH FIRST 6 ROWS ONLY;

-- 7.2.2 Cele mai imprumutate carti
SELECT c.titlu, COUNT(*) AS nr_imprumuturi
FROM   imprumuturi i
JOIN   exemplare e ON e.pk_exemplar = i.pk_exemplar
JOIN   carti c     ON c.pk_carte = e.pk_carte
GROUP  BY c.pk_carte, c.titlu
ORDER  BY nr_imprumuturi DESC
FETCH FIRST 5 ROWS ONLY;

-- 7.2.3 Autorii unei carti pe o singura linie
SELECT c.titlu,
       LISTAGG(a.nume, ', ') WITHIN GROUP (ORDER BY ca.ordine) AS autori
FROM   carti c
JOIN   carti_autori ca ON ca.pk_carte = c.pk_carte
JOIN   autori a        ON a.pk_autor = ca.pk_autor
GROUP  BY c.pk_carte, c.titlu
HAVING COUNT(*) > 1
ORDER  BY c.titlu;

-- 7.2.4 Statistici pe categorii de cititori
SELECT cat.denumire,
       COUNT(*)                                                       AS imprumuturi,
       ROUND(AVG(i.data_returnare - i.data_imprumut), 1)              AS zile_medii,
       SUM(CASE WHEN i.data_returnare > i.data_scadenta THEN 1 ELSE 0 END) AS cu_intarziere
FROM   imprumuturi i
JOIN   cititori ci            ON ci.pk_cititor = i.pk_cititor
JOIN   categorii_cititori cat ON cat.pk_categorie = ci.pk_categorie
WHERE  i.data_returnare IS NOT NULL
GROUP  BY cat.denumire
ORDER  BY imprumuturi DESC;

-- 7.2.5 Filtrarea grupurilor: HAVING
SELECT ci.nume, ci.prenume, COUNT(*) AS nr_imprumuturi
FROM   imprumuturi i
JOIN   cititori ci ON ci.pk_cititor = i.pk_cititor
GROUP  BY ci.pk_cititor, ci.nume, ci.prenume
HAVING COUNT(*) >= 15
ORDER  BY nr_imprumuturi DESC;

-- 7.2.6 Subtotaluri cu ROLLUP
SELECT EXTRACT(YEAR FROM data_imprumut)    AS an,
       TO_CHAR(data_imprumut, 'Q')         AS trimestru,
       COUNT(*)                            AS nr_imprumuturi
FROM   imprumuturi
WHERE  data_imprumut < DATE '2026-10-01'
GROUP  BY ROLLUP (EXTRACT(YEAR FROM data_imprumut), TO_CHAR(data_imprumut, 'Q'))
ORDER  BY an, trimestru;
