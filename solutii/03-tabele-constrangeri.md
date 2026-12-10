# Soluții – Lucrarea 3. Crearea tabelelor și a constrângerilor

Exercițiile sunt în [lecția 3](../docs/03-tabele-constrangeri.md). Interogările de mai jos sunt și în [sql/L03_solutii.sql](sql/L03_solutii.sql), rulate de testele proiectului.

**3.1 – 3.4, 3.7 – 3.10, 3.13** Comenzile `CREATE TABLE` pentru toate tabelele se găsesc în Anexa A. Verificați-le pe ale voastre față de acestea: nume de constrângeri, tipuri, valori implicite și condiții `CHECK`.

**3.5**

```sql
SELECT t.table_name, COUNT(c.column_name) AS nr_coloane
FROM   user_tables t
JOIN   user_tab_columns c ON c.table_name = t.table_name
GROUP  BY t.table_name
ORDER  BY t.table_name;
```

**3.6**

```sql
INSERT INTO edituri (denumire, oras) VALUES ('Editura Test', 'Iași');
SELECT denumire, oras, tara FROM edituri WHERE denumire = 'Editura Test';   -- tara = 'România'
ROLLBACK;
```

**3.11** Cu un exemplar, un cititor și un bibliotecar existenți (de exemplu cu identificatorul 1):

```sql
-- exemplar inexistent: ORA-02291 (fk_imprumuturi_exemplar)
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, data_imprumut, data_scadenta)
VALUES (9999, 1, DATE '2026-11-01', DATE '2026-11-15');

-- data împrumutului lipsă: ORA-01400
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, data_scadenta) VALUES (1, 1, DATE '2026-11-15');

-- scadența înaintea împrumutului: ORA-02290 (ck_imprumuturi_scadenta)
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, data_imprumut, data_scadenta)
VALUES (1, 1, DATE '2026-11-15', DATE '2026-11-01');

-- returnarea înaintea împrumutului: ORA-02290 (ck_imprumuturi_returnare)
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, data_imprumut, data_scadenta, data_returnare)
VALUES (1, 1, DATE '2026-11-01', DATE '2026-11-15', DATE '2026-10-30');
```

**3.12**

```sql
ALTER TABLE edituri ADD (website VARCHAR2(200));
ALTER TABLE edituri RENAME COLUMN website TO site_web;
ALTER TABLE edituri DROP COLUMN site_web;
```

**3.14** Comanda produce eroarea `ORA-02436: date or system variable wrongly specified in CHECK constraint`: o constrângere trebuie să dea același rezultat oricând este verificată, iar `SYSDATE` se schimbă. O constrângere acceptată, care exclude datele evident greșite:

```sql
ALTER TABLE cititori ADD CONSTRAINT ck_cititori_nastere
  CHECK (data_nasterii > DATE '1900-01-01');
```

Regula „data nașterii nu este în viitor” se impune printr-un trigger (Lucrarea 12).

**3.15** Indecșii sunt cei din secțiunea 13 a scriptului din Anexa A. Cheile străine fără index pe prima poziție:

```sql
SELECT cc.table_name, cc.column_name, c.constraint_name
FROM   user_constraints c
JOIN   user_cons_columns cc ON cc.constraint_name = c.constraint_name
WHERE  c.constraint_type = 'R'
AND    NOT EXISTS (SELECT 1
                   FROM   user_ind_columns ic
                   WHERE  ic.table_name = cc.table_name
                   AND    ic.column_name = cc.column_name
                   AND    ic.column_position = 1)
ORDER  BY cc.table_name;
```

**3.16**

```sql
COMMENT ON TABLE  exemplare IS 'Exemplarele fizice ale cărților';
COMMENT ON COLUMN exemplare.stare IS 'NOU, BUN, UZAT, DETERIORAT, PIERDUT, CASAT';
COMMENT ON COLUMN cititori.activ IS 'D = activ, N = inactiv';
COMMENT ON COLUMN carti_autori.ordine IS 'Poziția autorului pe copertă';

SELECT table_name, comments FROM user_tab_comments WHERE comments IS NOT NULL;
SELECT table_name, column_name, comments FROM user_col_comments WHERE comments IS NOT NULL;
```

**3.17** Diferențele tipice: lungimi diferite ale coloanelor text, constrângeri fără nume, lipsa valorilor implicite, chei străine uitate. După rularea Anexei A, toate echipele au aceeași structură.
