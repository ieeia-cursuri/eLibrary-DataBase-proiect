# Lucrarea 10. Vederi, indecși și drepturi de acces

> [!IMPORTANT]
> **Obiectivele lucrării**
>
> - salvați interogările frecvente ca vederi și le folosiți ca pe niște tabele;
> - restricționați, prin vederi, datele vizibile și modificabile;
> - creați indecși și citiți planul de execuție al unei interogări;
> - acordați și retrageți drepturi de acces între conturile echipelor.

## 10.1 Obiectivul etapei

Salvezi interogările frecvente ca vederi, restricționezi prin vederi datele vizibile și modificabile, creezi un index și citești planul de execuție, apoi acorzi și retragi drepturi de acces între conturile a două echipe. Exemplele ghidate sunt în `sql/L10_vederi.sql` (contul echipei) și `sql/L10_vederi_vecin.sql` (contul echipei vecine).

## 10.2 Ce trebuie să știi dinainte

> [!NOTE]
> **Înainte de a începe**
>
> Pentru partea de securitate lucrați în pereche cu o altă echipă: aveți nevoie de numele contului ei. Capitolele 13, 17 și 18 din curs prezintă vederile, indecșii și securitatea.

Interogările folosite în definițiile vederilor sunt cele din lucrările [6](06-jonctiuni.md)–[8](08-subinterogari-analitice.md). Indecșii creați automat de cheile primare și unice sunt în [Lucrarea 3](03-tabele-constrangeri.md).

> [!NOTE]
> **Pentru administrator: contul echipei vecine**
>
> La laborator, echipa vecină are propriul cont. Acasă, în containerul Docker, contul `bib_6403_2` (parola `Bib6403_2`) se creează automat doar la prima pornire a unui container nou. Pentru un container existent, rulați o dată:
>
> ```powershell
> docker exec elib-db bash -c "printf 'ALTER SESSION SET CONTAINER = XEPDB1;\n@/docker/cont-vecin.sql\n' | sqlplus -s / as sysdba"
> ```
>
> Scriptul [docker/cont-vecin.sql](../docker/cont-vecin.sql) poate fi rulat și din SQL Developer, conectat ca `SYSTEM` la serviciul `XEPDB1`. În SQL Developer creați apoi o a doua conexiune, pentru contul `bib_6403_2`.

## 10.3 Noțiuni esențiale

| **Obiect** | **Ce este** | **Comenzi** |
|---|---|---|
| **vedere** (*view*) | o interogare salvată sub un nume; nu stochează date | `CREATE OR REPLACE VIEW … AS SELECT …`, `DROP VIEW` |
| **vedere materializată** | o interogare al cărei rezultat este stocat și reîmprospătat | `CREATE MATERIALIZED VIEW …` |
| **index** | structură care accelerează căutările după anumite coloane | `CREATE INDEX … ON tabela (coloane)`, `DROP INDEX` |
| **sinonim** | un nume alternativ pentru un obiect, eventual din altă schemă | `CREATE SYNONYM … FOR schema.obiect` |
| **privilegiu pe obiect** | dreptul altui cont de a citi sau modifica un obiect | `GRANT SELECT ON … TO …`, `REVOKE` |

## 10.4 O vedere pentru catalog

### Teorie

O **vedere** (*view*) este o interogare salvată sub un nume, cu `CREATE OR REPLACE VIEW nume AS SELECT ...`. Vederea nu stochează date: la fiecare utilizare, Oracle execută din nou interogarea din definiție, deci rezultatul este mereu actual. O vedere ascunde complexitatea (aici, cinci tabele și trei subinterogări) și se interoghează ca o tabelă.

### În proiect

Catalogul afișat cititorilor combină cinci tabele. Îl definim o singură dată, ca vedere:

