# Lucrarea 4. Popularea bazei de date

> [!IMPORTANT]
> **Obiectivele lucrării**
>
> - inserați date respectând ordinea dependențelor dintre tabele;
> - obțineți cheile generate automat și le folosiți la inserările ulterioare;
> - folosiți valorile `NULL` și `DEFAULT`, literalii de dată și subinterogările în comanda `INSERT`;
> - confirmați sau anulați modificările cu `COMMIT` și `ROLLBACK`;
> - încărcați datele de lucru dintr-un script și importați date dintr-un fișier CSV.

## 4.1 Obiectivul etapei

Umpli tabelele create în Lucrarea 3. Întâi inserezi de mână câteva linii, în ordinea dependențelor, ca să înțelegi cum se leagă cheile. Apoi încarci **datele de lucru** din Anexa B ([sql/lab_Anexa_B_date.sql](../sql/lab_Anexa_B_date.sql)): 29 de cărți, 56 de exemplare, 18 cititori, 188 de împrumuturi. Toate lucrările următoare și soluțiile lor folosesc aceste date.

## 4.2 Ce trebuie să știi dinainte

> [!NOTE]
> **Înainte de a începe**
>
> Tabelele bazei BIBLIOTECA trebuie să existe, goale, în contul echipei (exercițiul 3.17: rulați [sql/lab_Anexa_A_schema.sql](../sql/lab_Anexa_A_schema.sql)). Recitiți capitolul 6 din curs (*Introducerea datelor*) și secțiunea despre comanda `INSERT` din capitolul 14.

Din [Lucrarea 3](03-tabele-constrangeri.md): coloanele de identitate, valorile implicite și codurile de eroare ale constrângerilor.

## 4.3 Formele comenzii INSERT și tranzacția

### Teorie

**DML** (*Data Manipulation Language*) este partea din SQL care modifică datele: `INSERT`, `UPDATE`, `DELETE`, `MERGE`. Comanda `INSERT` are mai multe forme:

| Formă | Exemplu |
|---|---|
| valori explicite, cu listă de coloane | `INSERT INTO edituri (denumire, oras) VALUES ('Litera', 'București');` |
| valoarea implicită a coloanei | `INSERT INTO edituri (denumire, oras, tara) VALUES ('Corint', 'București', DEFAULT);` |
| valoare lipsă | `INSERT INTO autori (nume, prenume, an_nastere) VALUES ('Anonim', NULL, NULL);` |
| literal de dată | `DATE '2026-11-10'` (format ANSI, independent de setările sesiunii) |
| cheie obținută printr-o subinterogare | `VALUES (..., (SELECT pk_editura FROM edituri WHERE denumire = 'Polirom'))` |
| rezultatul unei interogări | `INSERT INTO tabela (coloane) SELECT ... FROM ...` |

Toate inserările fac parte dintr-o **tranzacție**, care se încheie în unul din două moduri:
- cu `COMMIT`: modificările devin definitive și vizibile celorlalți utilizatori;
- cu `ROLLBACK`: modificările sunt anulate.

SQL Developer nu confirmă automat modificările: până la `COMMIT`, ele sunt vizibile doar în sesiunea voastră.

### În proiect

Cheile primare sunt generate automat (`IDENTITY`), deci la inserarea unei linii copil trebuie să aflăm cheia părintelui. Cea mai sigură metodă este căutarea părintelui după o valoare unică (cod, denumire), printr-o subinterogare. Exemplul ghidat 4.2.1 din îndrumar, pe tabelele goale:

```sql
INSERT INTO domenii (cod_domeniu, denumire) VALUES ('LIT', 'Literatură');

INSERT INTO domenii (cod_domeniu, denumire, pk_domeniu_parinte)
VALUES ('ROM', 'Roman', (SELECT pk_domeniu FROM domenii WHERE cod_domeniu = 'LIT'));

INSERT INTO edituri (denumire, oras) VALUES ('Polirom', 'Iași');

INSERT INTO autori (nume, prenume, an_nastere, an_deces, tara)
VALUES ('Rebreanu', 'Liviu', 1885, 1944, 'România');

INSERT INTO carti (isbn, titlu, pk_editura, pk_domeniu, an_aparitie, nr_pagini)
VALUES ('978-0-1037-7919-1', 'Ion',
        (SELECT pk_editura FROM edituri WHERE denumire = 'Polirom'),
        (SELECT pk_domeniu FROM domenii WHERE cod_domeniu = 'ROM'),
        1920, 512);

INSERT INTO carti_autori (pk_carte, pk_autor, ordine)
VALUES ((SELECT pk_carte FROM carti WHERE isbn = '978-0-1037-7919-1'),
        (SELECT pk_autor FROM autori WHERE nume = 'Rebreanu' AND prenume = 'Liviu'),
        1);

SELECT pk_carte, titlu, limba FROM carti;

ROLLBACK;
```

