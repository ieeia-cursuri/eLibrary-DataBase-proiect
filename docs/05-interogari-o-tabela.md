# Lucrarea 5. Interogări pe o singură tabelă

> [!IMPORTANT]
> **Obiectivele lucrării**
>
> - extrageți din tabele exact coloanele și liniile necesare;
> - construiți condiții de filtrare corecte, inclusiv pentru valori lipsă și intervale de date;
> - ordonați și limitați rezultatele;
> - transformați valorile cu funcții pentru texte, numere și date și cu expresii `CASE`.

## 5.1 Obiectivul etapei

Începi să interoghezi datele de lucru: alegi coloanele și liniile necesare cu `SELECT` și `WHERE`, ordonezi și limitezi rezultatul, tratezi corect valorile lipsă și transformi valorile cu funcții și cu `CASE`. Toate exemplele folosesc o singură tabelă; joncțiunile vin în Lucrarea 6. Exemplele ghidate sunt în `sql/L05_select.sql`.

## 5.2 Ce trebuie să știi dinainte

> [!NOTE]
> **Înainte de a începe**
>
> Baza BIBLIOTECA trebuie să conțină datele de lucru din Anexa B. Capitolele 7 și 9 din curs prezintă comanda `SELECT` și funcțiile cu un singur rând.

Datele de lucru se încarcă în [Lucrarea 4](04-popularea-bazei.md) (anexele A și B). Rezultatele de mai jos sunt afișate cu formatul de dată `DD.MM.YYYY` (Lucrarea 1, secțiunea 1.5).

## 5.3 Noțiuni esențiale

```sql
SELECT   coloane, expresii [AS alias]      -- 5. ce afișăm
FROM     tabela                            -- 1. de unde
WHERE    conditii_pe_linii                 -- 2. ce linii păstrăm
ORDER BY criterii [ASC | DESC]             -- 6. în ce ordine
FETCH FIRST n ROWS ONLY;                   -- 7. câte linii
```

Numerele din comentarii indică ordinea logică de evaluare: de aceea, un alias definit în `SELECT` poate fi folosit în `ORDER BY`, dar nu și în `WHERE`.

| **Nevoie** | **Instrument** | **Exemplu** |
|---|---|---|
| egalitate, comparație | `=`, `<>`, `<`, `>=` | `an_aparitie >= 2000` |
| interval închis | `BETWEEN a AND b` | `nr_pagini BETWEEN 200 AND 300` |
| listă de valori | `IN (...)` | `stare IN ('PIERDUT', 'CASAT')` |
| model de text | `LIKE` cu `%` și `_` | `titlu LIKE 'M%'` |
| valoare lipsă | `IS NULL`, `IS NOT NULL` | `telefon IS NULL` |
| înlocuirea lui `NULL` | `NVL(x, y)`, `COALESCE(x, y, …)` | `NVL(an_deces, 0)` |
| decizie | `CASE WHEN … THEN … ELSE … END` | categorii de preț |
| text | `UPPER`, `LOWER`, `INITCAP`, `SUBSTR`, `INSTR`, `LENGTH`, `REPLACE`, `TRIM`, `LPAD` | `UPPER(nume)` |
| numere | `ROUND`, `TRUNC`, `MOD`, `CEIL`, `FLOOR` | `ROUND(pret)` |
| date | `SYSDATE`, `TRUNC(d)`, `ADD_MONTHS`, `MONTHS_BETWEEN`, `EXTRACT`, aritmetică cu zile | `TRUNC(SYSDATE) - data_imprumut` |
| conversii | `TO_CHAR(d, 'DD.MM.YYYY')`, `TO_DATE`, `TO_NUMBER` | `TO_CHAR(data_imprumut, 'Mon YYYY')` |

## 5.4 Filtrare și ordonare

### Teorie

