# Lucrarea 11. PL/SQL: blocuri, funcții și proceduri

> [!IMPORTANT]
> **Obiectivele lucrării**
>
> - scrieți blocuri PL/SQL cu variabile, decizii, bucle și tratarea erorilor;
> - parcurgeți rezultatul unei interogări cu un cursor;
> - implementați calcule ca funcții stocate, apelabile din SQL;
> - implementați operații ale bibliotecii ca proceduri stocate, cu validări și mesaje de eroare proprii.

## 11.1 Obiectivul etapei

Treci de la comenzi SQL izolate la programe: scrii blocuri PL/SQL cu variabile, decizii, bucle și tratarea erorilor, parcurgi rezultatul unei interogări cu un cursor, apoi salvezi calcule ca funcții stocate și operații ale bibliotecii ca proceduri stocate, cu validări și mesaje de eroare proprii. Exemplele ghidate sunt în `sql/L11_plsql.sql`.

## 11.2 Ce trebuie să știi dinainte

> [!NOTE]
> **Înainte de a începe**
>
> Rulați din nou anexele A și B. În SQL Developer, deschideți panoul **View → Dbms Output** sau rulați blocurile cu `F5` după comanda `SET SERVEROUTPUT ON`. Capitolul 16 din curs prezintă limbajul PL/SQL.

Interogările folosite în blocuri sunt cele din lucrările [5](05-interogari-o-tabela.md)–[8](08-subinterogari-analitice.md), iar tranzacțiile (`COMMIT`, `ROLLBACK`) sunt în [Lucrarea 9](09-modificari-tranzactii.md).

Rezultatele de mai jos au fost obținute pe 10.12.2026; cele care depind de data curentă (restanțele, prelungirea) pot diferi la altă dată.

## 11.3 Noțiuni esențiale

```sql
DECLARE                                     -- declarații (opțional)
  v_nr      NUMBER := 0;
  v_titlu   carti.titlu%TYPE;               -- același tip ca o coloană
  r_cititor cititori%ROWTYPE;               -- o linie întreagă
BEGIN                                       -- instrucțiuni (obligatoriu)
  SELECT titlu INTO v_titlu FROM carti WHERE pk_carte = 1;
  IF v_nr = 0 THEN ... ELSIF ... ELSE ... END IF;
  FOR r IN (SELECT ... FROM ...) LOOP ... END LOOP;
  DBMS_OUTPUT.PUT_LINE('text ' || v_titlu);
EXCEPTION                                   -- tratarea erorilor (opțional)
  WHEN NO_DATA_FOUND THEN ...
  WHEN TOO_MANY_ROWS THEN ...
END;
/
```

| **Obiect** | **Antet** | **Se apelează** |
|---|---|---|
| funcție | `CREATE OR REPLACE FUNCTION f (p IN NUMBER) RETURN NUMBER IS ... BEGIN ... RETURN x; END;` | în SQL (`SELECT f(pk) FROM ...`) sau în PL/SQL |
| procedură | `CREATE OR REPLACE PROCEDURE p (p_in IN NUMBER, p_out OUT NUMBER) IS ... BEGIN ... END;` | `BEGIN p(1, v); END;` sau `EXEC p(...)` |
| eroare proprie | `RAISE_APPLICATION_ERROR(-20001, 'mesaj');` | cod între -20000 și -20999 |

Erorile de compilare se văd în panoul *Compiler – Log* sau cu `SHOW ERRORS` (în script), iar obiectele invalide apar marcate cu roșu în nodurile *Functions* și *Procedures*.

## 11.4 Un bloc anonim

### Teorie

**PL/SQL** este limbajul procedural al Oracle: adaugă la SQL variabile, decizii (`IF`), bucle și tratarea erorilor. Un **bloc anonim** are trei secțiuni: `DECLARE` (variabile, opțională), `BEGIN ... END` (instrucțiuni) și `EXCEPTION` (tratarea erorilor, opțională). `SELECT ... INTO` pune rezultatul unei interogări cu o singură linie în variabile. Atributul `%TYPE` declară o variabilă cu tipul unei coloane. `DBMS_OUTPUT.PUT_LINE` afișează un text, vizibil după `SET SERVEROUTPUT ON`.

### În proiect

Câte exemplare are cartea *Ion* și câte sunt disponibile acum:

```sql
SET SERVEROUTPUT ON
DECLARE
  v_titlu       carti.titlu%TYPE := 'Ion';
  v_total       NUMBER;
  v_disponibile NUMBER;
BEGIN
  SELECT COUNT(*),
         SUM(CASE WHEN NOT EXISTS (SELECT 1 FROM imprumuturi i
                                   WHERE  i.pk_exemplar = e.pk_exemplar
                                   AND    i.data_returnare IS NULL)
                  THEN 1 ELSE 0 END)
  INTO   v_total, v_disponibile
  FROM   exemplare e
  JOIN   carti c ON c.pk_carte = e.pk_carte
  WHERE  c.titlu = v_titlu
  AND    e.stare NOT IN ('PIERDUT', 'CASAT');

  DBMS_OUTPUT.PUT_LINE('Cartea „' || v_titlu || '”: ' || v_total || ' exemplare utilizabile, '
                       || v_disponibile || ' disponibile.');
END;
/
```

Fișierul: [sql/L11_plsql.sql](../sql/L11_plsql.sql), secțiunea `-- 11.2.1`.

### Rezultat

```text
Cartea „Ion”: 3 exemplare utilizabile, 2 disponibile.
```

Cartea *Ion* are trei exemplare, iar unul dintre ele este acum la un cititor.

## 11.5 Cursor: lista împrumuturilor restante

### Teorie

Un **cursor** parcurge, linie cu linie, rezultatul unei interogări cu mai multe linii. Forma cea mai simplă este bucla `FOR r IN (SELECT ...) LOOP ... END LOOP`: Oracle deschide cursorul, aduce fiecare linie în variabila `r` (cu câte un câmp pentru fiecare coloană) și închide cursorul la final.

### În proiect

```sql
BEGIN
  FOR r IN (SELECT ci.nume || ' ' || ci.prenume AS cititor,
                   c.titlu,
                   TRUNC(SYSDATE) - i.data_scadenta AS zile
            FROM   imprumuturi i
            JOIN   cititori ci  ON ci.pk_cititor = i.pk_cititor
            JOIN   exemplare e  ON e.pk_exemplar = i.pk_exemplar
            JOIN   carti c      ON c.pk_carte = e.pk_carte
            WHERE  i.data_returnare IS NULL
            AND    i.data_scadenta < TRUNC(SYSDATE)
            ORDER  BY zile DESC)
  LOOP
    DBMS_OUTPUT.PUT_LINE(RPAD(r.cititor, 22) || RPAD(r.titlu, 30) || LPAD(r.zile, 4) || ' zile');
  END LOOP;
END;
/
```

Fișierul: [sql/L11_plsql.sql](../sql/L11_plsql.sql), secțiunea `-- 11.2.2`.

### Rezultat

La rularea noastră, cu datele de lucru reconstruite:

```text
Rusu Alexandru        Dune                            26 zile
Ionescu Maria         Plumb                           16 zile
Dumitrescu Ana        The C Programming Language      15 zile
Barbu Ștefan          Câinele din Baskerville         11 zile
Lungu Ioana           Baltagul                         6 zile
Stan Mihai            Introduction to Algorithms       4 zile
```

Sunt cele 6 împrumuturi restante din Lucrarea 4. Numărul exact de zile depinde de ziua în care rulați blocul.

## 11.6 O funcție apelabilă din SQL

### Teorie

O **funcție stocată** (`CREATE OR REPLACE FUNCTION`) este un bloc cu nume, salvat în baza de date, care primește parametri și întoarce o valoare cu `RETURN`. O funcție care nu modifică date poate fi apelată direct în SQL, ca orice funcție predefinită: Oracle o execută pentru fiecare linie.

### În proiect

Modelul inițial al bibliotecii păstra un *calificativ* al cititorului într-o coloană (Lucrarea 2). Îl calculăm acum, la cerere, din istoricul împrumuturilor:

```sql
CREATE OR REPLACE FUNCTION calificativ_cititor (p_pk_cititor IN cititori.pk_cititor%TYPE)
RETURN VARCHAR2
IS
  v_total     NUMBER;
  v_intarziat NUMBER;
  v_procent   NUMBER;
BEGIN
  SELECT COUNT(*),
         SUM(CASE WHEN data_returnare > data_scadenta THEN 1 ELSE 0 END)
  INTO   v_total, v_intarziat
  FROM   imprumuturi
  WHERE  pk_cititor = p_pk_cititor
  AND    data_returnare IS NOT NULL;

  IF v_total = 0 THEN
    RETURN 'FĂRĂ ISTORIC';
  END IF;

  v_procent := 100 * v_intarziat / v_total;
  RETURN CASE
           WHEN v_procent = 0  THEN 'FOARTE BUN'
           WHEN v_procent < 20 THEN 'BUN'
           WHEN v_procent < 50 THEN 'SATISFĂCĂTOR'
           ELSE 'NESATISFĂCĂTOR'
         END;
END calificativ_cititor;
/
```

```sql
SELECT nume, prenume, calificativ_cititor(pk_cititor) AS calificativ
FROM   cititori
ORDER  BY nume;
```

Fișierul: [sql/L11_plsql.sql](../sql/L11_plsql.sql), secțiunea `-- 11.2.3`.

### Rezultat

Calificativul celor 18 cititori (primele linii):

| NUME | PRENUME | CALIFICATIV |
|---|---|---|
| Barbu | Ștefan | FOARTE BUN |
| Ciobanu | Radu | BUN |
| Constantinescu | Irina | SATISFĂCĂTOR |
| Dumitrescu | Ana | BUN |
| Gheorghiu | Dan | SATISFĂCĂTOR |
| Ilie | Raluca | FOARTE BUN |

*… încă 12 rânduri*

Distribuția calificativelor (exercițiul 11.6): 8 *SATISFĂCĂTOR*, 4 *BUN*, 4 *FOARTE BUN*, 1 *NESATISFĂCĂTOR* și 1 *FĂRĂ ISTORIC* (*Zaharia Paul*, care nu a returnat încă nicio carte).

## 11.7 O procedură cu validări

### Teorie

O **procedură stocată** (`CREATE OR REPLACE PROCEDURE`) execută o operație și nu întoarce valoare (poate întoarce date prin parametri `OUT`). Se apelează cu `EXEC nume(...)` sau dintr-un bloc. `RAISE_APPLICATION_ERROR(cod, mesaj)` oprește execuția cu o eroare proprie (coduri între -20000 și -20999), pe care aplicația o poate afișa utilizatorului. Excepția predefinită `NO_DATA_FOUND` apare când `SELECT ... INTO` nu găsește nicio linie.

### În proiect

Prelungirea unui împrumut este permisă doar dacă împrumutul este în curs, nu este restant, iar cartea nu are rezervări active:

```sql
CREATE OR REPLACE PROCEDURE prelungeste_imprumut (
  p_cod_inventar IN exemplare.cod_inventar%TYPE,
  p_zile         IN NUMBER DEFAULT 7
)
IS
  v_pk_imprumut imprumuturi.pk_imprumut%TYPE;
  v_scadenta    imprumuturi.data_scadenta%TYPE;
  v_pk_carte    carti.pk_carte%TYPE;
  v_rezervari   NUMBER;
BEGIN
  IF p_zile NOT BETWEEN 1 AND 30 THEN
    RAISE_APPLICATION_ERROR(-20001, 'Prelungirea trebuie să fie între 1 și 30 de zile.');
  END IF;

  SELECT i.pk_imprumut, i.data_scadenta, e.pk_carte
  INTO   v_pk_imprumut, v_scadenta, v_pk_carte
  FROM   imprumuturi i
  JOIN   exemplare e ON e.pk_exemplar = i.pk_exemplar
  WHERE  e.cod_inventar = p_cod_inventar
  AND    i.data_returnare IS NULL;

  IF v_scadenta < TRUNC(SYSDATE) THEN
    RAISE_APPLICATION_ERROR(-20002, 'Împrumutul este restant și nu mai poate fi prelungit.');
  END IF;

  SELECT COUNT(*) INTO v_rezervari
  FROM   rezervari
  WHERE  pk_carte = v_pk_carte AND stare = 'ACTIVA';

  IF v_rezervari > 0 THEN
    RAISE_APPLICATION_ERROR(-20003, 'Cartea este rezervată de alți cititori.');
  END IF;

  UPDATE imprumuturi
  SET    data_scadenta = data_scadenta + p_zile
  WHERE  pk_imprumut = v_pk_imprumut;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20004, 'Exemplarul ' || p_cod_inventar || ' nu este împrumutat.');
END prelungeste_imprumut;
/
```

