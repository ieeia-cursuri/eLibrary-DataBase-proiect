# Lucrarea 8. Subinterogări, expresii WITH și funcții analitice

> [!IMPORTANT]
> **Obiectivele lucrării**
>
> - folosiți rezultatul unei interogări în interiorul alteia: în `WHERE`, în `SELECT` și în `FROM`;
> - verificați existența sau absența datelor cu `EXISTS` și `NOT EXISTS`;
> - descompuneți rapoartele complexe în pași logici cu clauza `WITH`;
> - construiți clasamente și comparații între linii cu funcții analitice;
> - parcurgeți structuri ierarhice (domenii, subordonare).

## 8.1 Obiectivul etapei

Construiești interogări în mai mulți pași: folosești rezultatul unei interogări în interiorul alteia, verifici existența datelor cu `EXISTS` și `NOT EXISTS`, împarți un raport în pași cu clauza `WITH`, faci clasamente cu funcții analitice și parcurgi ierarhia domeniilor. Exemplele ghidate sunt în `sql/L08_subinterogari.sql`.

## 8.2 Ce trebuie să știi dinainte

> [!NOTE]
> **Înainte de a începe**
>
> Lucrarea combină tot ce ați învățat în lucrările 5–7. Capitolele 11 și 12 din curs prezintă subinterogările și funcțiile analitice.

Lucrarea combină interogările pe o tabelă ([Lucrarea 5](05-interogari-o-tabela.md)), joncțiunile ([Lucrarea 6](06-jonctiuni.md)) și funcțiile de grup ([Lucrarea 7](07-grupare-rapoarte.md)).

## 8.3 Noțiuni esențiale

| **Unde apare subinterogarea** | **Ce trebuie să returneze** | **Exemplu** |
|---|---|---|
| `WHERE x = (SELECT ...)` | o singură valoare | cărțile cu numărul maxim de pagini |
| `WHERE x IN (SELECT ...)` | o coloană, oricâte linii | cititorii care au rezervări |
| `WHERE EXISTS (SELECT ...)` | orice; contează doar dacă există linii | exemplarele care au un împrumut în curs |
| în lista `SELECT` | cel mult o valoare pentru fiecare linie | numărul de exemplare, lângă fiecare carte |
| în `FROM` sau în `WITH` | un tabel | rezultate intermediare, agregate separat |

O subinterogare **corelată** folosește coloane ale interogării exterioare (`WHERE e.pk_carte = c.pk_carte`) și se evaluează, conceptual, pentru fiecare linie a acesteia.

Funcțiile analitice adaugă unei linii o valoare calculată peste un grup de linii, **fără a le comasa**:

| **Funcție** | **Exemplu de utilizare** |
|---|---|
| `RANK() OVER (ORDER BY nr DESC)` | locul în clasament, cu egalități |
| `ROW_NUMBER() OVER (PARTITION BY domeniu ORDER BY nr DESC)` | numerotarea în fiecare grup, pentru „primii N din fiecare grup” |
| `SUM(x) OVER (PARTITION BY ...)` | totalul grupului, lângă fiecare linie |
| `LAG(x) OVER (PARTITION BY ... ORDER BY data)` | valoarea de pe linia anterioară |

## 8.4 Subinterogare scalară

### Teorie

O **subinterogare** este o interogare scrisă între paranteze în interiorul alteia. Dacă returnează exact o valoare (o linie, o coloană), este **scalară** și poate apărea oriunde poate apărea o valoare, de exemplu într-o comparație din `WHERE`. Oracle o evaluează o singură dată, înaintea interogării exterioare.

### În proiect

Cărțile cu un număr de pagini peste media catalogului:

```sql
SELECT titlu, nr_pagini
FROM   carti
WHERE  nr_pagini > (SELECT AVG(nr_pagini) FROM carti)
ORDER  BY nr_pagini DESC;
```

Fișierul: [sql/L08_subinterogari.sql](../sql/L08_subinterogari.sql), secțiunea `-- 8.2.1`.

### Rezultat

*8 rânduri*

