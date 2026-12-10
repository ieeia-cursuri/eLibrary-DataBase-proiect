# Lucrarea 6. Joncțiuni: interogări pe mai multe tabele

> [!IMPORTANT]
> **Obiectivele lucrării**
>
> - combinați informații din mai multe tabele prin joncțiuni interne;
> - parcurgeți o relație mai-mulți-la-mai-mulți printr-o tabelă de legătură;
> - folosiți joncțiunile externe pentru a găsi „ce lipsește”;
> - uniți o tabelă cu ea însăși și combinați rezultate cu operatori pe mulțimi.

## 6.1 Obiectivul etapei

Combini informații din mai multe tabele: legi fiecare cheie străină de cheia primară pe care o referă, parcurgi relația mai-mulți-la-mai-mulți prin tabela de legătură, găsești „ce lipsește” cu joncțiuni externe și compui rezultate cu operatori pe mulțimi. Exemplele ghidate sunt în `sql/L06_jonctiuni.sql`.

## 6.2 Ce trebuie să știi dinainte

> [!NOTE]
> **Înainte de a începe**
>
> Țineți deschisă schema bazei BIBLIOTECA (Lucrarea 2): fiecare joncțiune urmează o săgeată din schemă, de la cheia străină la cheia primară. Capitolul 8 din curs prezintă joncțiunile în detaliu.

Interogările pe o singură tabelă, filtrarea și ordonarea sunt în [Lucrarea 5](05-interogari-o-tabela.md). Drumurile dintre tabele se citesc din schema relațională din [Lucrarea 2](02-proiectarea-bazei.md), iar cheile străine sunt cele create în [Lucrarea 3](03-tabele-constrangeri.md).

## 6.3 Noțiuni esențiale

| **Tip** | **Sintaxă** | **Păstrează** |
|---|---|---|
| internă | `A JOIN B ON condiție` | doar liniile cu corespondent în ambele tabele |
| externă la stânga | `A LEFT JOIN B ON condiție` | toate liniile din A; coloanele lui B sunt `NULL` dacă nu există corespondent |
| externă completă | `A FULL JOIN B ON condiție` | toate liniile din ambele tabele |
| produs cartezian | `A CROSS JOIN B` | toate combinațiile (rar dorit) |
| auto-joncțiune | `A a1 JOIN A a2 ON a1.pk_sef = a2.pk` | legături în interiorul aceleiași tabele |

Pentru a scrie o joncțiune corectă, urmați pașii:

1. identificați tabelele care conțin coloanele afișate și filtrate;
1. găsiți în schemă drumul dintre ele (de exemplu `cititori` → `imprumuturi` → `exemplare` → `carti`);
1. pentru fiecare pas scrieți `JOIN tabela alias ON cheie_straina = cheie_primara`;
1. adăugați filtrele în `WHERE`;
1. verificați numărul de linii: o creștere neașteptată indică o condiție de legătură lipsă sau greșită.

## 6.4 Joncțiune internă: cartea, editura și domeniul

### Teorie

O **joncțiune internă** (`JOIN ... ON`, numită și *inner join*) combină fiecare linie din prima tabelă cu liniile din a doua tabelă care îndeplinesc condiția din `ON`. O linie fără pereche dispare din rezultat. Condiția leagă aproape întotdeauna o cheie străină de cheia primară pe care o referă.

### În proiect

```sql
SELECT c.titlu, e.denumire AS editura, d.denumire AS domeniu
FROM   carti c
JOIN   edituri e ON e.pk_editura = c.pk_editura
JOIN   domenii d ON d.pk_domeniu = c.pk_domeniu
ORDER  BY d.denumire, c.titlu;
```

Fișierul: [sql/L06_jonctiuni.sql](../sql/L06_jonctiuni.sql), secțiunea `-- 6.2.1`.

### Rezultat

*28 rânduri*

| TITLU | EDITURA | DOMENIU |
|---|---|---|
| Baze de date relaționale. Culegere de probleme | Politehnium | Baze de date |
| Database System Concepts | McGraw-Hill | Baze de date |
| Fundamentals of Database Systems | Pearson | Baze de date |
| Fizică generală | Editura Tehnică | Fizică |
| Mașini electrice | Editura Tehnică | Inginerie electrică |
| Măsurări electrice și electronice | Politehnium | Inginerie electrică |
| Analiză matematică pentru ingineri | Politehnium | Matematică |
| Plumb | Humanitas | Poezie |
| Poezii | Humanitas | Poezie |
| Crima din Orient Express | Polirom | Polițist |
| Câinele din Baskerville | Polirom | Polițist |
| Clean Code | Prentice Hall | Programare |
| Introduction to Algorithms | MIT Press | Programare |
| The C Programming Language | Prentice Hall | Programare |
| 1984 | Polirom | Roman |