### Rezultat

| PK_CARTE | TITLU | LIMBA |
|---|---|---|
| 1 | Ion | română |

Limba cărții nu a fost precizată, deci a primit valoarea implicită `'română'`. Deoarece acestea au fost doar exerciții de încălzire, `ROLLBACK` le anulează.

> [!WARNING]
> **Atenție: rulați din nou Anexa A înaintea Anexei B**
>
> `ROLLBACK` anulează liniile, dar **nu** și valorile consumate de generatoarele de identitate. După exemplul de mai sus, următorul domeniu inserat primește cheia 3, nu 1. Scriptul Anexei B se bazează pe cheile 1, 2, 3... (de exemplu, domeniul *Roman* are părintele 1). Rulat acum, scriptul eșuează:
>
> ```text
> INSERT INTO domenii (cod_domeniu, denumire, pk_domeniu_parinte) VALUES ('ROM', 'Roman', 1)
> ORA-02291: integrity constraint (BIB_6403_1.FK_DOMENII_PARINTE) violated - parent key not found
> ```
>
> De aceea, Anexa B se rulează **imediat după Anexa A**, pe o schemă proaspăt creată: rulați din nou `sql/lab_Anexa_A_schema.sql`, apoi `sql/lab_Anexa_B_date.sql`.

## 4.4 Încărcarea datelor de lucru

### Teorie

Un **script** este un fișier cu mai multe comenzi SQL, rulat dintr-o dată (`F5` în SQL Developer, `@fisier.sql` în SQL\*Plus). Datele unei aplicații se încarcă, de obicei, din scripturi: se pot rula din nou oricând, pe orice calculator, cu același rezultat.

### În proiect

Datele de lucru se încarcă din scriptul [sql/lab_Anexa_B_date.sql](../sql/lab_Anexa_B_date.sql). Deschideți-l în SQL Developer (**File → Open**) și verificați că foaia este asociată conexiunii echipei. Rulați-l cu `F5`; scriptul se încheie cu `COMMIT`. Cu serverul din Docker, un volum nou (`docker compose down -v`, apoi `docker compose up -d`) rulează singur anexele A și B.

| Tabelă | Linii | Observații utile pentru exerciții |
|---|---|---|
| `domenii` | 13 | trei niveluri: *Tehnică* > *Informatică* > *Baze de date*, *Programare* |
| `edituri` | 11 | *Editura Academiei* nu are nicio carte în catalog |
| `autori` | 32 | *Ion Creangă* nu are nicio carte în catalog |
| `carti` | 29 | *SQL Performance Explained* nu are editură; *Antologie de povestiri științifico-fantastice* nu are autori; *Baze de date relaționale. Culegere de probleme* nu are exemplare |
| `carti_autori` | 37 | *Introduction to Algorithms* are patru autori |
| `exemplare` | 56 | `BIB-0003` casat, `BIB-0004` uzat, `BIB-0016` deteriorat, `BIB-0021` pierdut |
| `categorii_cititori` | 4 | Student, Cadru didactic, Personal, Extern |
| `cititori` | 18 | *Zaharia Paul* nu a împrumutat nimic; *Nistor Diana* este inactivă; *Ilie Raluca* nu are e-mail și telefon |
| `bibliotecari` | 4 | ierarhie pe trei niveluri: Avram > Toma > Dobre |
| `imprumuturi` | 188 | martie 2025 – noiembrie 2026; 13 în curs, dintre care 6 restante |
| `rezervari` | 9 | 4 active, 3 onorate, 2 anulate |
| `penalitati` | 34 | 8 neplătite, în valoare totală de 56 de lei |

Persoanele, codurile ISBN și edițiile sunt fictive; titlurile și autorii operelor literare sunt reali.

> [!NOTE]
> **Observație**
>
> Împrumuturile în curs sunt datate relativ la ziua în care rulați scriptul (`TRUNC(SYSDATE) - 20` înseamnă „acum 20 de zile”). Astfel, exercițiile despre împrumuturile restante au sens indiferent de data la care lucrați. Celelalte date sunt fixe.

