# Lucrarea 12. Triggere, pachete și proiectul final

> [!IMPORTANT]
> **Obiectivele lucrării**
>
> - implementați reguli automate cu triggere `BEFORE` și `AFTER`;
> - păstrați un jurnal al modificărilor importante;
> - alegeți corect între constrângere, trigger și procedură pentru o regulă dată;
> - organizați logica bibliotecii într-un pachet PL/SQL și o testați cap-coadă.

## 12.1 Obiectivul etapei

Faci baza de date să-și aplice singură regulile: triggere `BEFORE` care completează și validează datele, triggere `AFTER` care țin un jurnal al modificărilor, apoi organizezi operațiile bibliotecii într-un pachet PL/SQL, `pkg_biblioteca`. Corpul pachetului este proiectul final, iar aplicația desktop din proiectul pereche îl apelează. Exemplele ghidate sunt în `sql/L12_triggere.sql`.

## 12.2 Ce trebuie să știi dinainte

> [!NOTE]
> **Înainte de a începe**
>
> Lucrarea continuă direct Lucrarea 11: aveți nevoie de funcțiile și procedurile create acolo. Capitolul 16 din curs prezintă triggerele și pachetele.

Lucrarea continuă direct [Lucrarea 11](11-plsql.md): blocuri, funcții, proceduri și erori proprii. Constrângerile `CHECK` și cheile străine, cu care triggerele se compară, sunt în [Lucrarea 3](03-tabele-constrangeri.md).

## 12.3 Noțiuni esențiale

```sql
CREATE OR REPLACE TRIGGER nume_trigger
{BEFORE | AFTER} {INSERT | UPDATE [OF coloane] | DELETE} [OR ...] ON tabela
FOR EACH ROW
[WHEN (conditie)]           -- în WHEN se scrie NEW.coloana, fără două puncte
DECLARE
  ...
BEGIN
  -- :NEW.coloana = valoarea nouă (INSERT, UPDATE); se poate modifica în triggerele BEFORE
  -- :OLD.coloana = valoarea veche (UPDATE, DELETE)
  -- INSERTING, UPDATING, DELETING = ce eveniment a declanșat triggerul
END;
/
```

### Constrângere, trigger sau procedură?

| **Regulă** | **Mecanism potrivit** | **De ce** |
|---|---|---|
| prețul nu poate fi negativ | constrângere `CHECK` | privește o singură linie; este cea mai rapidă și sigură soluție |
| data plății nu poate preceda data emiterii | constrângere `CHECK` | două coloane ale aceleiași linii |
| un exemplar pierdut nu poate fi împrumutat | trigger `BEFORE INSERT` pe `imprumuturi` | citește altă tabelă (`exemplare`) |
| orice schimbare a stării unui exemplar se jurnalizează | trigger `AFTER UPDATE` | trebuie să se întâmple indiferent de aplicație |
| un cititor nu depășește numărul maxim de împrumuturi | procedură (`imprumuta`) | implică numărarea liniilor din aceeași tabelă și mai mulți pași |

> [!WARNING]
> **Atenție: Tabela în schimbare (mutating table)**
>
> Un trigger `FOR EACH ROW` pe tabela `imprumuturi` nu poate interoga tabela `imprumuturi` în timpul unei comenzi care modifică mai multe linii (`ORA-04091`). Regulile care trebuie să numere sau să compare liniile aceleiași tabele se implementează în proceduri, nu în triggere de linie.

## 12.4 Valori implicite inteligente și validare

### Teorie

Un **trigger** este un bloc PL/SQL pe care Oracle îl execută automat la o comandă DML pe o tabelă. Un trigger `BEFORE INSERT ... FOR EACH ROW` rulează pentru fiecare linie, **înainte** de scrierea ei: poate citi și modifica valorile noi (`:NEW.coloana`) și poate refuza linia cu `RAISE_APPLICATION_ERROR`. Restricțiile `NOT NULL` și `CHECK` se verifică după triggerele `BEFORE`.

### În proiect

