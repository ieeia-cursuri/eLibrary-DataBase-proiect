# Lucrarea 9. Modificarea datelor și tranzacții

> [!IMPORTANT]
> **Obiectivele lucrării**
>
> - modificați și ștergeți date în siguranță, verificând întâi liniile afectate;
> - folosiți subinterogări în comenzile `UPDATE`, `DELETE` și `INSERT`;
> - sincronizați o tabelă cu o sursă de date prin `MERGE`;
> - grupați operațiile în tranzacții, cu puncte de salvare;
> - observați blocările și consistența la citire între două sesiuni.

## 9.1 Obiectivul etapei

Modifici și ștergi date în siguranță: verifici întâi liniile afectate cu un `SELECT`, folosești subinterogări în `UPDATE`, `DELETE` și `INSERT`, sincronizezi o tabelă cu `MERGE` și grupezi operațiile în tranzacții, cu puncte de salvare. Exemplele ghidate sunt în `sql/L09_tranzactii.sql`, un script care anulează la final toate modificările.

## 9.2 Ce trebuie să știi dinainte

> [!NOTE]
> **Înainte de a începe**
>
> Rulați din nou scripturile din anexele A și B, pentru a lucra pe datele de referință. Capitolele 14 și 15 din curs tratează comenzile DML și tranzacțiile. Țineți SQL Developer cu **Autocommit** dezactivat (setarea implicită).

Subinterogările și `NOT EXISTS` sunt în [Lucrarea 8](08-subinterogari-analitice.md). Constrângerile care pot respinge o modificare (chei străine, `CHECK`) sunt în [Lucrarea 3](03-tabele-constrangeri.md). În [Lucrarea 4](04-popularea-bazei.md) ați văzut că o comandă DDL confirmă automat tranzacția în curs.

Rezultatele de mai jos au fost obținute pe 10.12.2026. Exemplele lucrează cu împrumuturile în curs, deci la altă dată numărul de linii afectate poate fi altul.

## 9.3 Noțiuni esențiale

```sql
UPDATE tabela SET coloana = valoare [, coloana2 = valoare2] WHERE conditie;
DELETE FROM tabela WHERE conditie;
MERGE INTO tinta t USING sursa s ON (conditie_potrivire)
  WHEN MATCHED     THEN UPDATE SET ...
  WHEN NOT MATCHED THEN INSERT (...) VALUES (...);
```

> [!TIP]
> **Bune practici: Regula celor trei pași**
>
> 1. Scrieți întâi un `SELECT` cu exact aceeași clauză `WHERE` și verificați liniile returnate.
> 1. Transformați-l în `UPDATE` sau `DELETE` și comparați numărul de linii afectate, raportat de SQL Developer, cu cel așteptat.
> 1. Confirmați cu `COMMIT` doar dacă rezultatul este corect; altfel, `ROLLBACK`.

| **Comandă** | **Efect asupra tranzacției** |
|---|---|
| `COMMIT` | confirmă definitiv toate modificările tranzacției curente |
| `ROLLBACK` | anulează toate modificările tranzacției curente |
| `SAVEPOINT p` | marchează un punct intermediar |
| `ROLLBACK TO p` | anulează doar modificările de după punctul `p` |
| orice comandă DDL (`CREATE`, `ALTER`, `DROP`, `TRUNCATE`) | confirmă automat tranzacția în curs |

## 9.4 Returnarea unei cărți

### Teorie

`UPDATE tabela SET coloana = valoare WHERE condiție` modifică liniile care îndeplinesc condiția. Condiția poate conține o subinterogare. **Regula celor trei pași** protejează datele: rulați întâi un `SELECT` cu exact aceeași condiție, apoi `UPDATE`, apoi comparați numărul de linii modificate cu cel așteptat înainte de `COMMIT`.

### În proiect

Cititorul *Popescu Andrei* aduce înapoi exemplarul `BIB-0001`. Verificăm întâi împrumutul în curs:

```sql
SELECT i.pk_imprumut, i.data_imprumut, i.data_scadenta
FROM   imprumuturi i
JOIN   exemplare e ON e.pk_exemplar = i.pk_exemplar
WHERE  e.cod_inventar = 'BIB-0001'
AND    i.data_returnare IS NULL;
```

Apoi completăm data returnării, cu aceeași condiție:

```sql
UPDATE imprumuturi
SET    data_returnare = TRUNC(SYSDATE)
WHERE  pk_exemplar = (SELECT pk_exemplar FROM exemplare WHERE cod_inventar = 'BIB-0001')
AND    data_returnare IS NULL;
```

