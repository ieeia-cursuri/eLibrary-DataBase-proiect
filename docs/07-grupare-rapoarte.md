# Lucrarea 7. Gruparea datelor și rapoarte statistice

> [!IMPORTANT]
> **Obiectivele lucrării**
>
> - calculați totaluri, medii, minime și maxime cu funcțiile de grup;
> - grupați datele după una sau mai multe coloane și filtrați grupurile;
> - înțelegeți efectul valorilor `NULL` și al joncțiunilor externe asupra numărătorilor;
> - construiți rapoarte statistice pentru conducerea bibliotecii.

## 7.1 Obiectivul etapei

Transformi liniile în informații de sinteză: totaluri, medii, minime și maxime calculate cu funcțiile de grup, pe grupuri definite cu `GROUP BY` și filtrate cu `HAVING`, plus subtotaluri cu `ROLLUP`. Rapoartele sunt cele de care are nevoie conducerea bibliotecii. Exemplele ghidate sunt în `sql/L07_grupare.sql`.

## 7.2 Ce trebuie să știi dinainte

> [!NOTE]
> **Înainte de a începe**
>
> Lucrarea folosește joncțiunile din Lucrarea 6. Capitolul 10 din curs explică funcțiile de grup, clauzele `GROUP BY` și `HAVING`, precum și extensia `ROLLUP`.

Joncțiunile interne și externe sunt în [Lucrarea 6](06-jonctiuni.md); `FETCH FIRST` și `WITH TIES` sunt în [Lucrarea 5](05-interogari-o-tabela.md).

## 7.3 Noțiuni esențiale

| **Funcție** | **Rezultat** | **Atenție la** `NULL` |
|---|---|---|
| `COUNT(*)` | numărul de linii din grup | numără toate liniile |
| `COUNT(coloana)` | numărul de valori nenule | ignoră `NULL` |
| `COUNT(DISTINCT coloana)` | numărul de valori distincte nenule | ignoră `NULL` |
| `SUM`, `AVG` | suma, media | ignoră `NULL` |
| `MIN`, `MAX` | minimul, maximul (numere, texte, date) | ignoră `NULL` |
| `LISTAGG(expr, ', ') WITHIN GROUP (ORDER BY …)` | valorile grupului concatenate | ignoră `NULL` |

Trei reguli rezolvă aproape toate erorile de grupare:

1. orice coloană din `SELECT` care nu este în interiorul unei funcții de grup trebuie să apară în `GROUP BY` (altfel `ORA-00979`);
1. condițiile pe linii se scriu în `WHERE`, condițiile pe rezultatul unei funcții de grup în `HAVING` (altfel `ORA-00934`);
1. pentru a număra și grupurile „goale” (cărți fără împrumuturi), folosiți `LEFT JOIN` și `COUNT(coloana_din_dreapta)`, nu `COUNT(*)`.

## 7.4 Numărul de exemplare pentru fiecare carte

### Teorie

O **funcție de grup** (*aggregate function*: `COUNT`, `SUM`, `AVG`, `MIN`, `MAX`) primește valorile din mai multe linii și întoarce o singură valoare. `GROUP BY` împarte liniile în grupuri, iar funcția se calculează separat pentru fiecare grup. `COUNT(*)` numără liniile, `COUNT(coloana)` numără doar valorile diferite de `NULL`.

### În proiect

```sql
SELECT c.titlu, COUNT(e.pk_exemplar) AS nr_exemplare
FROM   carti c
LEFT JOIN exemplare e ON e.pk_carte = c.pk_carte
GROUP  BY c.pk_carte, c.titlu
ORDER  BY nr_exemplare DESC, c.titlu
FETCH FIRST 6 ROWS ONLY;
```

Fișierul: [sql/L07_grupare.sql](../sql/L07_grupare.sql), secțiunea `-- 7.2.1`.

### Rezultat

*6 rânduri*

| TITLU | NR_EXEMPLARE |
|---|---|
| Ion | 4 |
| 1984 | 3 |
| Analiză matematică pentru ingineri | 3 |
| Baltagul | 3 |
| Enigma Otiliei | 3 |
| Măsurări electrice și electronice | 3 |

Am grupat după `pk_carte` și `titlu`, nu doar după titlu: două cărți diferite pot avea același titlu, iar gruparea după cheie le păstrează separate. `COUNT(e.pk_exemplar)` returnează 0 pentru cartea fără exemplare; `COUNT(*)` ar fi returnat 1, numărând linia completată cu `NULL` de joncțiunea externă.

## 7.5 Cele mai împrumutate cărți

### Teorie

Funcțiile de grup se combină cu joncțiunile: întâi se construiesc liniile (o linie pe împrumut, cu titlul cărții), apoi se grupează. `FETCH FIRST n ROWS ONLY` se aplică după grupare și ordonare.