*… încă 13 rânduri*

Catalogul are 29 de cărți, dar rezultatul are doar 28 de linii. Cartea *SQL Performance Explained* nu are editură (`pk_editura` este `NULL`), deci nu are corespondent în tabela `edituri` și este eliminată de joncțiunea internă.

## 6.5 Joncțiune externă: păstrăm toate cărțile

### Teorie

O **joncțiune externă la stânga** (`LEFT JOIN`, *left outer join*) păstrează toate liniile din tabela din stânga. Pentru liniile fără pereche, coloanele tabelei din dreapta primesc `NULL`, pe care îl putem înlocui cu `NVL`.

### În proiect

```sql
SELECT c.titlu, NVL(e.denumire, '(fără editură)') AS editura
FROM   carti c
LEFT JOIN edituri e ON e.pk_editura = c.pk_editura
WHERE  c.pk_domeniu = 12
ORDER  BY c.titlu;
```

Fișierul: [sql/L06_jonctiuni.sql](../sql/L06_jonctiuni.sql), secțiunea `-- 6.2.2`.

### Rezultat

*4 rânduri*

| TITLU | EDITURA |
|---|---|
| Baze de date relaționale. Culegere de probleme | Politehnium |
| Database System Concepts | McGraw-Hill |
| Fundamentals of Database Systems | Pearson |
| SQL Performance Explained | (fără editură) |

## 6.6 Relația mai-mulți-la-mai-mulți: cărți și autori

### Teorie

O relație mai-mulți-la-mai-mulți se implementează cu o **tabelă de legătură** (aici `carti_autori`), care conține cheile străine spre ambele tabele. Drumul trece prin ea: două joncțiuni, câte una pentru fiecare cheie străină.

### În proiect

Drumul de la carte la autor trece prin tabela de legătură `carti_autori`:

```sql
SELECT c.titlu, ca.ordine, a.prenume || ' ' || a.nume AS autor
FROM   carti c
JOIN   carti_autori ca ON ca.pk_carte = c.pk_carte
JOIN   autori a        ON a.pk_autor  = ca.pk_autor
WHERE  c.pk_domeniu IN (12, 13)
ORDER  BY c.titlu, ca.ordine;
```

Fișierul: [sql/L06_jonctiuni.sql](../sql/L06_jonctiuni.sql), secțiunea `-- 6.2.3`.

### Rezultat

*14 rânduri*

| TITLU | ORDINE | AUTOR |
|---|---|---|
| Baze de date relaționale. Culegere de probleme | 1 | Dan Popa |
| Clean Code | 1 | Robert C. Martin |
| Database System Concepts | 1 | Abraham Silberschatz |
| Database System Concepts | 2 | Henry F. Korth |
| Database System Concepts | 3 | S. Sudarshan |
| Fundamentals of Database Systems | 1 | Ramez Elmasri |
| Fundamentals of Database Systems | 2 | Shamkant B. Navathe |
| Introduction to Algorithms | 1 | Thomas H. Cormen |
| Introduction to Algorithms | 2 | Charles E. Leiserson |
| Introduction to Algorithms | 3 | Ronald L. Rivest |
| Introduction to Algorithms | 4 | Clifford Stein |
| SQL Performance Explained | 1 | Markus Winand |
| The C Programming Language | 1 | Brian Kernighan |
| The C Programming Language | 2 | Dennis Ritchie |

O carte cu patru autori apare pe patru linii. În Lucrarea 7 vom vedea cum se concatenează autorii într-o singură coloană.

## 6.7 Un drum lung: fișa unui împrumut

### Teorie

Joncțiunile se înlănțuie: fiecare `JOIN` adaugă o tabelă legată de una dintre tabelele deja prezente. Pentru un drum de *n* tabele sunt necesare *n − 1* condiții de legătură. O cheie străină care acceptă `NULL` (aici bibliotecarul) cere o joncțiune externă, ca linia să nu se piardă.