Fișierul: [sql/L09_tranzactii.sql](../sql/L09_tranzactii.sql), secțiunea `-- 9.2.1`.

### Rezultat

Împrumutul în curs al exemplarului:

| PK_IMPRUMUT | DATA_IMPRUMUT | DATA_SCADENTA |
|---|---|---|
| 178 | 30.11.2026 | 14.12.2026 |

Mesajul comenzii `UPDATE` confirmă că a fost modificată exact linia găsită de `SELECT`:

```text
1 row updated.
```

## 9.5 Prelungirea împrumuturilor

### Teorie

Un singur `UPDATE` poate modifica mai multe coloane (separate prin virgulă în `SET`) și mai multe linii. Valoarea nouă poate depinde de cea veche (`data_scadenta + 7`). Condiția cu `IN (subinterogare)` alege liniile după date din alte tabele.

### În proiect

Biblioteca prelungește cu 7 zile toate împrumuturile în curs ale cadrelor didactice care nu au depășit scadența:

```sql
UPDATE imprumuturi i
SET    i.data_scadenta = i.data_scadenta + 7,
       i.observatii    = 'prelungit cu 7 zile'
WHERE  i.data_returnare IS NULL
AND    i.data_scadenta >= TRUNC(SYSDATE)
AND    i.pk_cititor IN (SELECT ci.pk_cititor
                        FROM   cititori ci
                        JOIN   categorii_cititori cat ON cat.pk_categorie = ci.pk_categorie
                        WHERE  cat.denumire = 'Cadru didactic');
```

Fișierul: [sql/L09_tranzactii.sql](../sql/L09_tranzactii.sql), secțiunea `-- 9.2.2`.

### Rezultat

```text
1 row updated.
```

La data rulării, un singur cadru didactic avea un împrumut în curs, nerestant:

| PK_IMPRUMUT | PK_CITITOR | DATA_SCADENTA | OBSERVATII |
|---|---|---|---|
| 180 | 10 | 04.01.2027 | prelungit cu 7 zile |

Scadența a fost mutată de la 28.12.2026 la 04.01.2027.

## 9.6 Generarea penalităților

### Teorie

`INSERT INTO tabela (coloane) SELECT ...` inserează toate liniile returnate de interogare, cu o singură comandă. O comandă este **idempotentă** dacă rularea ei repetată are același efect ca o singură rulare; aici, `NOT EXISTS` exclude împrumuturile care au deja penalitate.

### În proiect

După returnări, penalitățile se calculează pentru toate împrumuturile încheiate cu întârziere care nu au încă penalitate. O singură comandă `INSERT ... SELECT` rezolvă problema pentru toate liniile:

```sql
INSERT INTO penalitati (pk_imprumut, suma, data_emitere)
SELECT i.pk_imprumut,
       (i.data_returnare - i.data_scadenta) * cat.penalitate_zi,
       i.data_returnare
FROM   imprumuturi i
JOIN   cititori ci            ON ci.pk_cititor = i.pk_cititor
JOIN   categorii_cititori cat ON cat.pk_categorie = ci.pk_categorie
WHERE  i.data_returnare > i.data_scadenta
AND    NOT EXISTS (SELECT 1 FROM penalitati p WHERE p.pk_imprumut = i.pk_imprumut);
```

Condiția `NOT EXISTS` face comanda **idempotentă**: poate fi rulată de mai multe ori fără a crea penalități duble.

Fișierul: [sql/L09_tranzactii.sql](../sql/L09_tranzactii.sql), secțiunea `-- 9.2.3`.

### Rezultat

```text
0 rows created.
```

Toate împrumuturile încheiate cu întârziere din datele de lucru au deja penalitate (testul din Lucrarea 4 verifică acest lucru), iar returnarea de la 9.2.1 este în termen. Comanda nu inserează nimic, iar o a doua rulare dă același rezultat: aceasta este idempotența. Exercițiul 9.11 cere verificarea după o returnare întârziată.

## 9.7 Ștergerea datelor cu dependențe

### Teorie

`DELETE FROM tabela WHERE condiție` șterge linii. O cheie străină fără `ON DELETE` interzice ștergerea unei linii părinte care are linii copil (`ORA-02292`). Ștergerea **logică** (o coloană `activ = 'N'`) păstrează istoricul și este, de obicei, alegerea corectă pentru entitățile cu istoric.

### În proiect