### În proiect

```sql
SELECT c.titlu, COUNT(*) AS nr_imprumuturi
FROM   imprumuturi i
JOIN   exemplare e ON e.pk_exemplar = i.pk_exemplar
JOIN   carti c     ON c.pk_carte = e.pk_carte
GROUP  BY c.pk_carte, c.titlu
ORDER  BY nr_imprumuturi DESC
FETCH FIRST 5 ROWS ONLY;
```

Fișierul: [sql/L07_grupare.sql](../sql/L07_grupare.sql), secțiunea `-- 7.2.2`.

### Rezultat

*5 rânduri*

| TITLU | NR_IMPRUMUTURI |
|---|---|
| Ion | 21 |
| Baltagul | 18 |
| Enigma Otiliei | 17 |
| 1984 | 14 |
| Dune | 13 |

> [!WARNING]
> **Atenție: egalitate pe ultimul loc**
>
> *Database System Concepts* are tot 13 împrumuturi, la egalitate cu *Dune*. `FETCH FIRST 5 ROWS ONLY` păstrează doar una dintre ele, iar alegerea nu este garantată: altă rulare, alt plan de execuție sau o altă versiune Oracle pot afișa cealaltă carte. Cu `FETCH FIRST 5 ROWS WITH TIES` rezultatul are 6 linii și le cuprinde pe amândouă; pentru o ordine stabilă adăugați un criteriu de departajare: `ORDER BY nr_imprumuturi DESC, c.titlu`.

## 7.6 Autorii unei cărți pe o singură linie

### Teorie

`LISTAGG(expresie, separator) WITHIN GROUP (ORDER BY ...)` este o funcție de grup care concatenează valorile din grup într-un singur text, în ordinea cerută. Rezolvă problema din Lucrarea 6, unde o carte cu mai mulți autori apărea pe mai multe linii.

### În proiect

```sql
SELECT c.titlu,
       LISTAGG(a.nume, ', ') WITHIN GROUP (ORDER BY ca.ordine) AS autori
FROM   carti c
JOIN   carti_autori ca ON ca.pk_carte = c.pk_carte
JOIN   autori a        ON a.pk_autor = ca.pk_autor
GROUP  BY c.pk_carte, c.titlu
HAVING COUNT(*) > 1
ORDER  BY c.titlu;
```

Fișierul: [sql/L07_grupare.sql](../sql/L07_grupare.sql), secțiunea `-- 7.2.3`.

### Rezultat

*6 rânduri*

| TITLU | AUTORI |
|---|---|
| Analiză matematică pentru ingineri | Popa, Ionescu |
| Database System Concepts | Silberschatz, Korth, Sudarshan |
| Fundamentals of Database Systems | Elmasri, Navathe |
| Introduction to Algorithms | Cormen, Leiserson, Rivest, Stein |
| Măsurări electrice și electronice | Vasilescu, Popa |
| The C Programming Language | Kernighan, Ritchie |

## 7.7 Statistici pe categorii de cititori

### Teorie

Funcțiile de grup pot primi expresii, nu doar coloane. `AVG(data_returnare - data_imprumut)` dă durata medie în zile, iar `SUM(CASE WHEN condiție THEN 1 ELSE 0 END)` numără liniile care îndeplinesc o condiție, în fiecare grup.

### În proiect

Pentru fiecare categorie: numărul de împrumuturi încheiate, durata medie a unui împrumut și numărul de împrumuturi returnate cu întârziere.

```sql
SELECT cat.denumire,
       COUNT(*)                                                       AS imprumuturi,
       ROUND(AVG(i.data_returnare - i.data_imprumut), 1)              AS zile_medii,
       SUM(CASE WHEN i.data_returnare > i.data_scadenta THEN 1 ELSE 0 END) AS cu_intarziere
FROM   imprumuturi i
JOIN   cititori ci            ON ci.pk_cititor = i.pk_cititor
JOIN   categorii_cititori cat ON cat.pk_categorie = ci.pk_categorie
WHERE  i.data_returnare IS NOT NULL
GROUP  BY cat.denumire
ORDER  BY imprumuturi DESC;
```

Fișierul: [sql/L07_grupare.sql](../sql/L07_grupare.sql), secțiunea `-- 7.2.4`.

### Rezultat

*4 rânduri*

| DENUMIRE | IMPRUMUTURI | ZILE_MEDII | CU_INTARZIERE |
|---|---|---|---|
| Student | 105 | 10.4 | 16 |
| Cadru didactic | 34 | 17.7 | 7 |
| Personal | 25 | 18.4 | 7 |
| Extern | 11 | 13.9 | 4 |

