-- =====================================================================
-- Lucrarea 8. Subinterogari, expresii WITH si functii analitice
-- Exemplele ghidate ale lucrarii, in ordinea din lectie (docs/08-subinterogari-analitice.md).
-- =====================================================================

-- 8.2.1 Subinterogare scalara
SELECT titlu, nr_pagini
FROM   carti
WHERE  nr_pagini > (SELECT AVG(nr_pagini) FROM carti)
ORDER  BY nr_pagini DESC;

-- 8.2.2 Exemplarele disponibile acum: NOT EXISTS
SELECT c.titlu, e.cod_inventar, e.raft
FROM   exemplare e
JOIN   carti c ON c.pk_carte = e.pk_carte
WHERE  e.stare NOT IN ('PIERDUT', 'CASAT')
AND    NOT EXISTS (SELECT 1
                   FROM   imprumuturi i
                   WHERE  i.pk_exemplar = e.pk_exemplar
                   AND    i.data_returnare IS NULL)
AND    c.pk_domeniu = 4
ORDER  BY c.titlu, e.cod_inventar;

-- 8.2.3 Raport pe pasi: clauza WITH
WITH nr_exemplare AS (
  SELECT pk_carte, COUNT(*) AS exemplare
  FROM   exemplare
  GROUP  BY pk_carte
),
statistici_imprumut AS (
  SELECT e.pk_carte,
         COUNT(*)                                                 AS total_imprumuturi,
         SUM(CASE WHEN i.data_returnare IS NULL THEN 1 ELSE 0 END) AS la_cititori
  FROM   imprumuturi i
  JOIN   exemplare e ON e.pk_exemplar = i.pk_exemplar
  GROUP  BY e.pk_carte
)
SELECT c.titlu,
       NVL(ne.exemplare, 0)          AS exemplare,
       NVL(si.la_cititori, 0)        AS la_cititori,
       NVL(si.total_imprumuturi, 0)  AS total_imprumuturi
FROM   carti c
LEFT JOIN nr_exemplare ne        ON ne.pk_carte = c.pk_carte
LEFT JOIN statistici_imprumut si ON si.pk_carte = c.pk_carte
WHERE  c.pk_domeniu IN (12, 13)
ORDER  BY total_imprumuturi DESC, c.titlu;

-- 8.2.4 Clasament cu functii analitice
SELECT ci.nume, ci.prenume,
       COUNT(*)                                             AS nr,
       RANK() OVER (ORDER BY COUNT(*) DESC)                 AS loc,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)     AS procent
FROM   imprumuturi i
JOIN   cititori ci ON ci.pk_cititor = i.pk_cititor
GROUP  BY ci.pk_cititor, ci.nume, ci.prenume
ORDER  BY loc, ci.nume
FETCH FIRST 6 ROWS ONLY;

-- 8.2.5 Linia anterioara: LAG
SELECT i.data_imprumut,
       i.data_returnare,
       LAG(i.data_returnare) OVER (ORDER BY i.data_imprumut)                   AS returnare_anterioara,
       i.data_imprumut - LAG(i.data_returnare) OVER (ORDER BY i.data_imprumut) AS zile_pe_raft
FROM   imprumuturi i
JOIN   exemplare e ON e.pk_exemplar = i.pk_exemplar
WHERE  e.cod_inventar = 'BIB-0001'
AND    i.data_returnare IS NOT NULL
ORDER  BY i.data_imprumut;

-- 8.2.6 Interogari ierarhice
SELECT LPAD(' ', 4 * (LEVEL - 1)) || denumire AS domeniu,
       LEVEL                                  AS nivel,
       SYS_CONNECT_BY_PATH(cod_domeniu, '/')  AS cale
FROM   domenii
START WITH pk_domeniu_parinte IS NULL
CONNECT BY PRIOR pk_domeniu = pk_domeniu_parinte
ORDER SIBLINGS BY denumire;