```sql
EXEC prelungeste_imprumut('BIB-0019', 7)   -- reușește
EXEC prelungeste_imprumut('BIB-0001', 7)   -- eșuează: cartea Ion are o rezervare activă
EXEC prelungeste_imprumut('BIB-0002', 7)   -- eșuează: exemplarul nu este împrumutat
```

Procedura nu face `COMMIT`: decizia aparține celui care o apelează.

Fișierul: [sql/L11_plsql.sql](../sql/L11_plsql.sql), secțiunea `-- 11.2.4`.

### Rezultat

Fișierul de lucru apelează procedura din blocuri care afișează eroarea, ca scriptul să continue:

```text
BIB-0019: prelungit.
BIB-0001: ORA-20003: Cartea este rezervată de alți cititori.
BIB-0002: ORA-20004: Exemplarul BIB-0002 nu este împrumutat.
```

În SQL Developer, comanda `EXEC` care eșuează afișează eroarea împreună cu linia din procedură unde a apărut (`ORA-06512: at "BIB_6403_1.PRELUNGESTE_IMPRUMUT"`). Fișierul de lucru se încheie cu `ROLLBACK`, care anulează prelungirea.

## 11.8 Capcane frecvente

> [!WARNING]
> **Atenție**
>
> - `SELECT ... INTO` **fără niciun rezultat** produce `NO_DATA_FOUND`, iar cu mai multe rezultate `TOO_MANY_ROWS`. Tratați aceste cazuri sau garantați unicitatea prin condiție.
> - **Funcții de agregare fără** `GROUP BY` returnează întotdeauna o linie: `SELECT COUNT(*) INTO v` nu produce niciodată `NO_DATA_FOUND`.
> - `WHEN OTHERS THEN NULL` ascunde orice eroare. Nu „înghițiți” erorile pe care nu știți să le tratați.
> - **Bucle care execută o comandă SQL pentru fiecare linie**, când o singură comandă ar fi suficientă: codul devine de zeci de ori mai lent.
> - **Lipsa caracterului** `/` după un bloc sau după o funcție, într-un script rulat cu `F5`: SQL Developer nu știe unde se termină blocul.

## 11.9 Testează

1. Rulați cu `F5` fișierul [sql/L11_plsql.sql](../sql/L11_plsql.sql). Funcția și procedura se creează cu `CREATE OR REPLACE`, iar modificarea făcută de procedură se anulează la final, deci scriptul poate fi rulat din nou.
2. Rezolvați exercițiile într-un fișier propriu, de exemplu `L11_exercitii.sql`, și comparați cu [solutii/sql/L11_solutii.sql](../solutii/sql/L11_solutii.sql).
3. Testele automate:

   ```powershell
   powershell -ExecutionPolicy Bypass -File tests/ruleaza.ps1
   ```

   Testul nou, [tests/11_plsql.sql](../tests/11_plsql.sql), verifică funcția `calificativ_cititor` și toate ramurile procedurii `prelungeste_imprumut`.

## 11.10 Lucrează singur

Soluțiile sunt în [solutii/11-plsql.md](../solutii/11-plsql.md).

### Nivelul 1 – de bază

**11.1** Scrieți un bloc anonim care afișează numărul de cărți, de exemplare și de cititori activi.

**11.2** Scrieți un bloc care primește, într-o variabilă, codul de inventar al unui exemplar și afișează titlul cărții, starea exemplarului și raftul. Tratați cazul în care codul nu există.

**11.3** Scrieți un bloc care afișează, cu o buclă `FOR` pe cursor, toate cărțile unui domeniu (codul domeniului este dat într-o variabilă), numerotate: `1. Ion (1920)`.

**11.4** Scrieți funcția `nr_disponibile(p_pk_carte)`, care returnează numărul de exemplare disponibile acum ale unei cărți, și folosiți-o într-o interogare pe tabela `carti`.

**11.5** Scrieți funcția `varsta(p_data_nasterii DATE)`, care returnează vârsta în ani împliniți, și afișați cititorii cu vârsta lor.

**11.6** Creați funcția `calificativ_cititor` din exemplul ghidat și afișați numărul de cititori din fiecare calificativ.

### Nivelul 2 – intermediar