> [!NOTE]
> **Observație: de unde provin împrumuturile**
>
> Îndrumarul tipărește integral datele de catalog (secțiunile 1–9 ale scriptului) și doar începutul împrumuturilor și al penalităților. Restul împrumuturilor și penalităților au fost generate cu [scripts/date/genereaza-imprumuturi.mjs](../scripts/date/genereaza-imprumuturi.mjs), astfel încât rezultatele afișate în lucrări și în soluții să fie exact cele din îndrumar. Generatorul respectă și regulile bibliotecii: scadența după categorie, fără suprapuneri pe același exemplar, penalitatea calculată din zilele de întârziere. Nu aveți nevoie de el: datele sunt deja în `sql/`.

### Rezultat

Numărul de linii din fiecare tabelă, din [sql/L04_populare.sql](../sql/L04_populare.sql):

```sql
SELECT 'domenii' AS tabela, COUNT(*) AS nr FROM domenii
UNION ALL SELECT 'edituri', COUNT(*) FROM edituri
UNION ALL SELECT 'autori', COUNT(*) FROM autori
UNION ALL SELECT 'carti', COUNT(*) FROM carti
UNION ALL SELECT 'carti_autori', COUNT(*) FROM carti_autori
UNION ALL SELECT 'exemplare', COUNT(*) FROM exemplare
UNION ALL SELECT 'categorii_cititori', COUNT(*) FROM categorii_cititori
UNION ALL SELECT 'cititori', COUNT(*) FROM cititori
UNION ALL SELECT 'bibliotecari', COUNT(*) FROM bibliotecari
UNION ALL SELECT 'imprumuturi', COUNT(*) FROM imprumuturi
UNION ALL SELECT 'rezervari', COUNT(*) FROM rezervari
UNION ALL SELECT 'penalitati', COUNT(*) FROM penalitati;
```

| TABELA | NR |
|---|---|
| domenii | 13 |
| edituri | 11 |
| autori | 32 |
| carti | 29 |
| carti_autori | 37 |
| exemplare | 56 |
| categorii_cititori | 4 |
| cititori | 18 |
| bibliotecari | 4 |
| imprumuturi | 188 |
| rezervari | 9 |
| penalitati | 34 |

## 4.5 Inserarea rezultatului unei interogări

### Teorie

Comanda `INSERT ... SELECT` inserează toate liniile returnate de o interogare. Valorile se pot calcula din alte tabele, deci nu trebuie scrise de mână.

### În proiect

Înregistrăm un împrumut al exemplarului `BIB-0002` pentru cititorul cu adresa `paul.zaharia@exemplu.ro`. Scadența se calculează din categoria cititorului; joncțiunea dintre `cititori` și `categorii_cititori` este explicată în Lucrarea 6.

```sql
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta)
SELECT (SELECT pk_exemplar FROM exemplare WHERE cod_inventar = 'BIB-0002'),
       c.pk_cititor,
       2,
       TRUNC(SYSDATE),
       TRUNC(SYSDATE) + cat.zile_imprumut
FROM   cititori c
JOIN   categorii_cititori cat ON cat.pk_categorie = c.pk_categorie
WHERE  c.email = 'paul.zaharia@exemplu.ro';

SELECT i.pk_imprumut, c.nume, c.prenume, i.data_imprumut, i.data_scadenta
FROM   imprumuturi i JOIN cititori c ON c.pk_cititor = i.pk_cititor
WHERE  c.email = 'paul.zaharia@exemplu.ro';

ROLLBACK;
```

### Rezultat

| PK_IMPRUMUT | NUME | PRENUME | DATA_IMPRUMUT | DATA_SCADENTA |
|---|---|---|---|---|
| 189 | Zaharia | Paul | 10.12.2026 | 24.12.2026 |

Paul Zaharia este student, deci scadența este peste 14 zile. Datele din rezultat depind de ziua rulării. `ROLLBACK` anulează împrumutul.

## 4.6 Copierea unei tabele pentru experimente

### Teorie

Comanda `CREATE TABLE ... AS SELECT` (CTAS) creează o tabelă nouă, cu structura și datele rezultatului unei interogări. Este utilă pentru a experimenta fără a afecta datele de referință.

### În proiect

```sql
CREATE TABLE carti_copie AS SELECT * FROM carti;

SELECT constraint_name, constraint_type, search_condition
FROM   user_constraints
WHERE  table_name = 'CARTI_COPIE';

DROP TABLE carti_copie PURGE;
```

### Rezultat