Clauza `WHERE` păstrează doar liniile pentru care condiția este adevărată. `ORDER BY` sortează rezultatul; fiecare criteriu are propria direcție (`ASC`, implicit, sau `DESC`). Al doilea criteriu decide doar între liniile egale după primul.

### În proiect

Cărțile apărute după anul 2000, de la cea mai nouă:

```sql
SELECT titlu, an_aparitie, nr_pagini, limba
FROM   carti
WHERE  an_aparitie > 2000
ORDER  BY an_aparitie DESC, titlu;
```

Fișierul: [sql/L05_select.sql](../sql/L05_select.sql), secțiunea `-- 5.2.1`.

### Rezultat

*11 rânduri*

| TITLU | AN_APARITIE | NR_PAGINI | LIMBA |
|---|---|---|---|
| Baze de date relaționale. Culegere de probleme | 2025 | 260 | română |
| Introduction to Algorithms | 2022 | 1312 | engleză |
| Antologie de povestiri științifico-fantastice | 2021 | 320 | română |
| Măsurări electrice și electronice | 2020 | 350 | română |
| Database System Concepts | 2019 | 1376 | engleză |
| Analiză matematică pentru ingineri | 2018 | 420 | română |
| Mașini electrice | 2017 | 410 | română |
| Fundamentals of Database Systems | 2016 | 1272 | engleză |
| Fizică generală | 2015 | 380 | română |
| SQL Performance Explained | 2012 | 204 | engleză |
| Clean Code | 2008 | 464 | engleză |

## 5.5 Valori lipsă

### Teorie

`NULL` înseamnă „valoare necunoscută”. Orice comparație cu `NULL` (`=`, `<>`, `<`) are rezultatul *necunoscut*, nu *adevărat*, deci linia nu trece de `WHERE`. Valorile lipsă se testează doar cu `IS NULL` și `IS NOT NULL`.

### În proiect

Autorii pentru care nu cunoaștem anul nașterii. Condiția `an_nastere = NULL` nu returnează nimic: comparația cu `NULL` nu este niciodată adevărată.

```sql
SELECT nume, prenume, tara
FROM   autori
WHERE  an_nastere IS NULL
ORDER  BY nume;
```

Fișierul: [sql/L05_select.sql](../sql/L05_select.sql), secțiunea `-- 5.2.2`.

### Rezultat

*13 rânduri*

| NUME | PRENUME | TARA |
|---|---|---|
| Cormen | Thomas H. | SUA |
| Elmasri | Ramez | SUA |
| Ionescu | Mihaela | România |
| Korth | Henry F. | SUA |
| Leiserson | Charles E. | SUA |
| Navathe | Shamkant B. | SUA |
| Popa | Dan | România |
| Rivest | Ronald L. | SUA |
| Silberschatz | Abraham | SUA |
| Stein | Clifford | SUA |
| Sudarshan | S. | India |
| Vasilescu | Radu | România |
| Winand | Markus | Austria |

## 5.6 Căutare în text, indiferent de majuscule

### Teorie

`LIKE` compară un text cu un model: `%` înseamnă „orice șir de caractere, chiar gol”, iar `_` înseamnă „exact un caracter”. Comparațiile de text sunt sensibile la majuscule; pentru o căutare care le ignoră, ambele părți se aduc la aceeași formă, de exemplu cu `UPPER`.

### În proiect

Cărțile al căror titlu conține cuvântul „crim”, scris oricum:

```sql
SELECT titlu, an_aparitie
FROM   carti
WHERE  UPPER(titlu) LIKE '%CRIM%';
```

Fișierul: [sql/L05_select.sql](../sql/L05_select.sql), secțiunea `-- 5.2.3`.

### Rezultat

*2 rânduri*

| TITLU | AN_APARITIE |
|---|---|
| Crimă și pedeapsă | 1866 |
| Crima din Orient Express | 1934 |

## 5.7 Expresii calculate și CASE

### Teorie