```sql
DELETE FROM cititori WHERE email = 'andrei.popescu@exemplu.ro';
```

```text
ORA-02292: integrity constraint (BIB_6403_1.FK_REZERVARI_CITITOR) violated - child record found
```
Un cititor cu istoric de împrumuturi nu poate fi șters fără a pierde istoricul. În practică, cititorul se **dezactivează** (`UPDATE cititori SET activ = 'N'`), iar istoricul rămâne.

Fișierul: [sql/L09_tranzactii.sql](../sql/L09_tranzactii.sql), secțiunea `-- 9.2.4`.

### Rezultat

Cititorul are rezervări și împrumuturi. Oracle raportează prima cheie străină care blochează ștergerea; la rularea noastră a fost cea din `rezervari`. Fișierul [sql/L09_tranzactii.sql](../sql/L09_tranzactii.sql) pune comanda într-un bloc PL/SQL care afișează eroarea, ca scriptul să poată continua.

## 9.8 Sincronizarea cu MERGE

### Teorie

`MERGE` compară o tabelă țintă cu o sursă, linie cu linie, după condiția din `ON`: liniile cu pereche se actualizează (`WHEN MATCHED`), cele fără pereche se inserează (`WHEN NOT MATCHED`). O singură comandă înlocuiește perechea `UPDATE` + `INSERT`.

### În proiect

Conducerea aprobă noi reguli de împrumut, primite într-o tabelă intermediară: categoriile existente își schimbă regulile, iar categoria *Masterand* este nouă.

```sql
CREATE TABLE reguli_noi (denumire VARCHAR2(50), nr_max NUMBER(2), zile NUMBER(3), penalitate NUMBER(6,2));
INSERT INTO reguli_noi VALUES ('Student', 4, 14, 0.50);
INSERT INTO reguli_noi VALUES ('Masterand', 4, 21, 0.50);
INSERT INTO reguli_noi VALUES ('Extern', 2, 10, 1.50);

MERGE INTO categorii_cititori c
USING reguli_noi r
ON    (c.denumire = r.denumire)
WHEN MATCHED THEN
  UPDATE SET c.nr_max_imprumuturi = r.nr_max, c.zile_imprumut = r.zile, c.penalitate_zi = r.penalitate
WHEN NOT MATCHED THEN
  INSERT (denumire, nr_max_imprumuturi, zile_imprumut, penalitate_zi)
  VALUES (r.denumire, r.nr_max, r.zile, r.penalitate);
```

Atenție: `CREATE TABLE` confirmă automat tranzacția deschisă de exemplele anterioare (9.2.1–9.2.3). De aceea, fișierul de lucru dă `ROLLBACK` **înainte** de `CREATE TABLE`, iar după `MERGE` anulează și efectul acestuia, apoi șterge tabela intermediară.

Fișierul: [sql/L09_tranzactii.sql](../sql/L09_tranzactii.sql), secțiunea `-- 9.2.5`.

### Rezultat

```text
3 rows merged.
```

Două categorii au fost actualizate (*Student*, *Extern*), iar una a fost inserată (*Masterand*):

| DENUMIRE | NR_MAX_IMPRUMUTURI | ZILE_IMPRUMUT | PENALITATE_ZI |
|---|---|---|---|
| Cadru didactic | 5 | 30 | .5 |
| Extern | 2 | 10 | 1.5 |
| Masterand | 4 | 21 | .5 |
| Personal | 3 | 21 | .5 |
| Student | 4 | 14 | .5 |

## 9.9 Puncte de salvare

### Teorie

O **tranzacție** este un grup de modificări care se confirmă (`COMMIT`) sau se anulează (`ROLLBACK`) împreună. `SAVEPOINT nume` marchează un punct intermediar; `ROLLBACK TO nume` anulează doar modificările de după acel punct, iar tranzacția rămâne deschisă. O comandă care eșuează este anulată singură (*statement-level rollback*): modificările anterioare din tranzacție rămân.

### În proiect

Returnarea unei cărți deteriorate presupune trei operații: închiderea împrumutului, schimbarea stării exemplarului și emiterea unei penalități. Dacă ultima eșuează, păstrăm primele două:

