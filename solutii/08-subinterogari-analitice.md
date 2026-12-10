# Soluții – Lucrarea 8. Subinterogări, expresii WITH și funcții analitice

Exercițiile sunt în [lecția 8](../docs/08-subinterogari-analitice.md). Interogările de mai jos sunt și în [sql/L08_solutii.sql](sql/L08_solutii.sql), rulate de testele proiectului.

**8.1**

```sql
SELECT titlu, nr_pagini FROM carti WHERE nr_pagini = (SELECT MAX(nr_pagini) FROM carti);
```

**8.2**

```sql
SELECT nume, prenume
FROM   cititori
WHERE  pk_cititor IN (SELECT pk_cititor FROM rezervari WHERE stare = 'ACTIVA')
ORDER  BY nume;
```

**8.3**

```sql
SELECT c.titlu
FROM   carti c
WHERE  EXISTS (SELECT 1 FROM exemplare e WHERE e.pk_carte = c.pk_carte AND e.stare = 'NOU')
ORDER  BY c.titlu;
```

**8.4**

```sql
SELECT nume, prenume, an_nastere
FROM   autori
WHERE  an_nastere < (SELECT an_nastere FROM autori WHERE nume = 'Eminescu' AND prenume = 'Mihai')
ORDER  BY an_nastere;
```

**8.5**

```sql
SELECT c.titlu,
       (SELECT COUNT(*) FROM exemplare e WHERE e.pk_carte = c.pk_carte) AS nr_exemplare
FROM   carti c
ORDER  BY nr_exemplare DESC, c.titlu;
```

**8.6**

```sql
SELECT e.cod_inventar, e.pret, c.titlu
FROM   exemplare e
JOIN   carti c ON c.pk_carte = e.pk_carte
WHERE  e.pret > (SELECT AVG(e2.pret) FROM exemplare e2 WHERE e2.pk_carte = e.pk_carte)
ORDER  BY c.titlu;
```

**8.7**

```sql
SELECT c.titlu
FROM   carti c
WHERE  NOT EXISTS (SELECT 1
                   FROM   exemplare e
                   WHERE  e.pk_carte = c.pk_carte
                   AND    e.stare NOT IN ('PIERDUT', 'CASAT')
                   AND    NOT EXISTS (SELECT 1 FROM imprumuturi i
                                      WHERE  i.pk_exemplar = e.pk_exemplar
                                      AND    i.data_returnare IS NULL))
ORDER  BY c.titlu;
```

Cu datele de referință: *Baze de date relaționale. Culegere de probleme* (fără exemplare), precum și *Câinele din Baskerville*, *Mașini electrice* și *Plumb*, al căror unic exemplar este la un cititor.

**8.8**

```sql
SELECT ci.nume, ci.prenume
FROM   cititori ci
JOIN   categorii_cititori cat ON cat.pk_categorie = ci.pk_categorie
WHERE  (SELECT COUNT(*) FROM imprumuturi i
        WHERE  i.pk_cititor = ci.pk_cititor AND i.data_returnare IS NULL) >= cat.nr_max_imprumuturi
OR     EXISTS (SELECT 1
               FROM   penalitati p
               JOIN   imprumuturi i ON i.pk_imprumut = p.pk_imprumut
               WHERE  i.pk_cititor = ci.pk_cititor
               AND    p.data_plata IS NULL)
ORDER  BY ci.nume;
```

**8.9**

```sql
SELECT ci.nume, ci.prenume, c.titlu, r.data_rezervare
FROM   rezervari r
JOIN   cititori ci ON ci.pk_cititor = r.pk_cititor
JOIN   carti c     ON c.pk_carte = r.pk_carte
WHERE  r.stare = 'ACTIVA'
AND    EXISTS (SELECT 1
               FROM   exemplare e
               WHERE  e.pk_carte = r.pk_carte
               AND    e.stare NOT IN ('PIERDUT', 'CASAT', 'DETERIORAT')
               AND    NOT EXISTS (SELECT 1 FROM imprumuturi i
                                  WHERE  i.pk_exemplar = e.pk_exemplar
                                  AND    i.data_returnare IS NULL));
```

**8.10**

```sql
WITH nr AS (
  SELECT ci.pk_cititor, ci.nume, ci.prenume, COUNT(i.pk_imprumut) AS nr_imprumuturi
  FROM   cititori ci
  LEFT JOIN imprumuturi i ON i.pk_cititor = ci.pk_cititor
  GROUP  BY ci.pk_cititor, ci.nume, ci.prenume
)
SELECT nume, prenume, nr_imprumuturi
FROM   nr
WHERE  nr_imprumuturi > (SELECT AVG(nr_imprumuturi) FROM nr)
ORDER  BY nr_imprumuturi DESC;
```