### În proiect

Pentru a afișa titlul cărții împrumutate, numele cititorului și al bibliotecarului, parcurgem cinci tabele:

```sql
SELECT i.pk_imprumut,
       ci.nume || ' ' || ci.prenume AS cititor,
       c.titlu,
       ex.cod_inventar,
       b.nume AS bibliotecar,
       i.data_imprumut,
       i.data_returnare
FROM   imprumuturi i
JOIN   cititori ci     ON ci.pk_cititor     = i.pk_cititor
JOIN   exemplare ex    ON ex.pk_exemplar    = i.pk_exemplar
JOIN   carti c         ON c.pk_carte        = ex.pk_carte
LEFT JOIN bibliotecari b ON b.pk_bibliotecar = i.pk_bibliotecar
WHERE  i.data_imprumut >= DATE '2026-06-01'
AND    i.data_imprumut <  DATE '2026-07-01'
ORDER  BY i.data_imprumut;
```

Fișierul: [sql/L06_jonctiuni.sql](../sql/L06_jonctiuni.sql), secțiunea `-- 6.2.4`.

### Rezultat

*10 rânduri*

| PK_IMPRUMUT | CITITOR | TITLU | COD_INVENTAR | BIBLIOTECAR | DATA_IMPRUMUT | DATA_RETURNARE |
|---|---|---|---|---|---|---|
| 135 | Ciobanu Radu | The C Programming Language | BIB-0041 | Dobre | 04.06.2026 | 06.06.2026 |
| 136 | Barbu Ștefan | Ion | BIB-0002 | Dobre | 05.06.2026 | 14.06.2026 |
| 137 | Moraru Vasile | Ion | BIB-0004 | Toma | 05.06.2026 | 17.07.2026 |
| 138 | Rusu Alexandru | Clean Code | BIB-0043 | Dobre | 10.06.2026 | 03.07.2026 |
| 139 | Gheorghiu Dan | Maitreyi | BIB-0012 | Neagu | 11.06.2026 | 22.07.2026 |
| 140 | Stan Mihai | Dune | BIB-0031 | Dobre | 11.06.2026 | 13.06.2026 |
| 141 | Munteanu Elena | Moromeții | BIB-0010 | Dobre | 18.06.2026 | 06.07.2026 |
| 142 | Lungu Ioana | Crima din Orient Express | BIB-0035 | Toma | 24.06.2026 | 03.07.2026 |
| 143 | Popescu Andrei | Baltagul | BIB-0016 | Toma | 27.06.2026 | 01.07.2026 |
| 144 | Ciobanu Radu | Baltagul | BIB-0014 | Dobre | 29.06.2026 | 06.07.2026 |

## 6.8 „Ce lipsește?”: joncțiune externă și IS NULL

### Teorie

Pentru a găsi liniile **fără corespondent** folosim o joncțiune externă și păstrăm doar liniile în care cheia din tabela din dreapta este `NULL`. Testul se face pe o coloană care nu poate fi `NULL` într-o linie reală din dreapta (de obicei cheia de legătură).

### În proiect

Autorii care nu au nicio carte în catalog. Joncțiunea externă păstrează toți autorii; cei fără cărți au `NULL` în coloanele tabelei din dreapta:

```sql
SELECT a.nume, a.prenume
FROM   autori a
LEFT JOIN carti_autori ca ON ca.pk_autor = a.pk_autor
WHERE  ca.pk_autor IS NULL;
```

Fișierul: [sql/L06_jonctiuni.sql](../sql/L06_jonctiuni.sql), secțiunea `-- 6.2.5`.

### Rezultat

*1 rând*

| NUME | PRENUME |
|---|---|
| Creangă | Ion |

## 6.9 Auto-joncțiunea: domeniul și domeniul părinte

### Teorie

O **auto-joncțiune** (*self join*) leagă o tabelă de ea însăși, cu două aliasuri diferite. Se folosește pentru relațiile recursive: domeniu → domeniu părinte, bibliotecar → șef.

### În proiect

```sql
SELECT d.cod_domeniu, d.denumire, p.denumire AS domeniu_parinte
FROM   domenii d
LEFT JOIN domenii p ON p.pk_domeniu = d.pk_domeniu_parinte
ORDER  BY p.denumire NULLS FIRST, d.denumire;
```