| CONSTRAINT_NAME | CONSTRAINT_TYPE | SEARCH_CONDITION |
|---|---|---|
| SYS_C008873 | C | "PK_CARTE" IS NOT NULL |
| SYS_C008874 | C | "TITLU" IS NOT NULL |
| SYS_C008875 | C | "PK_DOMENIU" IS NOT NULL |
| SYS_C008876 | C | "LIMBA" IS NOT NULL |

Tabela copiată preia coloanele, tipurile și restricțiile `NOT NULL`. **Nu** preia cheia primară, cheile străine, constrângerile `UNIQUE` și `CHECK` sau valorile implicite.

## 4.7 Capcane frecvente

> [!WARNING]
> **Atenție**
>
> - **Inserarea fără listă de coloane** (`INSERT INTO carti VALUES (...)`) depinde de ordinea coloanelor și se strică la prima modificare a tabelei.
> - **Datele scrise ca text** (`'10-NOV-26'`) depind de limba și formatul sesiunii. Folosiți `DATE 'AAAA-LL-ZZ'`.
> - **Subinterogarea care returnează mai multe linii** produce `ORA-01427`: căutați părintele după o valoare cu adevărat unică.
> - **Uitarea** `COMMIT`**-ului.** Datele inserate și neconfirmate dispar la închiderea sesiunii și nu sunt văzute de colegi.
> - **Apostroful din text** se dublează: `'Saint-Exupéry'` nu are probleme, dar `'O''Reilly'` trebuie scris cu două apostrofuri.
> - `INSERT ALL` **pe o tabelă cu identitate** generează o singură cheie pentru toate ramurile `INTO` și eșuează cu `ORA-00001` (soluția exercițiului 4.12).

## 4.8 Testează

1. Rulați cu `F5`, în ordine: `sql/lab_Anexa_A_schema.sql`, `sql/lab_Anexa_B_date.sql`, `sql/L04_populare.sql`.
2. Testele automate:

   ```powershell
   powershell -ExecutionPolicy Bypass -File tests/ruleaza.ps1
   ```

   Testul nou, [tests/04_date.sql](../tests/04_date.sql), verifică datele de lucru:
   - numărul de linii din fiecare tabelă;
   - 13 împrumuturi în curs, dintre care 6 restante;
   - 8 penalități neplătite, în valoare de 56 de lei;
   - regulile de împrumut: scadența după categorie, suma penalităților, fără împrumuturi suprapuse ale aceluiași exemplar.

   ```text
   Testele din tests/:
     [OK]   tests/00_server.sql
     [OK]   tests/01_mediu.sql
     [OK]   tests/03_schema.sql
     [OK]   tests/04_date.sql
   TOATE TESTELE AU TRECUT.
   ```

## 4.9 Lucrează singur

Exercițiile din această lucrare adaugă date noi. La sfârșitul lucrării, anulați modificările neconfirmate cu `ROLLBACK` sau rulați din nou scripturile din anexele A și B, pentru ca rezultatele din lucrările următoare să coincidă cu soluțiile. Soluțiile sunt în [solutii/04-popularea-bazei.md](../solutii/04-popularea-bazei.md).

### Nivelul 1 – de bază

**4.1** Inserați editura *Litera*, cu sediul în București, fără a preciza țara. Verificați valoarea coloanei `tara`.

**4.2** Inserați autorul *Ioan Slavici* (1848–1925, România).

**4.3** Inserați cartea *Moara cu noroc* (1881, 160 de pagini, editura Litera, domeniul `ROM`), obținând cheile editurii și domeniului prin subinterogări. Legați apoi cartea de autorul Ioan Slavici.

**4.4** Inserați două exemplare ale cărții *Moara cu noroc*, cu codurile `BIB-0100` și `BIB-0101`, data achiziției de astăzi, prețul 32,50 lei și raftul `R1`.

**4.5** Inserați-vă ca cititor, în categoria *Student*, cu adresa voastră de e-mail. Data înscrierii trebuie să primească automat data curentă.

**4.6** Afișați numărul de linii din fiecare tabelă, folosind interogarea din secțiunea 4.4, și verificați că numerele cresc corespunzător inserărilor voastre.

### Nivelul 2 – intermediar

**4.7** Înregistrați împrumutul exemplarului `BIB-0100` către voi înșivă, astăzi, cu scadența calculată automat din categoria voastră de cititor, folosind `INSERT ... SELECT`.