Media include și cititorii fără împrumuturi (cu valoarea 0); dacă joncțiunea ar fi internă, media ar fi mai mare.

**8.11**

```sql
WITH pe_carte AS (
  SELECT d.denumire AS domeniu, c.titlu, COUNT(*) AS nr,
         RANK() OVER (PARTITION BY d.pk_domeniu ORDER BY COUNT(*) DESC) AS loc
  FROM   imprumuturi i
  JOIN   exemplare e ON e.pk_exemplar = i.pk_exemplar
  JOIN   carti c     ON c.pk_carte = e.pk_carte
  JOIN   domenii d   ON d.pk_domeniu = c.pk_domeniu
  GROUP  BY d.pk_domeniu, d.denumire, c.pk_carte, c.titlu
)
SELECT domeniu, titlu, nr
FROM   pe_carte
WHERE  loc = 1
ORDER  BY domeniu, titlu;
```

**8.12**

```sql
SELECT ed.denumire,
       COUNT(i.pk_imprumut)                                AS nr_imprumuturi,
       DENSE_RANK() OVER (ORDER BY COUNT(i.pk_imprumut) DESC) AS loc
FROM   edituri ed
LEFT JOIN carti c       ON c.pk_editura = ed.pk_editura
LEFT JOIN exemplare e   ON e.pk_carte = c.pk_carte
LEFT JOIN imprumuturi i ON i.pk_exemplar = e.pk_exemplar
GROUP  BY ed.pk_editura, ed.denumire
ORDER  BY loc, ed.denumire;
```

**8.13**

```sql
SELECT i.data_imprumut,
       i.data_imprumut - LAG(i.data_imprumut) OVER (ORDER BY i.data_imprumut, i.pk_imprumut) AS zile_de_la_anteriorul
FROM   imprumuturi i
JOIN   cititori ci ON ci.pk_cititor = i.pk_cititor
WHERE  ci.nume = 'Ionescu' AND ci.prenume = 'Maria'
ORDER  BY i.data_imprumut;
```

Pentru toți cititorii deodată, se adaugă `PARTITION BY i.pk_cititor` în clauza `OVER`. Primul împrumut are valoarea `NULL`.

**8.14**

```sql
SELECT c.titlu
FROM   carti c
WHERE  NOT EXISTS (SELECT 1
                   FROM   exemplare e
                   JOIN   imprumuturi i ON i.pk_exemplar = e.pk_exemplar
                   WHERE  e.pk_carte = c.pk_carte)
ORDER  BY c.titlu;

SELECT c.titlu
FROM   carti c
LEFT JOIN (exemplare e JOIN imprumuturi i ON i.pk_exemplar = e.pk_exemplar)
       ON e.pk_carte = c.pk_carte
WHERE  i.pk_imprumut IS NULL
ORDER  BY c.titlu;
```

Ambele interogări returnează un singur titlu, *Baze de date relaționale. Culegere de probleme*, care nu are exemplare. Paranteza din a doua variantă este importantă: joncțiunea externă se face cu rezultatul joncțiunii interne exemplare–împrumuturi.

**8.15**

```sql
WITH clasament AS (
  SELECT cat.denumire AS categorie, ci.nume, ci.prenume,
         COUNT(i.pk_imprumut) AS nr,
         RANK() OVER (PARTITION BY cat.pk_categorie ORDER BY COUNT(i.pk_imprumut) DESC) AS loc
  FROM   cititori ci
  JOIN   categorii_cititori cat ON cat.pk_categorie = ci.pk_categorie
  LEFT JOIN imprumuturi i       ON i.pk_cititor = ci.pk_cititor
  GROUP  BY cat.pk_categorie, cat.denumire, ci.pk_cititor, ci.nume, ci.prenume
)
SELECT categorie, loc, nume, prenume, nr
FROM   clasament
WHERE  loc <= 2
ORDER  BY categorie, loc;
```

**8.16**

```sql
SELECT TO_CHAR(TRUNC(data_imprumut, 'MM'), 'YYYY-MM')                    AS luna,
       COUNT(*)                                                         AS nr,
       SUM(COUNT(*)) OVER (ORDER BY TRUNC(data_imprumut, 'MM'))         AS cumulat
FROM   imprumuturi
WHERE  data_imprumut >= DATE '2026-01-01' AND data_imprumut < DATE '2027-01-01'
GROUP  BY TRUNC(data_imprumut, 'MM')
ORDER  BY TRUNC(data_imprumut, 'MM');
```