La inserarea unui împrumut fără date, triggerul completează data împrumutului cu ziua curentă și scadența din regulile categoriei cititorului. În plus, refuză împrumutul unui exemplar inutilizabil sau către un cititor inactiv:

```sql
CREATE OR REPLACE TRIGGER trg_imprumuturi_bi
BEFORE INSERT ON imprumuturi
FOR EACH ROW
DECLARE
  v_stare  exemplare.stare%TYPE;
  v_activ  cititori.activ%TYPE;
  v_zile   categorii_cititori.zile_imprumut%TYPE;
BEGIN
  SELECT stare INTO v_stare FROM exemplare WHERE pk_exemplar = :NEW.pk_exemplar;
  IF v_stare IN ('PIERDUT', 'CASAT', 'DETERIORAT') THEN
    RAISE_APPLICATION_ERROR(-20101, 'Exemplarul nu poate fi împrumutat (stare: ' || v_stare || ').');
  END IF;

  SELECT c.activ, cat.zile_imprumut
  INTO   v_activ, v_zile
  FROM   cititori c
  JOIN   categorii_cititori cat ON cat.pk_categorie = c.pk_categorie
  WHERE  c.pk_cititor = :NEW.pk_cititor;
  IF v_activ = 'N' THEN
    RAISE_APPLICATION_ERROR(-20102, 'Cititorul este inactiv.');
  END IF;

  :NEW.data_imprumut := NVL(:NEW.data_imprumut, TRUNC(SYSDATE));
  :NEW.data_scadenta := NVL(:NEW.data_scadenta, :NEW.data_imprumut + v_zile);
END;
/
```

Deși coloanele `data_imprumut` și `data_scadenta` sunt declarate `NOT NULL`, o inserare care nu le precizează este acum acceptată: restricțiile `NOT NULL` se verifică **după** execuția triggerelor `BEFORE`, care au completat deja valorile.

```sql
INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar)
VALUES ((SELECT pk_exemplar FROM exemplare WHERE cod_inventar = 'BIB-0002'),
        (SELECT pk_cititor FROM cititori WHERE email = 'paul.zaharia@exemplu.ro'), 2);

SELECT data_imprumut, data_scadenta FROM imprumuturi WHERE pk_imprumut = (SELECT MAX(pk_imprumut) FROM imprumuturi);
ROLLBACK;
```

Fișierul: [sql/L12_triggere.sql](../sql/L12_triggere.sql), secțiunea `-- 12.2.1`.

### Rezultat

| DATA_IMPRUMUT | DATA_SCADENTA |
|---|---|
| 10.12.2026 | 24.12.2026 |

Triggerul a completat data curentă și scadența: *Zaharia Paul* este student, iar categoria *Student* are 14 zile de împrumut. Comanda `ROLLBACK` anulează inserarea.

## 12.5 Jurnalul modificărilor de stare

### Teorie

Un trigger `AFTER UPDATE OF coloana` rulează după modificarea liniei și vede atât valoarea veche (`:OLD`), cât și pe cea nouă (`:NEW`). Este locul potrivit pentru **jurnalizare** (*audit*): orice aplicație ar schimba starea unui exemplar, schimbarea rămâne înregistrată. Clauza `WHEN` limitează execuția la liniile care chiar se schimbă. Jurnalul face parte din aceeași tranzacție: la `ROLLBACK` dispare și el.

### În proiect

```sql
CREATE TABLE istoric_stare_exemplare (
  pk_istoric  NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  pk_exemplar NUMBER       NOT NULL,
  stare_veche VARCHAR2(12),
  stare_noua  VARCHAR2(12),
  utilizator  VARCHAR2(128) DEFAULT USER NOT NULL,
  moment      TIMESTAMP     DEFAULT SYSTIMESTAMP NOT NULL
);

CREATE OR REPLACE TRIGGER trg_exemplare_stare_au
AFTER UPDATE OF stare ON exemplare
FOR EACH ROW
WHEN (NEW.stare <> OLD.stare)
BEGIN
  INSERT INTO istoric_stare_exemplare (pk_exemplar, stare_veche, stare_noua)
  VALUES (:NEW.pk_exemplar, :OLD.stare, :NEW.stare);
END;
/
```