Fișierul: [sql/L06_jonctiuni.sql](../sql/L06_jonctiuni.sql), secțiunea `-- 6.2.6`.

### Rezultat

*13 rânduri*

| COD_DOMENIU | DENUMIRE | DOMENIU_PARINTE |
|---|---|---|
| LIT | Literatură | *(null)* |
| TEH | Tehnică | *(null)* |
| STI | Științe | *(null)* |
| BD | Baze de date | Informatică |
| PRG | Programare | Informatică |
| POE | Poezie | Literatură |
| POL | Polițist | Literatură |
| ROM | Roman | Literatură |
| SF | Științifico-fantastic | Literatură |
| INF | Informatică | Tehnică |
| IE | Inginerie electrică | Tehnică |
| FIZ | Fizică | Științe |
| MAT | Matematică | Științe |

## 6.10 Operatori pe mulțimi

### Teorie

**Operatorii pe mulțimi** combină rezultatele a două interogări care au același număr de coloane, cu tipuri compatibile: `UNION` (reuniune fără duplicate), `UNION ALL` (cu duplicate), `INTERSECT` (intersecție) și `MINUS` (diferență). `ORDER BY` se scrie o singură dată, la final, și se aplică întregului rezultat.

### În proiect

Cititorii care au atât împrumuturi, cât și rezervări:

```sql
SELECT pk_cititor FROM imprumuturi
INTERSECT
SELECT pk_cititor FROM rezervari
ORDER  BY 1;
```

`UNION` reunește rezultatele fără duplicate, `UNION ALL` le păstrează pe toate, iar `MINUS` păstrează liniile primei interogări care nu apar în a doua.

Fișierul: [sql/L06_jonctiuni.sql](../sql/L06_jonctiuni.sql), secțiunea `-- 6.2.7`.

### Rezultat

*9 rânduri*

| PK_CITITOR |
|---|
| 1 |
| 3 |
| 4 |
| 5 |
| 6 |
| 8 |
| 9 |
| 10 |
| 13 |

Toți cei nouă cititori cu rezervări au și împrumuturi: interogarea cu `MINUS` (rezervări fără împrumuturi) nu returnează nicio linie.

## 6.11 Capcane frecvente

> [!WARNING]
> **Atenție**
>
> - **Condiția de legătură uitată** produce un produs cartezian: 29 de cărți × 56 de exemplare = 1624 de linii fără sens.
> - **Joncțiune pe coloane greșite**: `ON c.pk_carte = e.pk_exemplar` rulează fără eroare, dar leagă cărți de exemplare oarecare. Verificați întotdeauna că legați o cheie străină de cheia primară pe care o referă.
> - **Filtru pe tabela din dreapta a unui** `LEFT JOIN` **scris în** `WHERE`: transformă joncțiunea externă în una internă. Puneți-l în clauza `ON`.
> - `LEFT JOIN` **urmat de** `JOIN`: dacă tabela atașată extern este legată mai departe printr-o joncțiune internă, liniile fără corespondent dispar din nou.

## 6.12 Testează

1. Rulați cu `F5` fișierul [sql/L06_jonctiuni.sql](../sql/L06_jonctiuni.sql) și comparați rezultatele cu cele de mai sus.
2. Rezolvați exercițiile într-un fișier propriu, de exemplu `L06_exercitii.sql`, și comparați cu [solutii/sql/L06_solutii.sql](../solutii/sql/L06_solutii.sql).
3. Testele automate:

   ```powershell
   powershell -ExecutionPolicy Bypass -File tests/ruleaza.ps1
   ```

   Testul nou, [tests/06_jonctiuni.sql](../tests/06_jonctiuni.sql), verifică numărul de linii al exemplelor ghidate și cazurile „ce lipsește”.

## 6.13 Lucrează singur

Soluțiile sunt în [solutii/06-jonctiuni.md](../solutii/06-jonctiuni.md).

### Nivelul 1 – de bază

**6.1** Afișați titlul fiecărei cărți și denumirea domeniului ei.

**6.2** Afișați cărțile publicate de editurile din Iași: titlul, editura și anul apariției.

**6.3** Afișați codurile de inventar ale exemplarelor cărții *Ion* și starea fiecăruia.

**6.4** Afișați cititorii împreună cu categoria lor, numărul maxim de împrumuturi și numărul de zile de împrumut.

**6.5** Afișați toate cărțile scrise de Isaac Asimov.