În lista `SELECT` pot apărea expresii calculate, cu un alias (`AS nume`). Expresia `CASE` alege o valoare după condiții evaluate în ordine: prima condiție adevărată câștigă, iar `ELSE` dă valoarea pentru restul cazurilor.

### În proiect

Pentru fiecare exemplar din raftul `T2` (informatică), prețul rotunjit și o categorie de preț:

```sql
SELECT cod_inventar,
       pret,
       ROUND(pret) AS pret_rotunjit,
       CASE
         WHEN pret < 50  THEN 'ieftin'
         WHEN pret < 200 THEN 'mediu'
         ELSE 'scump'
       END AS categorie_pret
FROM   exemplare
WHERE  raft = 'T2'
ORDER  BY pret DESC, cod_inventar;
```

Fișierul: [sql/L05_select.sql](../sql/L05_select.sql), secțiunea `-- 5.2.4`.

### Rezultat

*11 rânduri*

| COD_INVENTAR | PRET | PRET_ROTUNJIT | CATEGORIE_PRET |
|---|---|---|---|
| BIB-0039 | 260 | 260 | scump |
| BIB-0044 | 260 | 260 | scump |
| BIB-0038 | 240 | 240 | scump |
| BIB-0043 | 240 | 240 | scump |
| BIB-0037 | 220 | 220 | scump |
| BIB-0042 | 220 | 220 | scump |
| BIB-0036 | 200 | 200 | scump |
| BIB-0041 | 200 | 200 | scump |
| BIB-0046 | 200 | 200 | scump |
| BIB-0040 | 180 | 180 | mediu |
| BIB-0045 | 180 | 180 | mediu |

## 5.8 Lucrul cu date calendaristice

### Teorie

Tipul `DATE` păstrează data **și** ora. Diferența a două date este un număr de zile, iar o dată plus un număr dă o dată nouă. Pentru intervale de timp se folosește forma semideschisă `>= început AND < sfârșit`, care nu pierde momentele din ultima zi. `TO_CHAR(data, format)` transformă data în text, în formatul dorit.

### În proiect

Împrumuturile făcute în luna martie 2026. Folosim un interval semideschis, care funcționează corect și dacă datele au și oră:

```sql
SELECT pk_imprumut, pk_exemplar, pk_cititor,
       TO_CHAR(data_imprumut, 'DD.MM.YYYY') AS imprumutat,
       data_returnare - data_imprumut      AS zile_la_cititor
FROM   imprumuturi
WHERE  data_imprumut >= DATE '2026-03-01'
AND    data_imprumut <  DATE '2026-04-01'
ORDER  BY data_imprumut;
```

Fișierul: [sql/L05_select.sql](../sql/L05_select.sql), secțiunea `-- 5.2.5`.

### Rezultat

*15 rânduri*

| PK_IMPRUMUT | PK_EXEMPLAR | PK_CITITOR | IMPRUMUTAT | ZILE_LA_CITITOR |
|---|---|---|---|---|
| 106 | 41 | 3 | 05.03.2026 | 29 |
| 107 | 2 | 5 | 06.03.2026 | 10 |
| 108 | 15 | 8 | 06.03.2026 | 14 |
| 109 | 8 | 10 | 08.03.2026 | 23 |
| 110 | 36 | 5 | 09.03.2026 | 5 |
| 111 | 4 | 11 | 11.03.2026 | 9 |
| 112 | 20 | 3 | 12.03.2026 | 12 |
| 113 | 9 | 12 | 17.03.2026 | 14 |
| 114 | 16 | 17 | 18.03.2026 | 13 |
| 115 | 2 | 9 | 19.03.2026 | 5 |
| 116 | 14 | 6 | 20.03.2026 | 7 |
| 117 | 2 | 1 | 25.03.2026 | 13 |
| 118 | 7 | 6 | 25.03.2026 | 14 |
| 119 | 44 | 5 | 29.03.2026 | 7 |
| 120 | 19 | 9 | 30.03.2026 | 36 |

