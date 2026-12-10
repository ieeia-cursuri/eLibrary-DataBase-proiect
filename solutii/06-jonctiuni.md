# Soluții – Lucrarea 6. Joncțiuni: interogări pe mai multe tabele

Exercițiile sunt în [lecția 6](../docs/06-jonctiuni.md). Interogările de mai jos sunt și în [sql/L06_solutii.sql](sql/L06_solutii.sql), rulate de testele proiectului.

**6.1**

```sql
SELECT c.titlu, d.denumire AS domeniu
FROM   carti c
JOIN   domenii d ON d.pk_domeniu = c.pk_domeniu
ORDER  BY c.titlu;
```

**6.2**

```sql
SELECT c.titlu, e.denumire AS editura, c.an_aparitie
FROM   carti c
JOIN   edituri e ON e.pk_editura = c.pk_editura
WHERE  e.oras = 'Iași'
ORDER  BY e.denumire, c.titlu;
```

**6.3**

```sql
SELECT e.cod_inventar, e.stare
FROM   exemplare e
JOIN   carti c ON c.pk_carte = e.pk_carte
WHERE  c.titlu = 'Ion'
ORDER  BY e.cod_inventar;
```

**6.4**

```sql
SELECT ci.nume, ci.prenume, cat.denumire AS categorie, cat.nr_max_imprumuturi, cat.zile_imprumut
FROM   cititori ci
JOIN   categorii_cititori cat ON cat.pk_categorie = ci.pk_categorie
ORDER  BY ci.nume, ci.prenume;
```

**6.5**

```sql
SELECT c.titlu, c.an_aparitie
FROM   carti c
JOIN   carti_autori ca ON ca.pk_carte = c.pk_carte
JOIN   autori a        ON a.pk_autor = ca.pk_autor
WHERE  a.nume = 'Asimov' AND a.prenume = 'Isaac';
```

**6.6**

```sql
SELECT ca.ordine, a.prenume, a.nume
FROM   carti c
JOIN   carti_autori ca ON ca.pk_carte = c.pk_carte
JOIN   autori a        ON a.pk_autor = ca.pk_autor
WHERE  c.titlu = 'Introduction to Algorithms'
ORDER  BY ca.ordine;
```

**6.7**

```sql
SELECT b.nume, b.prenume, s.nume || ' ' || s.prenume AS sef
FROM   bibliotecari b
LEFT JOIN bibliotecari s ON s.pk_bibliotecar = b.pk_sef
ORDER  BY b.pk_bibliotecar;
```

Cu `JOIN` simplu, directoarea bibliotecii (fără șef) nu ar apărea.

**6.8**

```sql
SELECT c.titlu, e.cod_inventar, i.data_imprumut, i.data_returnare
FROM   imprumuturi i
JOIN   cititori ci  ON ci.pk_cititor = i.pk_cititor
JOIN   exemplare e  ON e.pk_exemplar = i.pk_exemplar
JOIN   carti c      ON c.pk_carte = e.pk_carte
WHERE  ci.nume = 'Popescu' AND ci.prenume = 'Andrei'
ORDER  BY i.data_imprumut DESC;
```

**6.9**

```sql
SELECT ci.nume, ci.prenume, c.titlu, i.data_imprumut, i.data_scadenta
FROM   imprumuturi i
JOIN   cititori ci ON ci.pk_cititor = i.pk_cititor
JOIN   exemplare e ON e.pk_exemplar = i.pk_exemplar
JOIN   carti c     ON c.pk_carte = e.pk_carte
WHERE  i.data_returnare IS NULL
ORDER  BY i.data_scadenta;
```

**6.10**

```sql
SELECT c.titlu, NVL(e.denumire, 'autopublicată') AS editura
FROM   carti c
LEFT JOIN edituri e ON e.pk_editura = c.pk_editura
ORDER  BY c.titlu;
```

**6.11**

```sql
SELECT e.denumire
FROM   edituri e
LEFT JOIN carti c ON c.pk_editura = e.pk_editura
WHERE  c.pk_carte IS NULL;
```

**6.12**

```sql
SELECT c.titlu
FROM   carti c
LEFT JOIN exemplare e ON e.pk_carte = c.pk_carte
WHERE  e.pk_exemplar IS NULL;
```

**6.13**

```sql
SELECT c.titlu
FROM   carti c
LEFT JOIN carti_autori ca ON ca.pk_carte = c.pk_carte
WHERE  ca.pk_carte IS NULL;
```