```sql
CREATE OR REPLACE VIEW v_catalog AS
SELECT c.pk_carte,
       c.titlu,
       (SELECT LISTAGG(a.prenume || ' ' || a.nume, ', ') WITHIN GROUP (ORDER BY ca.ordine)
        FROM   carti_autori ca JOIN autori a ON a.pk_autor = ca.pk_autor
        WHERE  ca.pk_carte = c.pk_carte)                                  AS autori,
       e.denumire                                                         AS editura,
       d.denumire                                                         AS domeniu,
       c.an_aparitie,
       c.limba,
       (SELECT COUNT(*) FROM exemplare x
        WHERE  x.pk_carte = c.pk_carte AND x.stare NOT IN ('PIERDUT', 'CASAT')) AS exemplare,
       (SELECT COUNT(*) FROM exemplare x
        WHERE  x.pk_carte = c.pk_carte AND x.stare NOT IN ('PIERDUT', 'CASAT')
        AND    NOT EXISTS (SELECT 1 FROM imprumuturi i
                           WHERE i.pk_exemplar = x.pk_exemplar AND i.data_returnare IS NULL)) AS disponibile
FROM   carti c
LEFT JOIN edituri e ON e.pk_editura = c.pk_editura
JOIN   domenii d    ON d.pk_domeniu = c.pk_domeniu;
```

Din acest moment, catalogul se interoghează ca o tabelă:

```sql
SELECT titlu, autori, exemplare, disponibile
FROM   v_catalog
WHERE  domeniu = 'Roman'
ORDER  BY titlu;
```

Fișierul: [sql/L10_vederi.sql](../sql/L10_vederi.sql), secțiunea `-- 10.2.1`.

### Rezultat

*9 rânduri*

| TITLU | AUTORI | EXEMPLARE | DISPONIBILE |
|---|---|---|---|
| 1984 | George Orwell | 2 | 1 |
| Baltagul | Mihail Sadoveanu | 3 | 2 |
| Crimă și pedeapsă | Feodor Dostoievski | 2 | 2 |
| Enigma Otiliei | George Călinescu | 3 | 3 |
| Ion | Liviu Rebreanu | 3 | 2 |
| Maitreyi | Mircea Eliade | 2 | 2 |
| Micul prinț | Antoine de Saint-Exupéry | 2 | 2 |
| Moromeții | Marin Preda | 2 | 2 |
| Pădurea spânzuraților | Liviu Rebreanu | 2 | 1 |

Vederea nu păstrează date: la fiecare interogare, Oracle execută din nou definiția ei, deci numărul de exemplare disponibile este întotdeauna actual.

## 10.5 O vedere care restricționează modificările

### Teorie

Prin anumite vederi (pe o singură tabelă, fără grupări) se pot modifica datele tabelei de bază. Clauza `WITH CHECK OPTION` refuză orice `INSERT` sau `UPDATE` după care linia nu ar mai îndeplini condiția din `WHERE`-ul vederii, deci nu ar mai fi vizibilă prin ea. `WITH READ ONLY` interzice orice modificare (exercițiul 10.9).

### În proiect

Bibliotecarul responsabil de secția de limbi străine poate gestiona doar cărțile în limba engleză:

```sql
CREATE OR REPLACE VIEW v_carti_engleza AS
SELECT pk_carte, isbn, titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini, limba
FROM   carti
WHERE  limba = 'engleză'
WITH CHECK OPTION;
```

```sql
UPDATE v_carti_engleza SET limba = 'română' WHERE titlu = 'Clean Code';
```

```text
ORA-01402: view WITH CHECK OPTION where-clause violation
```
Modificarea ar fi scos linia din vedere, deci este refuzată.

Fișierul: [sql/L10_vederi.sql](../sql/L10_vederi.sql), secțiunea `-- 10.2.2`.

### Rezultat

Comanda `UPDATE` este refuzată cu eroarea de mai sus, iar cartea *Clean Code* rămâne în limba engleză. Fișierul de lucru pune comanda într-un bloc PL/SQL care afișează eroarea, ca scriptul să continue.

## 10.6 Un index și planul de execuție

### Teorie

Un **index** este o structură separată, ordonată după valorile uneia sau mai multor coloane, care permite găsirea rapidă a liniilor fără citirea întregii tabele. Un index pe o expresie (*function-based index*) ajută condițiile scrise exact cu aceeași expresie. **Planul de execuție** (`EXPLAIN PLAN` + `DBMS_XPLAN.DISPLAY`) arată cum a ales optimizatorul să execute interogarea: citire completă (`TABLE ACCESS FULL`) sau prin index (`INDEX RANGE SCAN`).