| TITLU | NR_PAGINI |
|---|---|
| Database System Concepts | 1376 |
| Introduction to Algorithms | 1312 |
| Fundamentals of Database Systems | 1272 |
| Dune | 704 |
| Crimă și pedeapsă | 560 |
| Ion | 512 |
| Enigma Otiliei | 480 |
| Clean Code | 464 |

## 8.5 Exemplarele disponibile acum: NOT EXISTS

### Teorie

`EXISTS (subinterogare)` este adevărat dacă subinterogarea returnează cel puțin o linie, iar `NOT EXISTS` dacă nu returnează niciuna. Coloanele afișate de subinterogare nu contează (de aceea scriem `SELECT 1`). Subinterogarea este **corelată**: folosește o coloană a interogării exterioare (`e.pk_exemplar`) și se evaluează, conceptual, pentru fiecare linie a acesteia.

### În proiect

Un exemplar este disponibil dacă nu este pierdut sau casat și nu are niciun împrumut nereturnat. Cea de-a doua condiție se exprimă natural cu `NOT EXISTS`:

```sql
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
```

Fișierul: [sql/L08_subinterogari.sql](../sql/L08_subinterogari.sql), secțiunea `-- 8.2.2`.

### Rezultat

*17 rânduri*

| TITLU | COD_INVENTAR | RAFT |
|---|---|---|
| 1984 | BIB-0020 | R1 |
| Baltagul | BIB-0015 | R1 |
| Baltagul | BIB-0016 | R1 |
| Crimă și pedeapsă | BIB-0017 | R1 |
| Crimă și pedeapsă | BIB-0018 | R1 |
| Enigma Otiliei | BIB-0007 | R1 |
| Enigma Otiliei | BIB-0008 | R1 |
| Enigma Otiliei | BIB-0009 | R1 |
| Ion | BIB-0002 | R1 |
| Ion | BIB-0004 | R1 |
| Maitreyi | BIB-0012 | R1 |
| Maitreyi | BIB-0013 | R1 |
| Micul prinț | BIB-0022 | R1 |
| Micul prinț | BIB-0023 | R1 |
| Moromeții | BIB-0010 | R1 |
| Moromeții | BIB-0011 | R1 |
| Pădurea spânzuraților | BIB-0006 | R1 |

## 8.6 Raport pe pași: clauza WITH

### Teorie

Clauza `WITH` (*common table expression*, CTE) dă un nume unei subinterogări, care se folosește apoi ca o tabelă în interogarea principală. Un raport complex devine o succesiune de pași care pot fi citiți și verificați separat. Aici, agregarea separată a fiecărei tabele copil evită multiplicarea liniilor (capcana din Lucrarea 7).

### În proiect

Situația fiecărei cărți de informatică: numărul de exemplare, câte sunt acum la cititori și de câte ori a fost împrumutată în total. Fiecare număr se calculează separat, apoi rezultatele se unesc:

```sql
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
```

Fișierul: [sql/L08_subinterogari.sql](../sql/L08_subinterogari.sql), secțiunea `-- 8.2.3`.

### Rezultat

*7 rânduri*

| TITLU | EXEMPLARE | LA_CITITORI | TOTAL_IMPRUMUTURI |
|---|---|---|---|
| Database System Concepts | 2 | 1 | 13 |
| The C Programming Language | 2 | 1 | 12 |
| Clean Code | 2 | 0 | 10 |
| Fundamentals of Database Systems | 2 | 0 | 3 |
| Introduction to Algorithms | 2 | 1 | 3 |
| SQL Performance Explained | 1 | 0 | 2 |
| Baze de date relaționale. Culegere de probleme | 0 | 0 | 0 |

## 8.7 Clasament cu funcții analitice

### Teorie

O **funcție analitică** (*window function*) calculează o valoare peste un grup de linii, numit fereastră, dar **păstrează** fiecare linie. Fereastra se descrie cu `OVER (PARTITION BY ... ORDER BY ...)`. `RANK()` dă locul în clasament (cu salturi după egalități), iar `SUM(...) OVER ()` calculează totalul peste toate liniile. Funcțiile analitice se evaluează după `GROUP BY`, deci pot primi funcții de grup.