Expresia `SUM(CASE WHEN condiție THEN 1 ELSE 0 END)` numără liniile care îndeplinesc o condiție, în interiorul fiecărui grup. Este una dintre cele mai utile tehnici de raportare.

## 7.8 Filtrarea grupurilor: HAVING

### Teorie

`WHERE` filtrează **liniile** înainte de grupare; `HAVING` filtrează **grupurile** după grupare și poate folosi funcții de grup. O condiție ca `COUNT(*) >= 15` nu poate apărea în `WHERE`, pentru că numărul nu există încă în acel moment.

### În proiect

Cititorii cu cel puțin 15 împrumuturi:

```sql
SELECT ci.nume, ci.prenume, COUNT(*) AS nr_imprumuturi
FROM   imprumuturi i
JOIN   cititori ci ON ci.pk_cititor = i.pk_cititor
GROUP  BY ci.pk_cititor, ci.nume, ci.prenume
HAVING COUNT(*) >= 15
ORDER  BY nr_imprumuturi DESC;
```

Fișierul: [sql/L07_grupare.sql](../sql/L07_grupare.sql), secțiunea `-- 7.2.5`.

### Rezultat

*2 rânduri*

| NUME | PRENUME | NR_IMPRUMUTURI |
|---|---|---|
| Lungu | Ioana | 25 |
| Munteanu | Elena | 16 |

## 7.9 Subtotaluri cu ROLLUP

### Teorie

`GROUP BY ROLLUP (a, b)` calculează, în aceeași interogare, grupurile `(a, b)`, subtotalurile pe `a` și totalul general. În liniile de subtotal, coloanele „însumate” au valoarea `NULL`; funcția `GROUPING(coloana)` întoarce 1 pentru aceste linii (exercițiul 7.20).

### În proiect

Numărul de împrumuturi pe an și trimestru, cu subtotal anual și total general:

```sql
SELECT EXTRACT(YEAR FROM data_imprumut)    AS an,
       TO_CHAR(data_imprumut, 'Q')         AS trimestru,
       COUNT(*)                            AS nr_imprumuturi
FROM   imprumuturi
WHERE  data_imprumut < DATE '2026-10-01'
GROUP  BY ROLLUP (EXTRACT(YEAR FROM data_imprumut), TO_CHAR(data_imprumut, 'Q'))
ORDER  BY an, trimestru;
```

Fișierul: [sql/L07_grupare.sql](../sql/L07_grupare.sql), secțiunea `-- 7.2.6`.

### Rezultat

*10 rânduri*

| AN | TRIMESTRU | NR_IMPRUMUTURI |
|---|---|---|
| 2025 | 1 | 8 |
| 2025 | 2 | 19 |
| 2025 | 3 | 29 |
| 2025 | 4 | 25 |
| 2025 | *(null)* | 81 |
| 2026 | 1 | 39 |
| 2026 | 2 | 24 |
| 2026 | 3 | 24 |
| 2026 | *(null)* | 87 |
| *(null)* | *(null)* | 168 |

Liniile cu trimestrul `(null)` sunt subtotalurile anuale, iar ultima linie este totalul general.

## 7.10 Capcane frecvente

> [!WARNING]
> **Atenție**
>
> - **Gruparea după o coloană care nu identifică unic entitatea** (de exemplu doar după numele cititorului) amestecă persoanele cu același nume. Includeți cheia în `GROUP BY`.
> - `COUNT(*)` **după** `LEFT JOIN` numără și liniile completate cu `NULL`.
> - **Media mediilor** nu este media generală: media notelor pe grupe, mediată din nou, dă o pondere egală grupelor mici și mari.
> - **Joncțiunea cu două tabele copil** în același `GROUP BY` (de exemplu exemplare și autori) multiplică liniile și umflă sumele și numărătorile. Agregați fiecare copil separat (Lucrarea 8).

## 7.11 Testează

1. Rulați cu `F5` fișierul [sql/L07_grupare.sql](../sql/L07_grupare.sql) și comparați rezultatele cu cele de mai sus.
2. Rezolvați exercițiile într-un fișier propriu, de exemplu `L07_exercitii.sql`, și comparați cu [solutii/sql/L07_solutii.sql](../solutii/sql/L07_solutii.sql).
3. Testele automate:

   ```powershell
   powershell -ExecutionPolicy Bypass -File tests/ruleaza.ps1
   ```

   Testul nou, [tests/07_grupare.sql](../tests/07_grupare.sql), verifică rezultatele rapoartelor ghidate.

## 7.12 Lucrează singur

Soluțiile sunt în [solutii/07-grupare-rapoarte.md](../solutii/07-grupare-rapoarte.md).

### Nivelul 1 – de bază