```sql
UPDATE imprumuturi SET data_returnare = TRUNC(SYSDATE)
WHERE  pk_exemplar = (SELECT pk_exemplar FROM exemplare WHERE cod_inventar = 'BIB-0014')
AND    data_returnare IS NULL;
SAVEPOINT dupa_returnare;

UPDATE exemplare SET stare = 'DETERIORAT' WHERE cod_inventar = 'BIB-0014';
SAVEPOINT dupa_stare;

INSERT INTO penalitati (pk_imprumut, suma, data_emitere)
VALUES ((SELECT MAX(pk_imprumut) FROM imprumuturi
         WHERE pk_exemplar = (SELECT pk_exemplar FROM exemplare WHERE cod_inventar = 'BIB-0014')),
        -50, TRUNC(SYSDATE));          -- sumă negativă: încalcă ck_penalitati_suma
ROLLBACK TO dupa_stare;                -- anulăm doar penalitatea
COMMIT;                                -- (în laborator: ROLLBACK, pentru a păstra datele de referință)
```

Fișierul: [sql/L09_tranzactii.sql](../sql/L09_tranzactii.sql), secțiunea `-- 9.2.6`.

### Rezultat

```text
1 row updated.
Savepoint created.
1 row updated.
Savepoint created.
ORA-02290: check constraint (BIB_6403_1.CK_PENALITATI_SUMA) violated
Rollback complete.
```

După `ROLLBACK TO dupa_stare`, primele două operații au rămas:

| COD_INVENTAR | STARE | PK_IMPRUMUT | DATA_RETURNARE |
|---|---|---|---|
| BIB-0014 | DETERIORAT | 179 | 10.12.2026 |

Fișierul de lucru se încheie cu `ROLLBACK`, nu cu `COMMIT`, ca datele de referință să rămână neschimbate.

## 9.10 Capcane frecvente

> [!WARNING]
> **Atenție**
>
> - `UPDATE` **sau** `DELETE` **fără** `WHERE` modifică toate liniile tabelei. Regula celor trei pași vă protejează.
> - **Subinterogare care returnează mai multe linii** în `SET coloana = (SELECT ...)`: `ORA-01427`.
> - **Comandă DDL în mijlocul unei tranzacții**: confirmă tot ce ați făcut până atunci; un `ROLLBACK` ulterior nu mai anulează nimic.
> - **Sesiune blocată**: dacă o comandă „stă” fără să se termine, probabil altă sesiune (poate chiar o altă foaie de lucru a voastră) a modificat aceeași linie și nu a dat încă `COMMIT` sau `ROLLBACK`.

## 9.11 Testează

1. Rulați cu `F5` fișierul [sql/L09_tranzactii.sql](../sql/L09_tranzactii.sql). Scriptul afișează erorile așteptate și se încheie cu `ROLLBACK`, deci datele rămân neschimbate; îl puteți rula de câte ori doriți.
2. Rezolvați exercițiile într-un fișier propriu, de exemplu `L09_exercitii.sql`, și comparați cu [solutii/sql/L09_solutii.sql](../solutii/sql/L09_solutii.sql). Încheiați fiecare exercițiu cu `ROLLBACK` sau rulați din nou anexele A și B.
3. Testele automate:

   ```powershell
   powershell -ExecutionPolicy Bypass -File tests/ruleaza.ps1
   ```

   Testul nou, [tests/09_tranzactii.sql](../tests/09_tranzactii.sql), verifică efectul fiecărui exemplu (numărul de linii modificate, idempotența, erorile, punctele de salvare) și că, după `ROLLBACK`, datele de lucru sunt neschimbate.

## 9.12 Lucrează singur

Soluțiile sunt în [solutii/09-modificari-tranzactii.md](../solutii/09-modificari-tranzactii.md).

La finalul lucrării, anulați modificările (`ROLLBACK`) sau rulați din nou anexele A și B.

### Nivelul 1 – de bază

**9.1** Schimbați orașul editurii *Paladin* în `Cluj-Napoca`. Verificați înainte și după modificare.

**9.2** Scrieți cu majuscule titlurile tuturor cărților în limba engleză.

**9.3** Mutați toate exemplarele de pe raftul `S1` pe raftul `S2`.

**9.4** Măriți cu 10% prețul exemplarelor în starea `NOU`, rotunjind la două zecimale.

**9.5** Marcați ca plătite (data plății = data curentă) toate penalitățile neplătite ale cititorului *Rusu Alexandru*.

**9.6** Ștergeți rezervările anulate.

**9.7** Înregistrați returnarea, astăzi, a tuturor cărților împrumutate de *Ionescu Maria*.

### Nivelul 2 – intermediar

**9.8** Prelungiți cu 14 zile toate împrumuturile în curs ale studenților care nu sunt încă restante și adăugați în observații textul `prelungire`.