## 5.9 Primele N linii

### Teorie

`FETCH FIRST n ROWS ONLY` (Oracle 12c și ulterioare) limitează rezultatul la primele `n` linii **după** ordonare. Varianta `WITH TIES` adaugă și liniile egale cu ultima linie păstrată, iar `OFFSET k ROWS` sare peste primele `k` linii (paginare, exercițiul 5.18).

### În proiect

Cele mai voluminoase cinci cărți:

```sql
SELECT titlu, nr_pagini
FROM   carti
ORDER  BY nr_pagini DESC
FETCH FIRST 5 ROWS ONLY;
```

Fișierul: [sql/L05_select.sql](../sql/L05_select.sql), secțiunea `-- 5.2.6`.

### Rezultat

*5 rânduri*

| TITLU | NR_PAGINI |
|---|---|
| Database System Concepts | 1376 |
| Introduction to Algorithms | 1312 |
| Fundamentals of Database Systems | 1272 |
| Dune | 704 |
| Crimă și pedeapsă | 560 |

## 5.10 Capcane frecvente

> [!WARNING]
> **Atenție**
>
> - `= NULL` **în loc de** `IS NULL`: interogarea rulează fără eroare, dar nu returnează nimic.
> - `AND` **și** `OR` **fără paranteze**: `WHERE limba = 'engleză' AND an_aparitie < 2000 OR nr_pagini > 1000` nu înseamnă ce pare. Folosiți paranteze.
> - `LIKE` **fără caractere speciale** se comportă ca `=`: `titlu LIKE 'Ion'` găsește doar titlul exact *Ion*.
> - **Comparații de text sensibile la majuscule**: `nume = 'popescu'` nu găsește *Popescu*.
> - **Ordonarea textelor cu diacritice** este, implicit, binară: *Călinescu* apare după *Creangă*. Pentru ordinea alfabetului românesc folosiți `NLSSORT(nume, 'NLS_SORT = ROMANIAN')`.

## 5.11 Testează

1. Rulați cu `F5` fișierul [sql/L05_select.sql](../sql/L05_select.sql) și comparați rezultatele cu cele de mai sus. Rezultatele care depind de data curentă diferă de la o zi la alta.
2. Rezolvați exercițiile într-un fișier propriu, de exemplu `L05_exercitii.sql`, și comparați cu [solutii/sql/L05_solutii.sql](../solutii/sql/L05_solutii.sql).
3. Testele automate:

   ```powershell
   powershell -ExecutionPolicy Bypass -File tests/ruleaza.ps1
   ```

   Testul nou, [tests/05_select.sql](../tests/05_select.sql), verifică rezultatele exemplelor ghidate: numărul de linii și primele valori.

## 5.12 Lucrează singur

Soluțiile sunt în [solutii/05-interogari-o-tabela.md](../solutii/05-interogari-o-tabela.md).

### Nivelul 1 – de bază

**5.1** Afișați denumirea și orașul tuturor editurilor, în ordine alfabetică.

**5.2** Afișați titlul și anul apariției cărților în limba engleză.

**5.3** Afișați cărțile apărute între anii 1900 și 1950 (inclusiv), ordonate după an.

**5.4** Afișați autorii din România, ordonați după nume și prenume.

**5.5** Afișați cititorii care nu au număr de telefon.

**5.6** Afișați exemplarele care nu mai pot fi împrumutate (starea `DETERIORAT`, `PIERDUT` sau `CASAT`).

**5.7** Afișați cărțile al căror titlu începe cu litera „M” sau conține cuvântul *Database*.

**5.8** Afișați, fără repetări, țările autorilor.

### Nivelul 2 – intermediar

**5.9** Afișați fiecare autor sub forma `Rebreanu, Liviu (1885–1944)`. Pentru autorii în viață sau cu anii necunoscuți, înlocuiți anii lipsă cu `?`.