**7.1** Afișați numărul total de cărți, de exemplare și de cititori din bibliotecă, într-o singură interogare (subinterogări scalare sau trei interogări separate).

**7.2** Afișați anul celei mai vechi și al celei mai noi cărți din catalog și numărul mediu de pagini.

**7.3** Afișați numărul de cărți din fiecare limbă.

**7.4** Afișați numărul de exemplare în fiecare stare (`NOU`, `BUN` etc.).

**7.5** Afișați numărul de cititori din fiecare categorie, inclusiv categoriile fără cititori.

**7.6** Afișați valoarea totală (suma prețurilor) a exemplarelor de pe fiecare raft.

**7.7** Afișați numărul de cărți publicate de fiecare editură, de la cea mai prolifică.

### Nivelul 2 – intermediar

**7.8** Afișați numărul de cărți din fiecare domeniu, cu denumirea domeniului, doar pentru domeniile cu cel puțin două cărți.

**7.9** Afișați, pentru fiecare cititor, numărul de împrumuturi, data primului și data ultimului împrumut, inclusiv pentru cititorii fără împrumuturi.

**7.10** Afișați autorii care au cel puțin două cărți în catalog și lista titlurilor lor, separate prin punct și virgulă.

**7.11** Afișați, pentru fiecare bibliotecar, numărul de împrumuturi înregistrate în anul 2026.

**7.12** Afișați numărul de împrumuturi din fiecare lună a anului 2025, sub forma `2025-03` și număr. Ordonați cronologic.

**7.13** Afișați cititorii care au returnat cel puțin două cărți cu întârziere și numărul total de zile de întârziere acumulate.

**7.14** Afișați, pentru fiecare cititor cu penalități, suma totală a penalităților, suma plătită și suma rămasă de plată.

**7.15** Afișați domeniile pentru care valoarea medie a unui exemplar depășește 100 de lei.

### Nivelul 3 – avansat

**7.16** Afișați, pentru fiecare carte, numărul de exemplare și numărul de autori. Explicați de ce o singură interogare cu două joncțiuni externe dă rezultate greșite și scrieți varianta corectă.

**7.17** Calculați rata de întârziere pentru fiecare categorie de cititori: procentul împrumuturilor încheiate care au fost returnate după scadență, cu două zecimale.

**7.18** Afișați numărul de împrumuturi pe zilele săptămânii (luni, marți…), în ordinea zilelor, nu alfabetic.

**7.19** Afișați un raport cu numărul de împrumuturi pe domenii de prim nivel (*Literatură*, *Științe*, *Tehnică*), cumulând subdomeniile. (Indiciu: pentru două niveluri de subdomenii vă ajută `COALESCE` și două auto-joncțiuni.)

**7.20** Folosind `ROLLUP`, afișați numărul de exemplare pe limbă și stare, cu subtotaluri pe limbă și total general. Înlocuiți valorile `NULL` ale liniilor de subtotal cu textul `TOTAL` (funcția `GROUPING`).

## 7.13 Verificați-vă înțelegerea

> [!NOTE]
> **Verificați-vă înțelegerea**
>
> 1. Ce diferență este între `COUNT(*)`, `COUNT(data_returnare)` și `COUNT(DISTINCT pk_cititor)` pe tabela `imprumuturi`?
> 2. De ce condiția `HAVING COUNT(*) > 5` nu poate fi scrisă în `WHERE`?
> 3. Ce înseamnă o linie cu valoarea `NULL` într-o coloană de grupare a unui raport cu `ROLLUP`?
> 4. De ce grupăm după `pk_carte` și nu doar după `titlu`?

<details>
<summary>Răspunsuri</summary>

**1.** `COUNT(*)` numără toate împrumuturile, `COUNT(data_returnare)` doar pe cele încheiate (valorile `NULL` sunt ignorate), `COUNT(DISTINCT pk_cititor)` numărul de cititori diferiți.

**2.** `WHERE` se aplică liniilor înainte de grupare, când `COUNT(*)` pe grup nu este încă cunoscut.

**3.** O linie de subtotal: valoarea `NULL` înseamnă „toate valorile” coloanei respective; funcția `GROUPING` o deosebește de un `NULL` real.

**4.** Două cărți diferite pot avea același titlu; gruparea doar după titlu le-ar contopi.

</details>

## 7.14 Ce s-a schimbat

```powershell
git diff --stat etapa-06 etapa-07
```

Etapa adaugă:
- exemplele lucrării, `sql/L07_grupare.sql`;
- soluțiile `solutii/07-grupare-rapoarte.md` și `solutii/sql/L07_solutii.sql`;
- testul `tests/07_grupare.sql`.

Baza de date nu se schimbă: lucrarea doar citește datele.
