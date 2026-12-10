# Soluții – Lucrarea 9. Modificarea datelor și tranzacții

Exercițiile sunt în [lecția 9](../docs/09-modificari-tranzactii.md). Interogările de mai jos sunt și în [sql/L09_solutii.sql](sql/L09_solutii.sql), rulate de testele proiectului.

**9.1**

```sql
SELECT denumire, oras FROM edituri WHERE denumire = 'Paladin';
UPDATE edituri SET oras = 'Cluj-Napoca' WHERE denumire = 'Paladin';
SELECT denumire, oras FROM edituri WHERE denumire = 'Paladin';
```

**9.2**

```sql
UPDATE carti SET titlu = UPPER(titlu) WHERE limba = 'engleză';
```

**9.3**

```sql
UPDATE exemplare SET raft = 'S2' WHERE raft = 'S1';
```

**9.4**

```sql
UPDATE exemplare SET pret = ROUND(pret * 1.10, 2) WHERE stare = 'NOU';
```

**9.5**

```sql
UPDATE penalitati p
SET    p.data_plata = TRUNC(SYSDATE)
WHERE  p.data_plata IS NULL
AND    p.pk_imprumut IN (SELECT i.pk_imprumut
                         FROM   imprumuturi i
                         JOIN   cititori ci ON ci.pk_cititor = i.pk_cititor
                         WHERE  ci.nume = 'Rusu' AND ci.prenume = 'Alexandru');
```

**9.6**

```sql
DELETE FROM rezervari WHERE stare = 'ANULATA';
```

**9.7**

```sql
UPDATE imprumuturi
SET    data_returnare = TRUNC(SYSDATE)
WHERE  data_returnare IS NULL
AND    pk_cititor = (SELECT pk_cititor FROM cititori WHERE nume = 'Ionescu' AND prenume = 'Maria');
```

**9.8**

```sql
UPDATE imprumuturi i
SET    i.data_scadenta = i.data_scadenta + 14,
       i.observatii    = TRIM(i.observatii || ' prelungire')
WHERE  i.data_returnare IS NULL
AND    i.data_scadenta >= TRUNC(SYSDATE)
AND    i.pk_cititor IN (SELECT ci.pk_cititor
                        FROM   cititori ci
                        JOIN   categorii_cititori cat ON cat.pk_categorie = ci.pk_categorie
                        WHERE  cat.denumire = 'Student');
```

`TRIM` elimină spațiul de la început când observațiile erau `NULL` (concatenarea cu `NULL` dă, în Oracle, celălalt operand).

**9.9**

```sql
UPDATE cititori ci
SET    ci.activ = 'N'
WHERE  ci.activ = 'D'
AND    ci.data_inscriere < DATE '2025-01-01'
AND    NOT EXISTS (SELECT 1 FROM imprumuturi i
                   WHERE  i.pk_cititor = ci.pk_cititor
                   AND    i.data_imprumut >= DATE '2025-01-01');
```

Condiția pe data înscrierii protejează cititorii noi, înscriși în 2025 sau 2026, care încă nu au împrumutat nimic.

**9.10**

```sql
UPDATE rezervari r
SET    r.stare = 'ONORATA'
WHERE  r.stare = 'ACTIVA'
AND    EXISTS (SELECT 1
               FROM   imprumuturi i
               JOIN   exemplare e ON e.pk_exemplar = i.pk_exemplar
               WHERE  i.pk_cititor = r.pk_cititor
               AND    e.pk_carte = r.pk_carte
               AND    i.data_imprumut >= r.data_rezervare);
```

**9.11** Comanda este cea din exemplul ghidat. Condiția `NOT EXISTS (... penalitati ...)` o face idempotentă: la a doua rulare, toate împrumuturile întârziate au deja penalitate, iar SQL Developer afișează `0 rows inserted`.

**9.12** `DELETE FROM carti WHERE titlu = 'Ion'` produce `ORA-02292: integrity constraint violated - child record found`: cartea are exemplare, autori și rezervări. Ordinea corectă este de la copii spre părinte:

```sql
DELETE FROM penalitati
WHERE  pk_imprumut IN (SELECT i.pk_imprumut
                       FROM   imprumuturi i JOIN exemplare e ON e.pk_exemplar = i.pk_exemplar
                       JOIN   carti c ON c.pk_carte = e.pk_carte
                       WHERE  c.titlu = 'Ion');
DELETE FROM imprumuturi
WHERE  pk_exemplar IN (SELECT e.pk_exemplar FROM exemplare e JOIN carti c ON c.pk_carte = e.pk_carte
                       WHERE c.titlu = 'Ion');
DELETE FROM exemplare    WHERE pk_carte = (SELECT pk_carte FROM carti WHERE titlu = 'Ion');
DELETE FROM carti_autori WHERE pk_carte = (SELECT pk_carte FROM carti WHERE titlu = 'Ion');
DELETE FROM rezervari    WHERE pk_carte = (SELECT pk_carte FROM carti WHERE titlu = 'Ion');
DELETE FROM carti        WHERE titlu = 'Ion';
ROLLBACK;
```

În practică, o carte cu istoric de împrumuturi nu se șterge: se păstrează pentru statistici, iar exemplarele se marchează `CASAT`.

**9.13**