### În proiect

Căutările de cititori se fac, de regulă, după nume, scris oricum de bibliotecar. Un index pe expresia `UPPER(nume)` permite căutarea rapidă, indiferent de majuscule:

```sql
CREATE INDEX ix_cititori_nume_upper ON cititori (UPPER(nume));

EXPLAIN PLAN FOR
SELECT * FROM cititori WHERE UPPER(nume) = 'IONESCU';

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);
```

În SQL Developer, planul se obține și cu `F10`. Pe tabele foarte mici (18 cititori), optimizatorul poate alege și citirea completă a tabelei (`TABLE ACCESS FULL`), dacă o estimează mai ieftină decât folosirea indexului. Indecșii își arată utilitatea pe tabele mari (exercițiul 10.13).

Fișierul: [sql/L10_vederi.sql](../sql/L10_vederi.sql), secțiunea `-- 10.2.3`.

### Rezultat

Planul obținut la rularea noastră:

```text
--------------------------------------------------------------------------------------------
| Id  | Operation                           | Name                   | Rows  | Cost (%CPU)|
--------------------------------------------------------------------------------------------
|   0 | SELECT STATEMENT                    |                        |     1 |     2   (0)|
|   1 |  TABLE ACCESS BY INDEX ROWID BATCHED| CITITORI               |     1 |     2   (0)|
|*  2 |   INDEX RANGE SCAN                  | IX_CITITORI_NUME_UPPER |     1 |     1   (0)|
--------------------------------------------------------------------------------------------

Predicate Information (identified by operation id):
   2 - access(UPPER("NUME")='IONESCU')
```

(Coloanele *Bytes* și *Time* au fost omise.) Aici optimizatorul a folosit indexul: condiția este scrisă exact cu expresia indexată, `UPPER(nume)`. Pe o tabelă atât de mică, alegerea depinde de statisticile disponibile; dacă vedeți `TABLE ACCESS FULL`, nu este o greșeală. Indexul apare în dicționarul de date cu tipul `FUNCTION-BASED NORMAL`:

| INDEX_NAME | INDEX_TYPE | UNIQUENESS |
|---|---|---|
| IX_CITITORI_CATEGORIE | NORMAL | NONUNIQUE |
| IX_CITITORI_NUME_UPPER | FUNCTION-BASED NORMAL | NONUNIQUE |
| PK_CITITORI | NORMAL | UNIQUE |
| UK_CITITORI_EMAIL | NORMAL | UNIQUE |

## 10.7 Drepturi de acces între echipe

### Teorie

Fiecare cont Oracle are propria **schemă**: obiectele create de el. Alt cont poate folosi un obiect doar dacă proprietarul îi acordă un **privilegiu pe obiect**: `GRANT SELECT ON obiect TO cont`, retras cu `REVOKE`. Obiectul se scrie atunci cu numele schemei în față (`bib_6403_1.v_catalog`), iar un **sinonim** (`CREATE SYNONYM`) dă un nume scurt. Acordând drept doar pe vedere, nu pe tabele, proprietarul controlează exact ce date vede celălalt cont.

### În proiect

Echipa `bib_6403_1` permite echipei `bib_6403_2` să consulte catalogul, dar nu și datele cititorilor:

```sql
-- în contul bib_6403_1
GRANT SELECT ON v_catalog TO bib_6403_2;
```

```sql
-- în contul bib_6403_2
SELECT titlu, disponibile FROM bib_6403_1.v_catalog WHERE disponibile > 0;
SELECT * FROM bib_6403_1.cititori;   -- ORA-00942: table or view does not exist
CREATE SYNONYM catalog_colegi FOR bib_6403_1.v_catalog;
SELECT COUNT(*) FROM catalog_colegi;
```

Observați că, pentru a nu dezvălui existența obiectelor la care nu aveți acces, Oracle răspunde cu „tabela nu există”, nu cu „acces interzis”. Dreptul se retrage cu `REVOKE SELECT ON v_catalog FROM bib_6403_2`.