**6.14**

```sql
SELECT ci.nume, ci.prenume
FROM   cititori ci
LEFT JOIN imprumuturi i ON i.pk_cititor = ci.pk_cititor
WHERE  i.pk_imprumut IS NULL;
```

**6.15**

```sql
SELECT ci.nume, ci.prenume, c.titlu, r.data_rezervare
FROM   rezervari r
JOIN   cititori ci ON ci.pk_cititor = r.pk_cititor
JOIN   carti c     ON c.pk_carte = r.pk_carte
WHERE  r.stare = 'ACTIVA'
ORDER  BY r.data_rezervare;
```

**6.16**

```sql
SELECT ci.nume, ci.prenume, c.titlu, p.suma, p.data_emitere
FROM   penalitati p
JOIN   imprumuturi i ON i.pk_imprumut = p.pk_imprumut
JOIN   cititori ci   ON ci.pk_cititor = i.pk_cititor
JOIN   exemplare e   ON e.pk_exemplar = i.pk_exemplar
JOIN   carti c       ON c.pk_carte = e.pk_carte
WHERE  p.data_plata IS NULL
ORDER  BY ci.nume, p.data_emitere;
```

**6.17**

```sql
SELECT d.denumire AS domeniu, p.denumire AS parinte, b.denumire AS bunic
FROM   domenii d
JOIN   domenii p ON p.pk_domeniu = d.pk_domeniu_parinte
JOIN   domenii b ON b.pk_domeniu = p.pk_domeniu_parinte;
```

**6.18**

```sql
SELECT DISTINCT c1.titlu AS carte_1, c2.titlu AS carte_2
FROM   carti_autori a1
JOIN   carti_autori a2 ON a2.pk_autor = a1.pk_autor AND a2.pk_carte > a1.pk_carte
JOIN   carti c1        ON c1.pk_carte = a1.pk_carte
JOIN   carti c2        ON c2.pk_carte = a2.pk_carte
ORDER  BY 1, 2;
```

**6.19**

```sql
SELECT e.cod_inventar, c.titlu, ci.nume, ci.prenume,
       GREATEST(TRUNC(SYSDATE) - i.data_scadenta, 0) AS zile_intarziere
FROM   imprumuturi i
JOIN   exemplare e ON e.pk_exemplar = i.pk_exemplar
JOIN   carti c     ON c.pk_carte = e.pk_carte
JOIN   cititori ci ON ci.pk_cititor = i.pk_cititor
WHERE  i.data_returnare IS NULL
ORDER  BY zile_intarziere DESC;
```

**6.20**

```sql
WITH rezervate_neimprumutate AS (
  SELECT pk_cititor, pk_carte FROM rezervari
  MINUS
  SELECT i.pk_cititor, e.pk_carte
  FROM   imprumuturi i JOIN exemplare e ON e.pk_exemplar = i.pk_exemplar
)
SELECT ci.nume, ci.prenume, c.titlu
FROM   rezervate_neimprumutate r
JOIN   cititori ci ON ci.pk_cititor = r.pk_cititor
JOIN   carti c     ON c.pk_carte = r.pk_carte
ORDER  BY ci.nume;
```

**6.21**

```sql
SELECT nume, prenume, 'autor' AS rol FROM autori
UNION ALL
SELECT nume, prenume, 'cititor' AS rol FROM cititori
UNION ALL
SELECT nume, prenume, 'bibliotecar' AS rol FROM bibliotecari
ORDER  BY nume, prenume, rol;
```

*Corectură față de îndrumarul tipărit:* acolo aliasul `rol` apărea doar în prima ramură. Cu trei ramuri, Oracle 21c respinge `ORDER BY ... rol` cu `ORA-00904: "ROL": invalid identifier` (cu două ramuri interogarea trece). Scrieți aliasul în fiecare ramură sau ordonați după poziție: `ORDER BY 1, 2, 3`.

**6.22**

```sql
SELECT DISTINCT ci.nume, ci.prenume
FROM   cititori ci
JOIN   imprumuturi i   ON i.pk_cititor = ci.pk_cititor
JOIN   exemplare e     ON e.pk_exemplar = i.pk_exemplar
JOIN   carti_autori ca ON ca.pk_carte = e.pk_carte
JOIN   autori a        ON a.pk_autor = ca.pk_autor
WHERE  a.tara = 'România'
ORDER  BY ci.nume, ci.prenume;
```