### În proiect

Cei mai activi cititori, cu locul în clasament și ponderea fiecăruia în totalul împrumuturilor:

```sql
SELECT ci.nume, ci.prenume,
       COUNT(*)                                             AS nr,
       RANK() OVER (ORDER BY COUNT(*) DESC)                 AS loc,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)     AS procent
FROM   imprumuturi i
JOIN   cititori ci ON ci.pk_cititor = i.pk_cititor
GROUP  BY ci.pk_cititor, ci.nume, ci.prenume
ORDER  BY loc, ci.nume
FETCH FIRST 6 ROWS ONLY;
```

Fișierul: [sql/L08_subinterogari.sql](../sql/L08_subinterogari.sql), secțiunea `-- 8.2.4`.

### Rezultat

*6 rânduri*

| NUME | PRENUME | NR | LOC | PROCENT |
|---|---|---|---|---|
| Lungu | Ioana | 25 | 1 | 13.3 |
| Munteanu | Elena | 16 | 2 | 8.5 |
| Ciobanu | Radu | 14 | 3 | 7.4 |
| Dumitrescu | Ana | 14 | 3 | 7.4 |
| Gheorghiu | Dan | 13 | 5 | 6.9 |
| Popescu | Andrei | 13 | 5 | 6.9 |

Expresia `SUM(COUNT(*)) OVER ()` calculează, peste toate grupurile, suma numărătorilor: totalul împrumuturilor.

## 8.8 Linia anterioară: LAG

### Teorie

`LAG(expresie)` întoarce valoarea expresiei din linia **anterioară** a ferestrei, în ordinea dată de `ORDER BY` din `OVER`; `LEAD` o întoarce pe cea următoare. Pentru prima linie nu există linie anterioară, deci rezultatul este `NULL`.

### În proiect

Pentru exemplarul `BIB-0001`, câte zile a stat pe raft între două împrumuturi succesive:

```sql
SELECT i.data_imprumut,
       i.data_returnare,
       LAG(i.data_returnare) OVER (ORDER BY i.data_imprumut)                   AS returnare_anterioara,
       i.data_imprumut - LAG(i.data_returnare) OVER (ORDER BY i.data_imprumut) AS zile_pe_raft
FROM   imprumuturi i
JOIN   exemplare e ON e.pk_exemplar = i.pk_exemplar
WHERE  e.cod_inventar = 'BIB-0001'
AND    i.data_returnare IS NOT NULL
ORDER  BY i.data_imprumut;
```

Fișierul: [sql/L08_subinterogari.sql](../sql/L08_subinterogari.sql), secțiunea `-- 8.2.5`.

### Rezultat

*5 rânduri*

| DATA_IMPRUMUT | DATA_RETURNARE | RETURNARE_ANTERIOARA | ZILE_PE_RAFT |
|---|---|---|---|
| 25.03.2025 | 11.04.2025 | *(null)* | *(null)* |
| 07.09.2025 | 09.10.2025 | 11.04.2025 | 149 |
| 08.01.2026 | 11.01.2026 | 09.10.2025 | 91 |
| 30.05.2026 | 13.06.2026 | 11.01.2026 | 139 |
| 13.08.2026 | 19.08.2026 | 13.06.2026 | 61 |

## 8.9 Interogări ierarhice

### Teorie

O **interogare ierarhică** parcurge o relație recursivă de sus în jos. În Oracle, `START WITH` alege rădăcinile, `CONNECT BY PRIOR părinte = copil` descrie legătura, pseudocoloana `LEVEL` dă adâncimea, iar `SYS_CONNECT_BY_PATH` construiește drumul de la rădăcină. `ORDER SIBLINGS BY` ordonează frații fără să strice arborele.

### În proiect

Arborele domeniilor, cu indentare după nivel. Oracle oferă clauza proprie `CONNECT BY`:

```sql
SELECT LPAD(' ', 4 * (LEVEL - 1)) || denumire AS domeniu,
       LEVEL                                  AS nivel,
       SYS_CONNECT_BY_PATH(cod_domeniu, '/')  AS cale
FROM   domenii
START WITH pk_domeniu_parinte IS NULL
CONNECT BY PRIOR pk_domeniu = pk_domeniu_parinte
ORDER SIBLINGS BY denumire;
```

