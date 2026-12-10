# 13. Probleme de sinteză

> [!IMPORTANT]
> **Obiectivele capitolului**
>
> - rezolvați probleme care combină noțiunile din toate lucrările;
> - alegeți instrumentul potrivit pentru fiecare cerință: interogare, joncțiune externă, grupare, subinterogare, funcție analitică sau program PL/SQL;
> - construiți o interogare complexă treptat, verificând fiecare pas.

## 13.1 Obiectivul etapei

Capitolul final nu introduce instrumente noi. Problemele lui sunt apropiate de cele întâlnite în practică și cer, înainte de orice, înțelegerea cerinței și alegerea instrumentului potrivit. Încercați să le rezolvați fără a consulta lucrările anterioare, apoi comparați cu soluțiile.

## 13.2 Ce trebuie să știi dinainte

> [!NOTE]
> **Înainte de a începe**
>
> Baza trebuie să conțină datele de lucru (anexele A și B) și obiectele create în lucrările 10–12: vederile, funcțiile, procedurile, jurnalul stării exemplarelor și pachetul `pkg_biblioteca`.

Problemele folosesc tot ce ați lucrat: interogări pe o tabelă ([Lucrarea 5](05-interogari-o-tabela.md)), joncțiuni ([Lucrarea 6](06-jonctiuni.md)), grupări ([Lucrarea 7](07-grupare-rapoarte.md)), subinterogări și funcții analitice ([Lucrarea 8](08-subinterogari-analitice.md)), tranzacții ([Lucrarea 9](09-modificari-tranzactii.md)), vederi ([Lucrarea 10](10-vederi-indecsi-drepturi.md)), PL/SQL ([Lucrarea 11](11-plsql.md)) și triggere ([Lucrarea 12](12-triggere-pachete.md)).

## 13.3 Construirea treptată a unei interogări

### Teorie

> [!TIP]
> **Sfat: Cum abordați o problemă**
>
> 1. Identificați **ce se afișează** (coloanele) și **pentru ce** (o linie pentru fiecare… carte? cititor? lună?).
> 2. Găsiți în schemă **tabelele** și **drumul** dintre ele.
> 3. Hotărâți dacă aveți nevoie de **toate** liniile (joncțiune externă) sau doar de cele cu corespondent.
> 4. Construiți interogarea **treptat**, verificând numărul de linii după fiecare joncțiune.
> 5. Abia la final adăugați grupări, ordonări și formatări.

Fiecare joncțiune pe un drum părinte → copil înmulțește liniile: o editură apare o dată pentru fiecare carte, o carte o dată pentru fiecare exemplar, un exemplar o dată pentru fiecare împrumut. Dacă numărați înainte să înțelegeți această înmulțire, obțineți rezultate greșite care arată plauzibil.

### În proiect

Problema 13.1 cere, pentru fiecare editură (inclusiv cele fără cărți), numărul de cărți, de exemplare și de împrumuturi. Drumul în schemă este `edituri` → `carti` → `exemplare` → `imprumuturi`. Pentru că trebuie păstrate toate editurile, toate joncțiunile sunt externe. Numărăm liniile după fiecare pas:

```sql
SELECT 'edituri' AS pas, COUNT(*) AS linii FROM edituri
UNION ALL
SELECT '+ carti', COUNT(*)
FROM   edituri ed LEFT JOIN carti c ON c.pk_editura = ed.pk_editura
UNION ALL
SELECT '+ exemplare', COUNT(*)
FROM   edituri ed LEFT JOIN carti c ON c.pk_editura = ed.pk_editura
LEFT JOIN exemplare e ON e.pk_carte = c.pk_carte
UNION ALL
SELECT '+ imprumuturi', COUNT(*)
FROM   edituri ed LEFT JOIN carti c ON c.pk_editura = ed.pk_editura
LEFT JOIN exemplare e   ON e.pk_carte = c.pk_carte
LEFT JOIN imprumuturi i ON i.pk_exemplar = e.pk_exemplar;
```

Abia apoi grupăm după editură. Cărțile și exemplarele se repetă pe linii, deci se numără cu `COUNT(DISTINCT ...)`; fiecare împrumut apare o singură dată pe drum, deci `COUNT(i.pk_imprumut)` este corect. Pentru comparație, am adăugat și numărul greșit, `COUNT(c.pk_carte)`:

```sql
SELECT ed.denumire,
       COUNT(c.pk_carte)             AS count_simplu,
       COUNT(DISTINCT c.pk_carte)    AS nr_carti,
       COUNT(DISTINCT e.pk_exemplar) AS nr_exemplare,
       COUNT(i.pk_imprumut)          AS nr_imprumuturi
FROM   edituri ed
LEFT JOIN carti c       ON c.pk_editura = ed.pk_editura
LEFT JOIN exemplare e   ON e.pk_carte = c.pk_carte
LEFT JOIN imprumuturi i ON i.pk_exemplar = e.pk_exemplar
GROUP  BY ed.pk_editura, ed.denumire
ORDER  BY nr_imprumuturi DESC, ed.denumire;
```

### Rezultat

Numărul de linii după fiecare pas:

| PAS | LINII |
|---|---|
| edituri | 11 |
| + carti | 29 |
| + exemplare | 57 |
| + imprumuturi | 190 |

La primul pas sunt 28 de cărți cu editură, plus o linie pentru *Editura Academiei*, care nu are cărți (cartea *SQL Performance Explained* nu are editură și nu apare pe acest drum). Raportul final:

| DENUMIRE | COUNT_SIMPLU | NR_CARTI | NR_EXEMPLARE | NR_IMPRUMUTURI |
|---|---|---|---|---|
| Polirom | 72 | 7 | 17 | 72 |
| Humanitas | 40 | 6 | 12 | 40 |
| Prentice Hall | 22 | 2 | 4 | 22 |
| Nemira | 16 | 3 | 4 | 16 |
| McGraw-Hill | 13 | 1 | 2 | 13 |
| Politehnium | 9 | 3 | 6 | 7 |
| Paladin | 6 | 2 | 3 | 6 |
| Editura Tehnică | 5 | 2 | 3 | 4 |
| MIT Press | 3 | 1 | 2 | 3 |
| Pearson | 3 | 1 | 2 | 3 |
| Editura Academiei | 0 | 0 | 0 | 0 |

Coloana `COUNT_SIMPLU` ar spune că *Polirom* are 72 de cărți: de fapt are 7, iar 72 este numărul de linii după înmulțire. Editura fără cărți rămâne în raport, cu zerouri, datorită joncțiunilor externe și a lui `COUNT(coloana)`.

## 13.4 Testează

1. Rezolvați problemele într-un fișier propriu, de exemplu `L13_sinteza.sql`, și comparați cu [solutii/sql/L13_solutii.sql](../solutii/sql/L13_solutii.sql). Pentru problemele de modificare (13.11), încheiați cu `ROLLBACK`.
2. Testele automate:

   ```powershell
   powershell -ExecutionPolicy Bypass -File tests/ruleaza.ps1
   ```

   Testul nou, [tests/13_sinteza.sql](../tests/13_sinteza.sql), verifică raportul din secțiunea 13.3 și obiectele create de soluții (funcția de popularitate, vederea cu raportul lunar).

## 13.5 Lucrează singur

Soluțiile sunt în [solutii/13-probleme-sinteza.md](../solutii/13-probleme-sinteza.md).

### Interogări

**13.1** Afișați, pentru fiecare editură, numărul de cărți, numărul de exemplare și numărul total de împrumuturi ale exemplarelor sale, inclusiv editurile fără cărți. Ordonați după numărul de împrumuturi. (Rezolvată pas cu pas în secțiunea 13.3.)

**13.2** Afișați autorii ale căror cărți au fost împrumutate de cel puțin 10 ori în total, cu numărul de împrumuturi și numărul de cititori distincți.

**13.3** Afișați cititorii care au împrumutat cărți din cel puțin trei domenii diferite.

**13.4** Afișați, pentru fiecare categorie de cititori, cititorul cu cele mai multe împrumuturi și numărul acestora.

**13.5** Afișați cărțile care au fost împrumutate în fiecare dintre ultimele trei trimestre încheiate.

**13.6** Afișați durata medie (în zile) a împrumuturilor încheiate pentru fiecare domeniu de prim nivel și diferența față de media generală.

**13.7** Afișați exemplarele care au fost împrumutate de același cititor de cel puțin două ori.

**13.8** Afișați luna din 2026 cu cele mai multe împrumuturi și luna cu cele mai puține.

**13.9** Afișați „cititorii fideli”: cei care au împrumutat cărți în cel puțin patru dintre cele cinci luni ale perioadei februarie–iunie 2026, cu numărul de luni în care au împrumutat.