**11.7** Scrieți funcția `autori_carte(p_pk_carte)`, care returnează lista autorilor unei cărți sub forma `L. Rebreanu, G. Călinescu`, construită cu un cursor (fără `LISTAGG`).

**11.8** Scrieți funcția `penalitate_curenta(p_pk_imprumut)`, care returnează suma pe care ar trebui să o plătească cititorul dacă ar returna astăzi exemplarul: zilele de întârziere înmulțite cu penalitatea pe zi a categoriei sale (0 dacă nu este restant sau dacă împrumutul este încheiat).

**11.9** Creați procedura `prelungeste_imprumut` din exemplul ghidat și testați toate ramurile ei de eroare. Afișați mesajele cu un bloc care tratează excepțiile și folosește `SQLERRM`.

**11.10** Scrieți procedura `achita_penalitati(p_email)`, care marchează ca plătite toate penalitățile neplătite ale cititorului cu adresa dată și returnează, printr-un parametru `OUT`, suma totală achitată.

**11.11** Scrieți procedura `adauga_carte`, care primește titlul, ISBN-ul, denumirea editurii, codul domeniului și anul, și inserează cartea. Dacă editura nu există, o creează. Returnați identificatorul cărții noi printr-un parametru `OUT` (clauza `RETURNING ... INTO`).

### Nivelul 3 – avansat

**11.12** Scrieți procedura `imprumuta(p_cod_inventar, p_email_cititor, p_pk_bibliotecar)`, care înregistrează un împrumut după verificarea tuturor regulilor: exemplarul există, este utilizabil și disponibil; cititorul există și este activ; nu a atins numărul maxim de împrumuturi; nu are penalități neplătite. Scadența se calculează din categoria cititorului. Fiecare regulă încălcată produce un mesaj de eroare propriu.

**11.13** Scrieți procedura `returneaza(p_cod_inventar)`, care închide împrumutul în curs al exemplarului și, dacă este cazul, emite penalitatea corespunzătoare. Procedura afișează suma penalității sau mesajul „returnat în termen”.

**11.14** Scrieți o procedură care tipărește fișa unui cititor: datele lui, categoria, calificativul, împrumuturile în curs (cu situația fiecăruia) și penalitățile neplătite.

**11.15** Scrieți funcția `cale_domeniu(p_pk_domeniu)`, care returnează calea completă a unui domeniu (`Tehnică > Informatică > Baze de date`), urcând în ierarhie cu o buclă `WHILE`.

## 11.11 Verificați-vă înțelegerea

> [!NOTE]
> **Verificați-vă înțelegerea**
>
> 1. Care este diferența dintre o funcție și o procedură? Care dintre ele poate fi apelată într-un `SELECT`?
> 2. Ce face atributul `%TYPE` și de ce este util?
> 3. De ce procedurile din această lucrare nu fac `COMMIT`?
> 4. Ce se întâmplă cu modificările făcute de o procedură dacă aceasta se termină cu o excepție netratată?

<details>
<summary>Răspunsuri</summary>

**1.** O funcție returnează o valoare și poate fi folosită în expresii, inclusiv într-un `SELECT` (dacă nu modifică date); o procedură execută o acțiune și se apelează ca instrucțiune.

**2.** Declară o variabilă cu tipul unei coloane; dacă tipul coloanei se schimbă, codul se adaptează automat.

**3.** O procedură poate fi parte dintr-o operație mai mare (de exemplu împrumut + onorarea rezervării); doar apelantul știe când operația este completă.

**4.** Modificările făcute de instrucțiunea care a eșuat sunt anulate automat; modificările făcute anterior de procedură rămân în tranzacție, neconfirmate, iar apelantul decide (de regulă prin `ROLLBACK`). Când procedura este apelată dintr-un bloc anonim rulat de SQL Developer, eroarea netratată anulează efectele întregului bloc.

</details>

## 11.12 Ce s-a schimbat

```powershell
git diff --stat etapa-10 etapa-11
```

Etapa adaugă:
- exemplele lucrării, `sql/L11_plsql.sql`;
- soluțiile `solutii/11-plsql.md` și `solutii/sql/L11_solutii.sql`;
- testul `tests/11_plsql.sql`.

Baza de date primește funcția `calificativ_cititor` și procedura `prelungeste_imprumut`; datele de lucru nu se schimbă.