```sql
UPDATE exemplare SET stare = 'UZAT' WHERE cod_inventar IN ('BIB-0007', 'BIB-0008');
SELECT * FROM istoric_stare_exemplare;
```

Clauza `WHEN` evită jurnalizarea comenzilor care nu schimbă, de fapt, starea.

Fișierul: [sql/L12_triggere.sql](../sql/L12_triggere.sql), secțiunea `-- 12.2.2`.

### Rezultat

```text
2 rows updated.
```

| PK_ISTORIC | PK_EXEMPLAR | STARE_VECHE | STARE_NOUA | UTILIZATOR | MOMENT |
|---|---|---|---|---|---|
| 1 | 7 | BUN | UZAT | BIB_6403_1 | 10.12.2026 18:15:08 |
| 2 | 8 | BUN | UZAT | BIB_6403_1 | 10.12.2026 18:15:08 |

Fișierul de lucru dă apoi `ROLLBACK`: comanda `CREATE PACKAGE` care urmează ar confirma tranzacția. Tabela-jurnal se șterge la începutul exemplului dacă există, ca scriptul să poată fi rulat din nou.

## 12.6 Specificația pachetului bibliotecii

### Teorie

Un **pachet** (*package*) grupează funcții și proceduri înrudite. **Specificația** (`CREATE PACKAGE`) declară ce pot apela utilizatorii pachetului; **corpul** (`CREATE PACKAGE BODY`) conține implementarea și poate avea și subprograme interne, invizibile din afară. Aplicațiile depind doar de specificație, deci corpul poate fi modificat fără a le afecta. Dreptul `EXECUTE` pe pachet permite folosirea operațiilor fără drepturi directe pe tabele (exercițiul 12.14).

### În proiect

Un pachet grupează, sub o interfață unică, operațiile bibliotecii. Specificația declară ce poate folosi o aplicație; corpul conține implementarea (proiectul final):

```sql
CREATE OR REPLACE PACKAGE pkg_biblioteca AS
  -- interogări
  FUNCTION nr_disponibile (p_pk_carte IN NUMBER) RETURN NUMBER;
  FUNCTION calificativ    (p_pk_cititor IN NUMBER) RETURN VARCHAR2;
  FUNCTION poate_imprumuta(p_pk_cititor IN NUMBER) RETURN VARCHAR2;   -- 'DA' sau motivul refuzului

  -- operații
  PROCEDURE imprumuta  (p_cod_inventar IN VARCHAR2, p_email IN VARCHAR2, p_pk_bibliotecar IN NUMBER);
  PROCEDURE returneaza (p_cod_inventar IN VARCHAR2);
  PROCEDURE prelungeste(p_cod_inventar IN VARCHAR2, p_zile IN NUMBER DEFAULT 7);
  PROCEDURE rezerva    (p_pk_carte IN NUMBER, p_email IN VARCHAR2);
END pkg_biblioteca;
/
```

Fișierul: [sql/L12_triggere.sql](../sql/L12_triggere.sql), secțiunea `-- 12.2.3`.

### Rezultat

```text
Package created.
```

Specificația este validă, dar pachetul nu poate fi încă apelat: lipsește corpul. Acesta este proiectul final (exercițiile 12.10–12.12); soluția din [solutii/12-triggere-pachete.md](../solutii/12-triggere-pachete.md) îl implementează pe baza procedurilor din Lucrarea 11. După rularea soluției, scenariul de test 12.13 afișează:

```text
--- 1. Zaharia rezervă Plumb
împrumut: Ionescu, scadent 24.11, returnat -
rezervare: Zaharia – ACTIVA
disponibile: 0
--- 2. Exemplarul este returnat cu întârziere (penalitate)
împrumut: Ionescu, scadent 24.11, returnat 10.12
rezervare: Zaharia – ACTIVA
disponibile: 1
penalitate emisă: 8 lei
--- 3. Zaharia împrumută exemplarul
împrumut: Zaharia, scadent 24.12, returnat -
rezervare: Zaharia – ONORATA
disponibile: 0
--- 4. Împrumutul este prelungit cu 7 zile
împrumut: Zaharia, scadent 31.12, returnat -
--- 5. Exemplarul este returnat în termen
împrumut: Zaharia, scadent 31.12, returnat 10.12
disponibile: 1
```

(Am păstrat doar liniile care se schimbă de la un pas la altul.) Aplicația desktop din proiectul pereche, `eLibrary-Aplicatie-proiect`, folosește exact aceste operații ale pachetului.

## 12.7 Capcane frecvente

> [!WARNING]
> **Atenție**
>
> - **Triggere pentru reguli care pot fi constrângeri**: sunt mai lente și pot fi ocolite (de exemplu prin dezactivare). Folosiți `CHECK` și `FOREIGN KEY` ori de câte ori este posibil.
> - **Logică ascunsă**: un trigger care modifică alte tabele face comportamentul bazei greu de înțeles. Documentați-l și păstrați-l scurt.
> - `COMMIT` **într-un trigger** nu este permis: triggerul face parte din tranzacția comenzii care l-a declanșat.
> - **Triggere în cascadă**: un trigger care modifică o tabelă cu propriile triggere poate declanșa un lanț lung de operații sau chiar o buclă.

## 12.8 Testează

1. Rulați cu `F5` fișierul [sql/L12_triggere.sql](../sql/L12_triggere.sql). Triggerele și specificația pachetului rămân în schemă, iar modificările demonstrative se anulează; scriptul poate fi rulat din nou.
2. Rezolvați exercițiile într-un fișier propriu, de exemplu `L12_exercitii.sql`, și comparați cu [solutii/sql/L12_solutii.sql](../solutii/sql/L12_solutii.sql). Fișierul de soluții creează corpul pachetului; triggerele din exercițiile 12.3–12.9 se șterg la finalul lui, ca testele să verifice baza în starea din lecție.
3. Testele automate:

   ```powershell
   powershell -ExecutionPolicy Bypass -File tests/ruleaza.ps1
   ```

   Testul nou, [tests/12_triggere.sql](../tests/12_triggere.sql), verifică cele două triggere și operațiile pachetului, pe scenariul din exercițiul 12.13.

## 12.9 Lucrează singur

Soluțiile sunt în [solutii/12-triggere-pachete.md](../solutii/12-triggere-pachete.md).

### Nivelul 1 – de bază

**12.1** Creați triggerul `trg_imprumuturi_bi` din exemplul ghidat și verificați că refuză împrumutul exemplarului `BIB-0003` (casat) și al oricărui exemplar către cititoarea inactivă *Nistor Diana*.

**12.2** Creați jurnalul stării exemplarelor și triggerul aferent. Schimbați starea a trei exemplare și afișați jurnalul.

**12.3** Scrieți un trigger care transformă automat în majuscule codul de inventar și elimină spațiile de la capete, la inserarea și la modificarea unui exemplar.

**12.4** Adăugați tabelei `penalitati` o constrângere (nu un trigger!) care împiedică o dată a plății anterioară datei emiterii. Testați-o.

### Nivelul 2 – intermediar

**12.5** Scrieți un trigger care, la inserarea unui împrumut, marchează ca onorată rezervarea activă a aceluiași cititor pentru cartea exemplarului împrumutat, dacă există.

**12.6** Scrieți un trigger care împiedică ștergerea unui exemplar care a fost vreodată împrumutat, cu un mesaj clar. (Constrângerea de cheie străină face deja acest lucru: comparați mesajele și argumentați care variantă este preferabilă.)

**12.7** Scrieți un trigger care interzice modificarea datei de returnare a unui împrumut deja încheiat, cu excepția corectării ei în aceeași zi.

**12.8** Scrieți un trigger de audit pentru tabela `penalitati`, care păstrează, pentru orice modificare sau ștergere, valorile vechi, valorile noi, utilizatorul și momentul.