Fișierul: [sql/L08_subinterogari.sql](../sql/L08_subinterogari.sql), secțiunea `-- 8.2.6`.

### Rezultat

*13 rânduri*

| DOMENIU | NIVEL | CALE |
|---|---|---|
| Literatură | 1 | /LIT |
|     Poezie | 2 | /LIT/POE |
|     Polițist | 2 | /LIT/POL |
|     Roman | 2 | /LIT/ROM |
|     Științifico-fantastic | 2 | /LIT/SF |
| Tehnică | 1 | /TEH |
|     Informatică | 2 | /TEH/INF |
|         Baze de date | 3 | /TEH/INF/BD |
|         Programare | 3 | /TEH/INF/PRG |
|     Inginerie electrică | 2 | /TEH/IE |
| Științe | 1 | /STI |
|     Fizică | 2 | /STI/FIZ |
|     Matematică | 2 | /STI/MAT |

`START WITH` precizează rădăcinile, `CONNECT BY PRIOR` legătura părinte–copil, iar pseudocoloana `LEVEL` adâncimea fiecărui nod. Aceeași interogare se poate scrie în SQL standard, cu o expresie `WITH` recursivă (exercițiul 8.20).

## 8.10 Capcane frecvente

> [!WARNING]
> **Atenție**
>
> - **Subinterogare scalară cu mai multe linii**: `ORA-01427`. Verificați că subinterogarea returnează cel mult o valoare.
> - `NOT IN` **cu valori** `NULL`: dacă subinterogarea returnează și `NULL`, `NOT IN` nu mai găsește nimic. Preferați `NOT EXISTS`.
> - **Filtrarea după o funcție analitică în** `WHERE`: nu este permisă. Calculați-o într-o expresie `WITH` și filtrați în interogarea exterioară.
> - `ROW_NUMBER` **în loc de** `RANK` când pot exista egalități: un cititor la egalitate pe locul 3 poate fi eliminat arbitrar din „primii 3”.

## 8.11 Testează

1. Rulați cu `F5` fișierul [sql/L08_subinterogari.sql](../sql/L08_subinterogari.sql) și comparați rezultatele cu cele de mai sus. Exemplul 8.2.2 depinde de împrumuturile aflate în curs la data rulării.
2. Rezolvați exercițiile într-un fișier propriu, de exemplu `L08_exercitii.sql`, și comparați cu [solutii/sql/L08_solutii.sql](../solutii/sql/L08_solutii.sql).
3. Testele automate:

   ```powershell
   powershell -ExecutionPolicy Bypass -File tests/ruleaza.ps1
   ```

   Testul nou, [tests/08_subinterogari.sql](../tests/08_subinterogari.sql), verifică rezultatele exemplelor ghidate și echivalența dintre `NOT EXISTS` și `LEFT JOIN ... IS NULL`.

## 8.12 Lucrează singur

Soluțiile sunt în [solutii/08-subinterogari-analitice.md](../solutii/08-subinterogari-analitice.md).

### Nivelul 1 – de bază

**8.1** Afișați cartea (sau cărțile) cu cel mai mare număr de pagini, folosind o subinterogare.

**8.2** Afișați cititorii care au cel puțin o rezervare activă, folosind `IN`.

**8.3** Afișați cărțile care au cel puțin un exemplar în starea `NOU`, folosind `EXISTS`.

**8.4** Afișați autorii născuți înaintea lui Mihai Eminescu.

**8.5** Afișați, lângă fiecare carte, numărul ei de exemplare, calculat printr-o subinterogare în lista `SELECT`.

**8.6** Afișați exemplarele mai scumpe decât media prețurilor exemplarelor aceleiași cărți (subinterogare corelată).

### Nivelul 2 – intermediar

**8.7** Afișați titlurile care, în acest moment, nu au niciun exemplar disponibil pe raft (toate exemplarele sunt la cititori, pierdute sau casate), inclusiv titlurile fără exemplare.