Fișierul: [sql/L10_vederi.sql](../sql/L10_vederi.sql), secțiunea `-- 10.2.4`.

### Rezultat

În contul `bib_6403_2`, prima interogare returnează 25 de titluri cu exemplare disponibile. Citirea tabelei `cititori` este refuzată:

```text
ORA-00942: table or view does not exist
```

iar sinonimul funcționează ca un nume local:

| COUNT(*) |
|---|
| 29 |

Pentru exemplul complet, rulați întâi [sql/L10_vederi.sql](../sql/L10_vederi.sql) în contul `bib_6403_1`, apoi [sql/L10_vederi_vecin.sql](../sql/L10_vederi_vecin.sql) în contul `bib_6403_2`.

## 10.8 Capcane frecvente

> [!WARNING]
> **Atenție**
>
> - `SELECT *` **în definiția unei vederi** fixează lista de coloane la momentul creării; coloanele adăugate ulterior în tabelă nu apar în vedere până la recrearea ei.
> - **Vederi invalide**: dacă ștergeți sau redenumiți o coloană folosită de o vedere, vederea devine invalidă (apare marcată cu roșu în SQL Developer).
> - **Index pe coloană, căutare pe expresie**: un index pe `nume` nu ajută condiția `UPPER(nume) = ...`.
> - **Prea mulți indecși** încetinesc inserările și modificările. Indexați ce se caută frecvent.

## 10.9 Testează

1. Rulați cu `F5` fișierul [sql/L10_vederi.sql](../sql/L10_vederi.sql) în contul `bib_6403_1`, apoi [sql/L10_vederi_vecin.sql](../sql/L10_vederi_vecin.sql) în contul `bib_6403_2`. Ambele pot fi rulate din nou.
2. Rezolvați exercițiile într-un fișier propriu, de exemplu `L10_exercitii.sql`, și comparați cu [solutii/sql/L10_solutii.sql](../solutii/sql/L10_solutii.sql).
3. Testele automate:

   ```powershell
   powershell -ExecutionPolicy Bypass -File tests/ruleaza.ps1
   ```

   Containerul de test creează ambele conturi; fișierele `*_vecin.sql` rulează în contul `bib_6403_2`. Testul nou, [tests/10_vederi.sql](../tests/10_vederi.sql), verifică vederile, `WITH CHECK OPTION`, indexul pe expresie și dreptul acordat echipei vecine.

## 10.10 Lucrează singur

Soluțiile sunt în [solutii/10-vederi-indecsi-drepturi.md](../solutii/10-vederi-indecsi-drepturi.md).

### Nivelul 1 – de bază

**10.1** Creați vederea `v_imprumuturi_curente`, cu împrumuturile nereturnate: numele cititorului, titlul cărții, codul exemplarului, data împrumutului, data scadenței și numărul de zile de întârziere (0 dacă împrumutul este în termen).

**10.2** Folosind vederea de la 10.1, afișați doar împrumuturile restante, ordonate descrescător după întârziere.

**10.3** Creați vederea `v_cititori_public`, cu numele, prenumele și categoria cititorilor activi, fără date de contact și fără data nașterii.

**10.4** Afișați din dicționarul de date (`user_views`) numele și textul vederilor create.

**10.5** Creați un index pe coloana `data_imprumut` a tabelei `imprumuturi` și verificați-l în `user_indexes` și `user_ind_columns`.

**10.6** Afișați toți indecșii tabelei `exemplare` și precizați pentru fiecare dacă a fost creat de voi sau automat, de o constrângere.

### Nivelul 2 – intermediar

**10.7** Creați vederea `v_situatie_cititori`: pentru fiecare cititor, numărul de împrumuturi în curs, numărul de împrumuturi restante, suma penalităților neplătite și o coloană `poate_imprumuta` (`DA`/`NU`), conform regulilor categoriei.

**10.8** Creați vederea `v_exemplare_raft_T2` pentru exemplarele de pe raftul `T2`, cu `WITH CHECK OPTION`. Verificați că puteți modifica prețul unui exemplar prin vedere, dar nu îl puteți muta pe alt raft.

