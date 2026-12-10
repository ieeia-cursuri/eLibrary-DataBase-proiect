# Soluții – Lucrarea 4. Popularea bazei de date

Exercițiile sunt în [lecția 4](../docs/04-popularea-bazei.md). Interogările de mai jos sunt și în [sql/L04_solutii.sql](sql/L04_solutii.sql), rulate de testele proiectului.

**4.1**

```sql
INSERT INTO edituri (denumire, oras) VALUES ('Litera', 'București');
SELECT denumire, oras, tara FROM edituri WHERE denumire = 'Litera';
```

**4.2**

```sql
INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara)
VALUES ('Slavici', 'Ioan', 1848, 1925, 'România');
```

**4.3**

```sql
INSERT INTO carti (titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini)
VALUES ('Moara cu noroc',
        (SELECT pk_editura FROM edituri WHERE denumire = 'Litera'),
        (SELECT pk_domeniu FROM domenii WHERE cod_domeniu = 'ROM'),
        1881, 160);

INSERT INTO carti_autori (pk_carte, pk_autor, ordine)
VALUES ((SELECT pk_carte FROM carti WHERE titlu = 'Moara cu noroc'),
        (SELECT pk_autor FROM autori WHERE nume = 'Slavici' AND prenume = 'Ioan'),
        1);
```

**4.4**

```sql
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, raft)
VALUES ('BIB-0100', (SELECT pk_carte FROM carti WHERE titlu = 'Moara cu noroc'), TRUNC(SYSDATE), 32.50, 'R1');
INSERT INTO exemplare (cod_inventar, pk_carte, data_achizitie, pret, raft)
VALUES ('BIB-0101', (SELECT pk_carte FROM carti WHERE titlu = 'Moara cu noroc'), TRUNC(SYSDATE), 32.50, 'R1');
```

Starea primește valoarea implicită `BUN`.

**4.5**

```sql
INSERT INTO cititori (nume, prenume, email, pk_categorie)
VALUES ('Studentescu', 'Ana', 'ana.studentescu@exemplu.ro',
        (SELECT pk_categorie FROM categorii_cititori WHERE denumire = 'Student'));
```

**4.6** Interogarea cu `UNION ALL` din exemplul ghidat. După exercițiile 4.1–4.5 apar o editură, un autor, o carte, o legătură carte–autor, două exemplare și un cititor în plus.

**4.7**

```sql
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, data_imprumut, data_scadenta)
SELECT (SELECT pk_exemplar FROM exemplare WHERE cod_inventar = 'BIB-0100'),
       c.pk_cititor,
       TRUNC(SYSDATE),
       TRUNC(SYSDATE) + cat.zile_imprumut
FROM   cititori c
JOIN   categorii_cititori cat ON cat.pk_categorie = c.pk_categorie
WHERE  c.email = 'ana.studentescu@exemplu.ro';
```

**4.8**

```sql
-- ORA-02291: exemplar inexistent
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, data_imprumut, data_scadenta)
VALUES (9999, 1, DATE '2026-11-01', DATE '2026-11-15');
-- ORA-02290: scadența înaintea împrumutului
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, data_imprumut, data_scadenta)
VALUES (2, 1, DATE '2026-11-15', DATE '2026-11-01');
-- ORA-00001: cod de inventar duplicat
INSERT INTO exemplare (cod_inventar, pk_carte) VALUES ('BIB-0001', 1);
-- ORA-02290: stare nepermisă
INSERT INTO exemplare (cod_inventar, pk_carte, stare) VALUES ('BIB-0200', 1, 'IMPRUMUTAT');
```

**4.9**

```sql
INSERT INTO cititori (nume, prenume, pk_categorie, data_inscriere, activ)
VALUES ('Test', 'Default', 4, DEFAULT, DEFAULT);
```

`DEFAULT` cere valoarea implicită a coloanei (data curentă, respectiv `'D'`). `NULL` cere explicit absența valorii; deoarece `data_inscriere` este `NOT NULL`, inserarea cu `NULL` produce `ORA-01400`.

**4.10** Înainte de `COMMIT`, a doua sesiune nu vede autorul inserat (consistența la citire: fiecare sesiune vede doar datele confirmate și propriile modificări). După `COMMIT` în prima sesiune, autorul devine vizibil și în a doua.

**4.11**

```sql
CREATE TABLE carti_engleza AS SELECT * FROM carti WHERE limba = 'engleză';

SELECT constraint_name, constraint_type, search_condition
FROM   user_constraints
WHERE  table_name = 'CARTI_ENGLEZA';
```