**8.8** Afișați cititorii care nu pot împrumuta în acest moment o carte nouă, pentru că au atins numărul maxim de împrumuturi al categoriei lor sau au penalități neplătite.

**8.9** Afișați rezervările active care ar putea fi onorate imediat (cartea rezervată are cel puțin un exemplar disponibil).

**8.10** Afișați, cu ajutorul unei expresii `WITH`, cititorii al căror număr de împrumuturi depășește media numărului de împrumuturi pe cititor.

**8.11** Afișați cel mai împrumutat titlu din fiecare domeniu, cu numărul de împrumuturi. La egalitate, afișați toate titlurile.

**8.12** Afișați clasamentul editurilor după numărul total de împrumuturi ale cărților lor, cu locul obținut (`DENSE_RANK`).

**8.13** Pentru fiecare împrumut al cititorului *Ionescu Maria*, afișați câte zile au trecut de la împrumutul anterior al aceluiași cititor.

**8.14** Afișați cărțile niciodată împrumutate, folosind `NOT EXISTS`, apoi rescrieți interogarea cu `LEFT JOIN`. Verificați că rezultatele coincid.

### Nivelul 3 – avansat

**8.15** Afișați primii doi cititori din fiecare categorie, după numărul de împrumuturi.

**8.16** Afișați, pentru fiecare lună a anului 2026, numărul de împrumuturi și totalul cumulat de la începutul anului.

**8.17** Afișați exemplarele care nu au mai fost împrumutate de cel puțin 180 de zile (sau niciodată), candidate pentru mutarea în depozit.

**8.18** Afișați cititorii care au împrumutat toate cărțile unui autor (de exemplu, toate cărțile lui Liviu Rebreanu). (Indiciu: „nu există nicio carte a autorului pe care cititorul să nu o fi împrumutat” – dublă negație cu `NOT EXISTS`.)

**8.19** Afișați ierarhia bibliotecarilor (fiecare angajat indentat sub șeful lui), cu nivelul și lanțul de subordonare (`Avram > Toma > Dobre`).

**8.20** Rescrieți interogarea ierarhică a domeniilor folosind o expresie `WITH` recursivă (sintaxa standard SQL), fără `CONNECT BY`.

**8.21** Pentru fiecare domeniu, afișați numărul de cărți proprii și numărul de cărți din întregul subarbore (domeniul și toate subdomeniile sale).

## 8.13 Verificați-vă înțelegerea

> [!NOTE]
> **Verificați-vă înțelegerea**
>
> 1. Când este o subinterogare corelată? Dați un exemplu din această lucrare.
> 2. De ce `NOT EXISTS` este mai sigur decât `NOT IN`?
> 3. Ce avantaj are clauza `WITH` față de subinterogările imbricate în `FROM`?
> 4. Care este diferența dintre `ROW_NUMBER`, `RANK` și `DENSE_RANK` la egalitate?

<details>
<summary>Răspunsuri</summary>

**1.** Când folosește o coloană a interogării exterioare și se reevaluează, logic, pentru fiecare linie a acesteia; exemplu: exercițiul 8.6 (media prețurilor aceleiași cărți).

**2.** Dacă subinterogarea returnează un `NULL`, condiția `x NOT IN (…)` devine necunoscută pentru toate liniile și nu returnează nimic; `NOT EXISTS` nu are această problemă.

**3.** Fiecare pas are un nume, se citește de sus în jos și poate fi refolosit de mai multe ori în aceeași interogare.

**4.** La egalitate, `ROW_NUMBER` dă numere diferite (arbitrar), `RANK` dă același loc și sare peste locurile următoare (1, 1, 3), `DENSE_RANK` dă același loc fără goluri (1, 1, 2).

</details>

## 8.14 Ce s-a schimbat

```powershell
git diff --stat etapa-07 etapa-08
```

Etapa adaugă:
- exemplele lucrării, `sql/L08_subinterogari.sql`;
- soluțiile `solutii/08-subinterogari-analitice.md` și `solutii/sql/L08_solutii.sql`;
- testul `tests/08_subinterogari.sql`.

Baza de date nu se schimbă: lucrarea doar citește datele.