**10.9** Creați o vedere `WITH READ ONLY` peste tabela `penalitati` și verificați că o comandă `UPDATE` asupra ei este refuzată.

**10.10** Acordați echipei vecine dreptul de citire pe vederea `v_catalog` și dreptul de citire și inserare pe tabela `rezervari`. Echipa vecină inserează o rezervare în tabela voastră. Verificați apoi, în `user_tab_privs_made`, drepturile acordate.

**10.11** Retrageți dreptul de inserare acordat la 10.10 și verificați, din contul echipei vecine, că inserarea nu mai este posibilă.

**10.12** Creați vederea materializată `mv_statistici_lunare`, cu numărul de împrumuturi pe lună. Inserați un împrumut nou, comparați vederea materializată cu interogarea directă, apoi reîmprospătați-o cu `DBMS_MVIEW.REFRESH`.

### Nivelul 3 – avansat

**10.13** Creați o tabelă `jurnal_acces` cu 200 000 de linii generate (de exemplu cu `CONNECT BY LEVEL`), cu coloanele `pk_cititor`, `moment` și `actiune`. Comparați planul de execuție și timpul unei căutări după `pk_cititor`, fără și cu index.

**10.14** Explicați de ce condiția `WHERE TRUNC(data_imprumut) = DATE '2026-03-18'` nu poate folosi indexul creat la 10.5 și rescrieți-o astfel încât să îl poată folosi.

**10.15** Proiectați drepturile pentru trei tipuri de utilizatori ai bibliotecii: *cititor* (vede doar catalogul), *bibliotecar* (gestionează împrumuturile și rezervările, vede cititorii) și *raportare* (citește statisticile). Scrieți comenzile `CREATE ROLE` și `GRANT` necesare, așa cum le-ar rula administratorul.

**10.16** Scrieți o interogare pe dicționarul de date care afișează, pentru fiecare tabelă a schemei, numărul de coloane, numărul de constrângeri de fiecare tip și numărul de indecși.

## 10.11 Verificați-vă înțelegerea

> [!NOTE]
> **Verificați-vă înțelegerea**
>
> 1. O vedere stochează date? Ce se întâmplă cu rezultatul ei când se modifică tabelele de bază?
> 2. Ce efect are clauza `WITH CHECK OPTION`?
> 3. De ce optimizatorul poate ignora un index pe o tabelă mică?
> 4. Ce vede un utilizator căruia i s-a acordat `SELECT` pe o vedere, dar nu și pe tabelele de bază?

<details>
<summary>Răspunsuri</summary>

**1.** Nu; vederea este o interogare salvată, deci rezultatul reflectă mereu datele curente ale tabelelor de bază.

**2.** Refuză inserările și modificările făcute prin vedere care ar produce linii ce nu mai satisfac condiția `WHERE` a vederii.

**3.** Pe o tabelă cu câteva blocuri, citirea completă costă mai puțin decât citirea indexului urmată de accesul la tabelă.

**4.** Vede doar coloanele și liniile definite de vedere; tabelele de bază rămân inaccesibile.

</details>

## 10.12 Ce s-a schimbat

```powershell
git diff --stat etapa-09 etapa-10
```

Etapa adaugă:
- exemplele lucrării, `sql/L10_vederi.sql` și `sql/L10_vederi_vecin.sql`;
- contul echipei vecine: `docker/cont-vecin.sql`, creat la prima pornire a containerului (`docker/initdb/01-biblioteca.sh`) și în containerul de test (`tests/initdb/01-cont.sh`); `tests/sqlplus.sh` rulează fișierele `*_vecin.sql` în acest cont;
- soluțiile `solutii/10-vederi-indecsi-drepturi.md` și `solutii/sql/L10_solutii.sql`;
- testul `tests/10_vederi.sql`; testul `tests/03_schema.sql` verifică acum numele generate doar pentru chei (vederile `WITH CHECK OPTION` creează constrângeri de tip `V` cu nume generate).

Baza de date primește obiecte noi: vederile `v_catalog` și `v_carti_engleza`, indexul `ix_cititori_nume_upper` și dreptul `SELECT` pe `v_catalog` pentru `bib_6403_2`.