`SUM(COUNT(*)) OVER (...)`: funcția analitică se aplică rezultatului grupării.

**8.17**

```sql
SELECT e.cod_inventar, c.titlu, MAX(i.data_imprumut) AS ultimul_imprumut
FROM   exemplare e
JOIN   carti c ON c.pk_carte = e.pk_carte
LEFT JOIN imprumuturi i ON i.pk_exemplar = e.pk_exemplar
WHERE  e.stare NOT IN ('PIERDUT', 'CASAT')
GROUP  BY e.pk_exemplar, e.cod_inventar, c.titlu
HAVING MAX(i.data_imprumut) IS NULL
    OR MAX(i.data_imprumut) < TRUNC(SYSDATE) - 180
ORDER  BY ultimul_imprumut NULLS FIRST;
```

**8.18**

```sql
SELECT ci.nume, ci.prenume
FROM   cititori ci
WHERE  NOT EXISTS (
         SELECT 1
         FROM   carti_autori ca
         JOIN   autori a ON a.pk_autor = ca.pk_autor
         WHERE  a.nume = 'Rebreanu' AND a.prenume = 'Liviu'
         AND    NOT EXISTS (SELECT 1
                            FROM   imprumuturi i
                            JOIN   exemplare e ON e.pk_exemplar = i.pk_exemplar
                            WHERE  i.pk_cititor = ci.pk_cititor
                            AND    e.pk_carte = ca.pk_carte));
```

Citire: „cititorii pentru care nu există nicio carte a lui Rebreanu pe care să nu o fi împrumutat”. O variantă echivalentă numără: cititorii pentru care numărul de cărți distincte ale autorului împrumutate este egal cu numărul total de cărți ale autorului.

**8.19**

```sql
SELECT LPAD(' ', 4 * (LEVEL - 1)) || nume || ' ' || prenume  AS angajat,
       LEVEL                                                  AS nivel,
       LTRIM(SYS_CONNECT_BY_PATH(nume, ' > '), ' > ')         AS lant
FROM   bibliotecari
START WITH pk_sef IS NULL
CONNECT BY PRIOR pk_bibliotecar = pk_sef
ORDER SIBLINGS BY nume;
```

**8.20**

```sql
WITH arbore (pk_domeniu, denumire, nivel, cale) AS (
  SELECT pk_domeniu, denumire, 1, CAST(cod_domeniu AS VARCHAR2(200))
  FROM   domenii
  WHERE  pk_domeniu_parinte IS NULL
  UNION ALL
  SELECT d.pk_domeniu, d.denumire, a.nivel + 1, a.cale || '/' || d.cod_domeniu
  FROM   domenii d
  JOIN   arbore a ON d.pk_domeniu_parinte = a.pk_domeniu
)
SELECT LPAD(' ', 4 * (nivel - 1)) || denumire AS domeniu, nivel, cale
FROM   arbore
ORDER  BY cale;
```

Ordonarea după cale păstrează fiecare subdomeniu sub părintele său (în locul clauzei `ORDER SIBLINGS BY`). Oracle cere lista de coloane după numele expresiei recursive.

**8.21**

```sql
WITH subarbori AS (
  SELECT CONNECT_BY_ROOT pk_domeniu AS radacina, pk_domeniu
  FROM   domenii
  CONNECT BY PRIOR pk_domeniu = pk_domeniu_parinte
)
SELECT d.denumire,
       (SELECT COUNT(*) FROM carti c WHERE c.pk_domeniu = d.pk_domeniu) AS carti_proprii,
       COUNT(c.pk_carte)                                                AS carti_subarbore
FROM   subarbori s
JOIN   domenii d  ON d.pk_domeniu = s.radacina
LEFT JOIN carti c ON c.pk_domeniu = s.pk_domeniu
GROUP  BY d.pk_domeniu, d.denumire
ORDER  BY d.pk_domeniu;
```

Fără `START WITH`, parcurgerea ierarhică pornește din **fiecare** domeniu, iar `CONNECT_BY_ROOT` reține domeniul de pornire. Astfel, `subarbori` conține câte o linie pentru fiecare pereche (domeniu, descendent al său, inclusiv el însuși); de exemplu, pentru *Informatică* conține *Informatică*, *Baze de date* și *Programare*.