Tabela are doar constrângeri de tip `C` cu nume de sistem (`SYS_C…`), corespunzătoare restricțiilor `NOT NULL`; nu are cheie primară, chei străine, `UNIQUE` sau celelalte `CHECK`.

**4.12** Enunțul cere o singură comandă `INSERT ALL`, dar pe tabela `domenii` aceasta eșuează:

```sql
INSERT ALL
  INTO domenii (cod_domeniu, denumire) VALUES ('IST', 'Istorie')
  INTO domenii (cod_domeniu, denumire) VALUES ('ART', 'Artă')
SELECT * FROM dual;
```

```text
ORA-00001: unique constraint (BIB_6403_1.PK_DOMENII) violated
```

Într-o comandă `INSERT ALL`, generatorul coloanei de identitate (ca și `secventa.NEXTVAL`) se evaluează **o singură dată pentru fiecare linie a subinterogării**, nu pentru fiecare ramură `INTO`. Subinterogarea `SELECT * FROM dual` are o linie, deci ambele domenii primesc aceeași cheie. `INSERT ALL` este potrivit pentru tabelele fără identitate sau cu cheia dată explicit. Pentru domenii, o singură comandă corectă este `INSERT ... SELECT`, în care fiecare domeniu este o linie a subinterogării:

```sql
INSERT INTO domenii (cod_domeniu, denumire)
SELECT 'IST', 'Istorie' FROM dual UNION ALL
SELECT 'ART', 'Artă'    FROM dual;
```

**4.13** După importul fișierului în tabela `carti_import` (coloanele `isbn`, `titlu`, `editura`, `cod_domeniu`, `an`), întâi se adaugă editurile lipsă, apoi cărțile:

```sql
INSERT INTO edituri (denumire)
SELECT DISTINCT ci.editura
FROM   carti_import ci
WHERE  NOT EXISTS (SELECT 1 FROM edituri e WHERE e.denumire = ci.editura);

INSERT INTO carti (isbn, titlu, pk_editura, pk_domeniu, an_aparitie)
SELECT ci.isbn, ci.titlu, e.pk_editura, d.pk_domeniu, ci.an
FROM   carti_import ci
JOIN   edituri e ON e.denumire = ci.editura
JOIN   domenii d ON d.cod_domeniu = ci.cod_domeniu;
```

Titlul *Fram, ursul polar* conține o virgulă și este scris, de aceea, între ghilimele în fișierul CSV; asistentul de import le interpretează corect. Editura *Editura Nouă* (și *Litera*, dacă nu ați rezolvat 4.1) este creată de prima comandă.

**4.14** Un script SQL rulat cu `F5` continuă după o eroare, deci primele comenzi rămân executate, iar `COMMIT`-ul final le-ar confirma. Soluții: comanda `WHENEVER SQLERROR EXIT ROLLBACK` la începutul scriptului sau, mai elegant, un bloc PL/SQL:

```sql
BEGIN
  INSERT INTO autori (nume, prenume) VALUES ('Autor', 'Nou');
  INSERT INTO carti (titlu, pk_editura, pk_domeniu, an_aparitie)
  VALUES ('Carte nouă', (SELECT pk_editura FROM edituri WHERE denumire = 'Polirom'),
          (SELECT pk_domeniu FROM domenii WHERE cod_domeniu = 'ROM'), 2026);
  INSERT INTO carti_autori (pk_carte, pk_autor, ordine)
  SELECT c.pk_carte, a.pk_autor, ROW_NUMBER() OVER (ORDER BY a.nume)
  FROM   carti c, autori a
  WHERE  c.titlu = 'Carte nouă'
  AND    ((a.nume, a.prenume) IN (('Rebreanu', 'Liviu'), ('Preda', 'Marin'), ('Autor', 'Nou')));
  INSERT INTO exemplare (cod_inventar, pk_carte) SELECT 'BIB-0300', pk_carte FROM carti WHERE titlu = 'Carte nouă';
  INSERT INTO exemplare (cod_inventar, pk_carte) SELECT 'BIB-0301', pk_carte FROM carti WHERE titlu = 'Carte nouă';
  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    RAISE;   -- eroarea este transmisă mai departe, după anulare
END;
/
```

**4.15** Generatorul coloanei de identitate nu știe de valoarea inserată manual. Când contorul lui ajunge la 1000, inserarea următoare produce `ORA-00001`. Comanda `ALTER TABLE ... (START WITH LIMIT VALUE)` repornește generatorul de la cea mai mare valoare existentă în coloană, eliminând riscul. Regula practică: nu se inserează valori explicite în coloanele de identitate.