**12.9** Scrieți un trigger care împiedică înregistrarea unui împrumut cu data în viitor. De ce această regulă nu poate fi o constrângere `CHECK`?

### Nivelul 3 – avansat: proiectul final

Proiectul final reunește tot ce ați învățat. Implementați corpul pachetului `pkg_biblioteca`, a cărui specificație este dată în exemplul ghidat, refolosind funcțiile și procedurile din Lucrarea 11.

**12.10** Implementați funcțiile `nr_disponibile`, `calificativ` și `poate_imprumuta`. Funcția `poate_imprumuta` returnează `DA` sau motivul refuzului: cititor inactiv, numărul maxim de împrumuturi atins, penalități neplătite.

**12.11** Implementați procedurile `imprumuta`, `returneaza` și `prelungeste`, cu toate validările din Lucrarea 11 și cu emiterea automată a penalității la returnarea cu întârziere.

**12.12** Implementați procedura `rezerva`: o carte poate fi rezervată doar dacă nu are niciun exemplar disponibil, iar cititorul nu are deja o rezervare activă pentru ea.

**12.13** Scrieți un script de test care rulează un scenariu complet: un cititor rezervă o carte indisponibilă; exemplarul este returnat cu întârziere de alt cititor (penalitate); cititorul care a rezervat împrumută exemplarul (rezervarea devine onorată); prelungește împrumutul; îl returnează în termen. După fiecare pas, scriptul afișează starea relevantă. La final, `ROLLBACK`.

**12.14** Acordați echipei vecine doar dreptul `EXECUTE` pe pachet (fără drepturi pe tabele) și verificați că aceasta poate înregistra un împrumut în baza voastră numai prin procedurile pachetului. Explicați de ce acest model este mai sigur decât acordarea drepturilor directe pe tabele.

## 12.10 Verificați-vă înțelegerea

> [!NOTE]
> **Verificați-vă înțelegerea**
>
> 1. Când se execută un trigger `BEFORE INSERT ... FOR EACH ROW`? Ce poate modifica în linia inserată?
> 2. De ce un trigger de linie pe `imprumuturi` nu poate număra împrumuturile cititorului în timpul unui `INSERT ... SELECT`?
> 3. Ce avantaje are organizarea procedurilor într-un pachet?
> 4. De ce regula „data plății nu precede data emiterii” este o constrângere, iar „data împrumutului nu este în viitor” un trigger?

<details>
<summary>Răspunsuri</summary>

**1.** Înainte de inserarea fiecărei linii; poate modifica valorile `:NEW` (de exemplu completează sau normalizează coloane) sau poate refuza inserarea printr-o excepție.

**2.** În timpul unei comenzi care inserează mai multe linii, tabela este „în schimbare”; rezultatul numărării ar depinde de ordinea în care se inserează liniile, deci Oracle îl interzice (`ORA-04091`).

**3.** Interfață unică și documentată, ascunderea detaliilor (subprograme private), drepturi acordate o singură dată (`EXECUTE`), încărcarea întregului pachet în memorie la primul apel, variabile care persistă pe durata sesiunii.

**4.** Prima compară două coloane ale aceleiași linii și dă mereu același rezultat; a doua depinde de `SYSDATE`, care se schimbă.

</details>

## 12.11 Ce s-a schimbat

```powershell
git diff --stat etapa-11 etapa-12
```

Etapa adaugă:
- exemplele lucrării, `sql/L12_triggere.sql`;
- soluțiile `solutii/12-triggere-pachete.md`, `solutii/sql/L12_solutii.sql` (cu corpul pachetului `pkg_biblioteca`) și `solutii/sql/L12_solutii_vecin.sql` (exercițiul 12.14, în contul echipei vecine);
- testul `tests/12_triggere.sql`.

Baza de date primește triggerele `trg_imprumuturi_bi` și `trg_exemplare_stare_au`, tabela `istoric_stare_exemplare` și pachetul `pkg_biblioteca`.