**9.9** Dezactivați cititorii care nu au mai împrumutat nicio carte din 2025 încoace (inclusiv cei care nu au împrumutat niciodată și s-au înscris înainte de 2025).

**9.10** Marcați ca onorate rezervările active pentru care cititorul a împrumutat ulterior un exemplar al cărții rezervate.

**9.11** Generați penalitățile pentru împrumuturile încheiate cu întârziere care nu au penalitate (exemplul ghidat). Rulați comanda de două ori și verificați că a doua rulare nu inserează nimic.

**9.12** Încercați să ștergeți cartea *Ion*. Explicați eroarea și scrieți, în ordinea corectă, comenzile care ar șterge cartea împreună cu toate datele dependente. Rulați-le și anulați apoi cu `ROLLBACK`.

**9.13** Folosind `MERGE`, aplicați lista de prețuri de mai jos: exemplarele existente primesc prețul nou, iar codurile inexistente sunt ignorate. (Creați întâi tabela `preturi_noi` și inserați valorile.)

| **cod_inventar** | **pret_nou** |
|---|---|
| BIB-0001 | 45.00 |
| BIB-0002 | 45.00 |
| BIB-0999 | 99.00 |

**9.14** Copiați în tabela `imprumuturi_arhiva` (creată cu `CREATE TABLE ... AS SELECT`) împrumuturile încheiate în 2025, apoi verificați că numărul de linii copiate este cel așteptat.

### Nivelul 3 – avansat

**9.15** Deschideți două foi de lucru independente (A și B). În A modificați starea exemplarului `BIB-0010`, fără `COMMIT`. În B citiți starea, apoi încercați să o modificați. Descrieți ce se întâmplă în fiecare pas, apoi încheiați tranzacția din A și observați efectul în B.

**9.16** Provocați intenționat un blocaj reciproc (*deadlock*) între cele două foi de lucru, modificând două exemplare în ordine inversă. Ce eroare apare și în ce sesiune?

**9.17** Scrieți tranzacția completă pentru înregistrarea unui împrumut nou al cărții *Dune* către *Zaharia Paul*: alegeți automat un exemplar disponibil, calculați scadența din categoria cititorului și marcați ca onorată rezervarea lui activă pentru această carte, dacă există. Folosiți puncte de salvare.

**9.18** Corectați datele: pentru fiecare exemplar `PIERDUT`, închideți împrumutul în curs (dacă există), cu data returnării egală cu data scadenței și observația `exemplar pierdut`. Explicați de ce comanda trebuie să ruleze înainte sau după actualizarea stării, nu în aceeași comandă.

## 9.13 Verificați-vă înțelegerea

> [!NOTE]
> **Verificați-vă înțelegerea**
>
> 1. Ce înseamnă că o comandă este idempotentă? Cum ați făcut idempotentă generarea penalităților?
> 2. De ce ștergerea logică (`activ = 'N'`) este preferată ștergerii fizice a cititorilor?
> 3. Ce se întâmplă cu modificările neconfirmate dacă SQL Developer se închide brusc?
> 4. Când este utilă comanda `MERGE` în locul unei perechi `UPDATE` + `INSERT`?

<details>
<summary>Răspunsuri</summary>

**1.** Rulată de mai multe ori, are același efect ca rulată o dată; prin condiția `NOT EXISTS` care exclude împrumuturile care au deja penalitate.

**2.** Istoricul împrumuturilor și penalităților cititorului se păstrează (cheile străine nu permit oricum ștergerea), iar cititorul poate fi reactivat.

**3.** Sunt anulate: Oracle face `ROLLBACK` automat pentru sesiunile terminate anormal. (Dacă SQL Developer este închis normal, întreabă dacă se confirmă sau se anulează tranzacțiile deschise.)

**4.** Când sincronizăm o tabelă cu o sursă de date în care unele linii există deja (se modifică), iar altele sunt noi (se inserează), într-o singură trecere prin date.

</details>

## 9.14 Ce s-a schimbat

```powershell
git diff --stat etapa-08 etapa-09
```

Etapa adaugă:
- exemplele lucrării, `sql/L09_tranzactii.sql` (scris să poată fi rulat din nou: erorile așteptate sunt prinse, iar modificările sunt anulate);
- soluțiile `solutii/09-modificari-tranzactii.md` și `solutii/sql/L09_solutii.sql`;
- testul `tests/09_tranzactii.sql`.

Baza de date nu se schimbă: fiecare exemplu se încheie cu `ROLLBACK`.