**5.10** Afișați vârsta la care au murit autorii decedați, de la cea mai mare la cea mai mică.

**5.11** Afișați cititorii sub forma `POPESCU A.` (numele cu majuscule și inițiala prenumelui), împreună cu domeniul adresei de e-mail (textul de după `@`).

**5.12** Afișați împrumuturile returnate cu întârziere și numărul de zile de întârziere, ordonate descrescător după întârziere. Limitați rezultatul la primele 10.

**5.13** Afișați cele mai recente cinci exemplare achiziționate, cu codul, data achiziției în formatul `10 noiembrie 2026` și prețul.

**5.14** Afișați cititorii născuți într-o zi de duminică. (Indiciu: `TO_CHAR(data, 'DY', 'NLS_DATE_LANGUAGE = ENGLISH')`.)

**5.15** Afișați autorii în ordine alfabetică, o dată cu ordonarea implicită și o dată cu ordonarea pentru limba română. Ce diferențe observați?

**5.16** Afișați cititorii înscriși în ultimele 12 luni față de data curentă.

### Nivelul 3 – avansat

**5.17** Afișați împrumuturile în curs (nereturnate): identificatorul împrumutului, al exemplarului și al cititorului, numărul de zile scurse de la împrumut și o coloană `situatie` cu valoarea `în termen (mai sunt N zile)` sau `restant de N zile`.

**5.18** Paginați lista cititorilor, ordonată după nume și prenume, câte cinci pe pagină. Afișați pagina a doua, apoi pagina a patra.

**5.19** Afișați cărțile al căror titlu are cel puțin trei cuvinte, împreună cu numărul de cuvinte.

**5.20** Generați, pentru fiecare exemplar, o etichetă de raft de forma `R1/0001/ION`: raftul, numărul exemplarului completat cu zerouri până la patru cifre și primele trei litere ale titlului cărții, cu majuscule. (Pentru titlu veți avea nevoie de o subinterogare scalară: `(SELECT titlu FROM carti c WHERE c.pk_carte = e.pk_carte)`.)

**5.21** Afișați, pentru fiecare carte, al treilea grup de cifre din ISBN (între a doua și a treia cratimă), folosind o singură dată funcția `REGEXP_SUBSTR`.

## 5.13 Verificați-vă înțelegerea

> [!NOTE]
> **Verificați-vă înțelegerea**
>
> 1. În ce ordine evaluează Oracle clauzele `SELECT`, `FROM`, `WHERE` și `ORDER BY`? Ce consecință are această ordine pentru aliasuri?
> 2. Ce returnează `NULL + 5`? Dar `NVL(NULL, 0) + 5`?
> 3. De ce intervalul `data >= DATE '2026-03-01' AND data < DATE '2026-04-01'` este mai sigur decât `BETWEEN ... AND DATE '2026-03-31'`?
> 4. Ce diferență este între `FETCH FIRST 3 ROWS ONLY` și `FETCH FIRST 3 ROWS WITH TIES`?

<details>
<summary>Răspunsuri</summary>

**1.** `FROM` → `WHERE` → `SELECT` → `ORDER BY`; aliasurile din `SELECT` pot fi folosite în `ORDER BY`, dar nu în `WHERE`.

**2.** `NULL`; respectiv 5.

**3.** Un `DATE` poate conține și oră; `BETWEEN ... AND DATE '2026-03-31'` exclude momentele de după miezul nopții din 31 martie.

**4.** `WITH TIES` include și liniile la egalitate cu ultima linie returnată.

</details>

## 5.14 Ce s-a schimbat

```powershell
git diff --stat etapa-04 etapa-05
```

Etapa adaugă:
- exemplele lucrării, `sql/L05_select.sql`;
- soluțiile `solutii/05-interogari-o-tabela.md` și `solutii/sql/L05_solutii.sql`;
- testul `tests/05_select.sql`.

Baza de date nu se schimbă: lucrarea doar citește datele.