```sql
CREATE TABLE preturi_noi (cod_inventar VARCHAR2(20), pret_nou NUMBER(8,2));
INSERT INTO preturi_noi VALUES ('BIB-0001', 45.00);
INSERT INTO preturi_noi VALUES ('BIB-0002', 45.00);
INSERT INTO preturi_noi VALUES ('BIB-0999', 99.00);

MERGE INTO exemplare e
USING preturi_noi p
ON    (e.cod_inventar = p.cod_inventar)
WHEN MATCHED THEN
  UPDATE SET e.pret = p.pret_nou;
```

Lipsa clauzei `WHEN NOT MATCHED` face ca `BIB-0999` să fie ignorat: `2 rows merged`.

**9.14**

```sql
CREATE TABLE imprumuturi_arhiva AS
SELECT * FROM imprumuturi
WHERE  data_returnare >= DATE '2025-01-01' AND data_returnare < DATE '2026-01-01';

SELECT (SELECT COUNT(*) FROM imprumuturi_arhiva) AS copiate,
       (SELECT COUNT(*) FROM imprumuturi
        WHERE  data_returnare >= DATE '2025-01-01' AND data_returnare < DATE '2026-01-01') AS asteptate
FROM   dual;
```

**9.15** (1) A modifică linia și obține un blocaj (*lock*) pe ea. (2) B citește linia fără să aștepte și vede **valoarea veche** (cea confirmată). (3) `UPDATE`-ul din B pe aceeași linie **așteaptă** (foaia de lucru pare „înghețată”). (4) După `COMMIT` sau `ROLLBACK` în A, `UPDATE`-ul din B se execută imediat; B are acum propria tranzacție deschisă, care trebuie la rândul ei încheiată.

**9.16**

```sql
-- A:
UPDATE exemplare SET raft = raft WHERE cod_inventar = 'BIB-0010';
-- B:
UPDATE exemplare SET raft = raft WHERE cod_inventar = 'BIB-0011';
-- A (așteaptă după B):
UPDATE exemplare SET raft = raft WHERE cod_inventar = 'BIB-0011';
-- B (așteaptă după A → ciclu):
UPDATE exemplare SET raft = raft WHERE cod_inventar = 'BIB-0010';
```

După câteva secunde, Oracle detectează ciclul și anulează **comanda** (nu toată tranzacția) uneia dintre sesiuni, de regulă a celei care a început să aștepte prima (aici A), cu `ORA-00060: deadlock detected while waiting for resource`. Cealaltă sesiune rămâne blocată până când prima își încheie tranzacția. Blocajele reciproce se evită modificând liniile mereu în aceeași ordine (de exemplu crescător după cheie).

**9.17**

```sql
SAVEPOINT inainte_de_imprumut;

INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta)
SELECT (SELECT MIN(e.pk_exemplar)
        FROM   exemplare e JOIN carti c ON c.pk_carte = e.pk_carte
        WHERE  c.titlu = 'Dune'
        AND    e.stare NOT IN ('PIERDUT', 'CASAT', 'DETERIORAT')
        AND    NOT EXISTS (SELECT 1 FROM imprumuturi i
                           WHERE i.pk_exemplar = e.pk_exemplar AND i.data_returnare IS NULL)),
       ci.pk_cititor,
       2,
       TRUNC(SYSDATE),
       TRUNC(SYSDATE) + cat.zile_imprumut
FROM   cititori ci
JOIN   categorii_cititori cat ON cat.pk_categorie = ci.pk_categorie
WHERE  ci.nume = 'Zaharia' AND ci.prenume = 'Paul';

SAVEPOINT dupa_imprumut;

UPDATE rezervari
SET    stare = 'ONORATA'
WHERE  stare = 'ACTIVA'
AND    pk_carte   = (SELECT pk_carte FROM carti WHERE titlu = 'Dune')
AND    pk_cititor = (SELECT pk_cititor FROM cititori WHERE nume = 'Zaharia' AND prenume = 'Paul');

-- verificare; la nevoie: ROLLBACK TO dupa_imprumut  sau  ROLLBACK TO inainte_de_imprumut
COMMIT;
```

Dacă nu există niciun exemplar disponibil, subinterogarea returnează `NULL`, iar inserarea eșuează cu `ORA-01400`, ceea ce este comportamentul dorit. Procedura `imprumuta` (Lucrarea 11) tratează acest caz cu un mesaj clar.

**9.18**

```sql
UPDATE imprumuturi i
SET    i.data_returnare = i.data_scadenta,
       i.observatii     = 'exemplar pierdut'
WHERE  i.data_returnare IS NULL
AND    i.pk_exemplar IN (SELECT pk_exemplar FROM exemplare WHERE stare = 'PIERDUT');
```

O comandă `UPDATE` modifică o singură tabelă: starea (în `exemplare`) și împrumutul (în `imprumuturi`) se actualizează prin două comenzi, în aceeași tranzacție. Dacă starea se modifică întâi, comanda de mai sus găsește exemplarele noi pierdute după starea lor; dacă se modifică după, condiția trebuie să le identifice altfel (de exemplu după codul de inventar). Atenție: data returnării nu poate fi anterioară datei împrumutului (constrângerea `ck_imprumuturi_returnare`); dacă scadența a fost modificată manual înainte de data împrumutului, comanda eșuează.