**4.8** Scrieți câte o comandă `INSERT` care încalcă: cheia străină spre exemplare; constrângerea privind data scadenței; unicitatea codului de inventar; constrângerea privind starea exemplarului. Notați codul fiecărei erori.

**4.9** Inserați un cititor folosind cuvântul cheie `DEFAULT` pentru coloanele `data_inscriere` și `activ`. Ce diferență este între a scrie `DEFAULT` și a scrie `NULL` pentru coloana `data_inscriere`?

**4.10** Deschideți o a doua foaie de lucru independentă (`Ctrl + Shift + N`). Inserați un autor în prima foaie, fără `COMMIT`, și căutați-l în a doua. Confirmați apoi în prima foaie și căutați din nou. Explicați rezultatele.

**4.11** Creați tabela `carti_engleza`, copie a cărților în limba engleză, cu `CREATE TABLE ... AS SELECT`. Verificați în `user_constraints` ce constrângeri a primit tabela nouă.

**4.12** Inserați, într-o singură comandă `INSERT ALL`, domeniile de prim nivel *Istorie* (`IST`) și *Artă* (`ART`). (Atenție: comanda eșuează; soluția explică de ce și dă o variantă corectă.)

### Nivelul 3 – avansat

**4.13** Biblioteca primește lista de mai jos, în format CSV.
1. Salvați textul într-un fișier `carti_noi.csv`.
2. Importați-l într-o tabelă nouă `carti_import`, cu **Import Data** din SQL Developer (clic dreapta pe *Tables*).
3. Inserați apoi cărțile în tabela `carti` printr-o singură comandă `INSERT ... SELECT`, care traduce denumirea editurii și codul domeniului în chei.

Cum tratați editura care nu există încă?

```text
isbn,titlu,editura,cod_domeniu,an
978-0-9001-0001-1,Amintiri din copilărie,Litera,ROM,1892
978-0-9001-0002-2,"Fram, ursul polar",Litera,ROM,1932
978-0-9001-0003-3,Algoritmi fundamentali,Politehnium,PRG,2023
978-0-9001-0004-4,Rețele de senzori,Editura Tehnică,IE,2024
978-0-9001-0005-5,Istoria bibliotecilor,Editura Nouă,LIT,2020
```

**4.14** Scrieți un script care înregistrează, într-o singură tranzacție, o carte nouă cu trei autori (doi existenți, unul nou) și două exemplare, încheiat cu `COMMIT`. Ce se întâmplă cu primele inserări dacă a patra comandă eșuează? Cum vă asigurați că nu rămân date parțiale?

**4.15** Inserați un autor cu valoarea explicită `pk_autor = 1000`. Explicați de ce această practică este riscantă pentru coloanele de identitate și ce face comanda `ALTER TABLE autori MODIFY pk_autor GENERATED BY DEFAULT ON NULL AS IDENTITY (START WITH LIMIT VALUE)`.

## 4.10 Verificați-vă înțelegerea

> [!NOTE]
> **Verificați-vă înțelegerea**
>
> 1. De ce nu putem insera un exemplar înaintea cărții căreia îi aparține?
> 2. Care este diferența dintre `NULL` și `DEFAULT` într-o comandă `INSERT`?
> 3. Ce vede un coleg conectat la aceeași schemă înainte și după `COMMIT`-ul vostru?
> 4. Ce constrângeri se pierd la copierea unei tabele cu `CREATE TABLE ... AS SELECT`?

<details>
<summary>Răspunsuri</summary>

**1.** Cheia străină `exemplare.pk_carte` cere ca acea carte să existe.

**2.** `NULL` înseamnă „fără valoare”; `DEFAULT` înseamnă „valoarea implicită a coloanei”.

**3.** Înainte de `COMMIT`, colegul vede datele vechi; după `COMMIT`, le vede pe cele noi.

**4.** Cheia primară, cheile străine, `UNIQUE`, `CHECK` (în afară de `NOT NULL`), valorile implicite, indecșii.

</details>

## 4.11 Ce s-a schimbat

```powershell
git diff --stat etapa-03 etapa-04
```

Etapa adaugă:
- datele de lucru, `sql/lab_Anexa_B_date.sql` (Anexa B), și generatorul împrumuturilor, `scripts/date/genereaza-imprumuturi.mjs`;
- exemplele lucrării, `sql/L04_populare.sql`;
- soluțiile `solutii/04-popularea-bazei.md` și `solutii/sql/L04_solutii.sql`;
- testul datelor, `tests/04_date.sql`.

De acum, serverul din Docker încarcă și datele de lucru la prima pornire.