**13.10** Afișați gradul de utilizare al fiecărui exemplar în anul 2025: numărul de zile petrecute la cititori în 2025, raportat la 365, în procente. Țineți cont de împrumuturile care încep în 2024 sau se încheie în 2026 (doar zilele din 2025 se numără). Ordonați descrescător.

### Modificări și programare

**13.11** Biblioteca casează exemplarele în starea `DETERIORAT` care nu au mai fost împrumutate în ultimele două luni. Scrieți comanda (sau comenzile) necesare și verificați efectul în jurnalul stărilor din Lucrarea 12.

**13.12** Scrieți o procedură care trimite (afișează cu `DBMS_OUTPUT`) un mesaj de reamintire pentru fiecare împrumut care expiră în următoarele trei zile: `Stimate/Stimată <nume>, vă reamintim că exemplarul „<titlu>” trebuie returnat până la <data>.`

**13.13** Scrieți o funcție care calculează „scorul de popularitate” al unei cărți: numărul de împrumuturi din ultimele 12 luni, plus de două ori numărul de rezervări active, împărțit la numărul de exemplare utilizabile. Afișați primele cinci cărți după acest scor.

**13.14** Scrieți un trigger care, la casarea unui exemplar (starea devine `CASAT`), anulează rezervările active ale cărții dacă aceasta nu mai are niciun exemplar utilizabil.

**13.15** Proiectați și implementați un **raport lunar** pentru conducerea bibliotecii, sub forma unei vederi: pentru fiecare lună, numărul de împrumuturi, numărul de cititori distincți, numărul de returnări întârziate, suma penalităților emise și suma încasată.

## 13.6 Verificați-vă înțelegerea

> [!NOTE]
> **Verificați-vă înțelegerea**
>
> 1. De ce crește numărul de linii după fiecare joncțiune pe drumul `edituri` → `carti` → `exemplare` → `imprumuturi`?
> 2. Când este nevoie de `COUNT(DISTINCT ...)` într-un raport cu joncțiuni?
> 3. De ce problema 13.14 nu poate fi rezolvată cu un trigger de linie obișnuit?
> 4. De ce raportul lunar (13.15) este mai potrivit ca vedere decât ca tabelă completată periodic?

<details>
<summary>Răspunsuri</summary>

**1.** Fiecare pas merge de la părinte la copii: o linie a părintelui apare o dată pentru fiecare copil (o editură pentru fiecare carte, o carte pentru fiecare exemplar, un exemplar pentru fiecare împrumut). Joncțiunea externă adaugă și câte o linie pentru părinții fără copii.

**2.** Când numărăm entități aflate mai sus pe drum decât ultima tabelă din joncțiune: ele se repetă pe linii, deci fără `DISTINCT` am număra liniile, nu entitățile.

**3.** Triggerul trebuie să citească tabela `exemplare` (celelalte exemplare ale cărții) chiar în timpul unei comenzi care o modifică, ceea ce produce `ORA-04091` (tabela în schimbare). Un trigger compus memorează cărțile afectate la fiecare linie și face verificarea după comandă, în secțiunea `AFTER STATEMENT`.

**4.** Vederea calculează raportul din datele curente la fiecare interogare, deci nu poate fi depășită și nu are nevoie de o procedură de actualizare. Pentru volume mari de date, o vedere materializată (Lucrarea 10) păstrează avantajul și reduce timpul de răspuns.

</details>

## 13.7 Ce s-a schimbat

```powershell
git diff --stat etapa-12 etapa-13
```

Etapa adaugă:
- lecția capitolului de sinteză, cu metoda de lucru aplicată pe problema 13.1;
- soluțiile `solutii/13-probleme-sinteza.md` și `solutii/sql/L13_solutii.sql`;
- testul `tests/13_sinteza.sql`.

Baza de date nu primește obiecte noi prin lecție. Soluțiile creează procedura `trimite_reamintiri`, funcția `scor_popularitate` și vederea `v_raport_lunar`; triggerul de la 13.14 se șterge la finalul fișierului de soluții.

Cu această etapă, proiectul bazei de date este complet. Aplicația desktop care folosește baza, prin pachetul `pkg_biblioteca`, este proiectul pereche [eLibrary-Aplicatie-proiect](https://github.com/ieeia-cursuri/eLibrary-Aplicatie-proiect).