**6.6** Afișați autorii (nume și prenume) ai cărții *Introduction to Algorithms*, în ordinea de pe copertă.

**6.7** Afișați bibliotecarii împreună cu numele șefului fiecăruia.

### Nivelul 2 – intermediar

**6.8** Afișați istoricul împrumuturilor cititorului *Popescu Andrei*: titlul cărții, codul exemplarului, data împrumutului și data returnării, de la cel mai recent.

**6.9** Afișați împrumuturile în curs (nereturnate): numele cititorului, titlul cărții, data împrumutului și data scadenței.

**6.10** Afișați toate cărțile și editura lor, inclusiv cărțile fără editură; în locul editurii lipsă afișați textul `autopublicată`.

**6.11** Afișați editurile care nu au nicio carte în catalog.

**6.12** Afișați cărțile care nu au niciun exemplar în bibliotecă.

**6.13** Afișați cărțile care nu au niciun autor înregistrat.

**6.14** Afișați cititorii care nu au făcut niciodată un împrumut.

**6.15** Afișați rezervările active: numele cititorului, titlul cărții rezervate și data rezervării.

**6.16** Afișați penalitățile neplătite: numele cititorului, titlul cărții, suma și data emiterii.

### Nivelul 3 – avansat

**6.17** Afișați domeniile pe trei niveluri: domeniul, părintele și „bunicul” acestuia (de exemplu *Baze de date – Informatică – Tehnică*), pentru toate domeniile de pe nivelul al treilea.

**6.18** Afișați perechile de cărți care au cel puțin un autor comun (fiecare pereche o singură dată).

**6.19** Afișați exemplarele care sunt în acest moment la cititori, împreună cu numele cititorului și numărul de zile de întârziere (0 dacă împrumutul este în termen).

**6.20** Afișați, folosind un operator pe mulțimi, cititorii care au rezervat cel puțin o carte, dar nu au împrumutat-o niciodată pe aceasta.

**6.21** Afișați lista tuturor persoanelor din baza de date (autori, cititori, bibliotecari), cu o coloană care indică rolul fiecăreia, ordonată alfabetic. O persoană care apare în mai multe roluri trebuie să apară de mai multe ori.

**6.22** Afișați cititorii care au împrumutat cel puțin o carte a unui autor din aceeași țară cu a lor. (Indiciu: tabela `cititori` nu are coloana `tara`; considerați că toți cititorii sunt din România.)

## 6.14 Verificați-vă înțelegerea

> [!NOTE]
> **Verificați-vă înțelegerea**
>
> 1. Câte joncțiuni sunt necesare pentru a lega `cititori` de `autori`? Prin ce tabele trece drumul?
> 2. De ce scriem `WHERE ca.pk_autor IS NULL`, și nu `WHERE a.pk_autor IS NULL`, pentru a găsi autorii fără cărți?
> 3. Care este diferența dintre `UNION` și `UNION ALL`? Care este mai rapid și de ce?
> 4. Ce returnează o auto-joncțiune internă `bibliotecari b JOIN bibliotecari s ON s.pk_bibliotecar = b.pk_sef` pentru directorul bibliotecii?

<details>
<summary>Răspunsuri</summary>

**1.** Patru joncțiuni: `cititori` → `imprumuturi` → `exemplare` → `carti_autori` → `autori` (tabela `carti` nu este necesară, deoarece `exemplare.pk_carte` se leagă direct de `carti_autori.pk_carte`).

**2.** Coloana `a.pk_autor` provine din tabela păstrată integral și nu este niciodată `NULL`; doar coloanele tabelei din dreapta sunt `NULL` pentru liniile fără corespondent.

**3.** `UNION` elimină duplicatele, ceea ce cere o sortare sau o dispersie suplimentară; `UNION ALL` este mai rapid.

**4.** Nicio linie: directoarea nu are șef, deci nu are corespondent în joncțiunea internă.

</details>

## 6.15 Ce s-a schimbat

```powershell
git diff --stat etapa-05 etapa-06
```

Etapa adaugă:
- exemplele lucrării, `sql/L06_jonctiuni.sql`;
- soluțiile `solutii/06-jonctiuni.md` și `solutii/sql/L06_solutii.sql`;
- testul `tests/06_jonctiuni.sql`.

Baza de date nu se schimbă: lucrarea doar citește datele.
