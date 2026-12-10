# Soluții – Lucrarea 1. Mediul de lucru: conectarea la baza de date

Exercițiile sunt în [lecția 1](../docs/01-mediul-de-lucru.md). Interogările de mai jos sunt și în [sql/L01_solutii.sql](sql/L01_solutii.sql), rulate de testele proiectului.

**1.1** Interogarea din secțiunea 1.5 trebuie să afișeze contul echipei în coloana `CONT` și `XEPDB1` în coloana `BAZA_DE_DATE`.

**1.2**

```sql
SELECT USER                          AS cont,
       TO_CHAR(SYSDATE, 'DD.MM.YYYY') AS data_curenta,
       TO_CHAR(SYSDATE, 'HH24:MI:SS') AS ora_curenta
FROM   dual;
```

**1.3**

```sql
SELECT 17 / 4             AS impartire,
       MOD(17, 4)         AS rest,
       POWER(2, 10)       AS doi_la_zece,
       ROUND(SQRT(2), 4)  AS radical_din_2
FROM   dual;
```

**1.4**

```sql
SELECT 'Bine ați venit, ' || USER || '!' AS mesaj FROM dual;
```

**1.5** Cu `Ctrl + Enter` se execută doar comanda pe care se află cursorul, iar rezultatul apare în grila *Query Result*. Cu `F5` se execută toate comenzile din foaie, iar rezultatele apar ca text în *Script Output*.

**1.6** Fișierul se salvează cu extensia `.sql`; la redeschidere, SQL Developer întreabă cu ce conexiune se asociază foaia de lucru.

**1.7** Formatul sesiunii schimbă doar **afișarea** datei, nu valoarea stocată. Formatul `YYYY-MM-DD` are avantajul că ordinea alfabetică a textelor coincide cu ordinea cronologică (anul, apoi luna, apoi ziua), ceea ce nu este adevărat pentru `DD.MM.YYYY`.

**1.8**

```text
sqlplus bib_6403_1@localhost:1521/XEPDB1
```

```sql
SHOW USER
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') FROM dual;
```

**1.9** `CREATE SESSION` – conectarea la baza de date; `CREATE TABLE` – crearea tabelelor proprii; `CREATE VIEW` – crearea vederilor; `CREATE SEQUENCE` – crearea secvențelor; `CREATE PROCEDURE` – crearea procedurilor, funcțiilor și pachetelor; `CREATE TRIGGER` – crearea triggerelor; `CREATE SYNONYM` – crearea sinonimelor; `CREATE MATERIALIZED VIEW` – crearea vederilor materializate; `SELECT ANY DICTIONARY` (prin rolul `SELECT_CATALOG_ROLE`, dacă a fost acordat) – citirea vederilor de sistem.

**1.10**

```sql
CREATE TABLE test_l1 (x NUMBER);
INSERT INTO test_l1 VALUES (1);
INSERT INTO test_l1 VALUES (2);
SELECT * FROM test_l1;
DROP TABLE test_l1;

SELECT object_name, original_name, droptime FROM user_recyclebin;
FLASHBACK TABLE test_l1 TO BEFORE DROP;
SELECT * FROM test_l1;          -- datele au fost recuperate

DROP TABLE test_l1 PURGE;       -- ștergere definitivă
```

**1.11**

```sql
SELECT tablespace_name,
       bytes                     AS octeti_folositi,
       max_bytes / 1024 / 1024   AS cota_mb
FROM   user_ts_quotas;
```

O valoare `max_bytes = -1` înseamnă cotă nelimitată.

**1.12** Fiecare foaie de lucru *unshared* deschide o sesiune proprie, cu un `SID` diferit. Cele două sesiuni sunt independente: au tranzacții separate și pot chiar să se blocheze reciproc (Lucrarea 9).

**1.13** Intrarea din `tnsnames.ora` (din folderul `network\admin` al instalării Oracle):

```text
BIB_LAB =
  (DESCRIPTION =
    (ADDRESS = (PROTOCOL = TCP)(HOST = localhost)(PORT = 1521))
    (CONNECT_DATA = (SERVICE_NAME = XEPDB1))
  )
```

În SQL Developer se alege *Connection Type* = **TNS** și aliasul `BIB_LAB`. Avantajul: dacă serverul își schimbă adresa sau portul, se modifică un singur fișier, nu toate conexiunile și aplicațiile.

**1.14** Pe calculatorul colegului: listener-ul trebuie să asculte pe interfața de rețea, nu doar pe `localhost` (fișierul `listener.ora`, parametrul `HOST`), iar firewall-ul Windows trebuie să permită conexiunile TCP de intrare pe portul 1521. Conexiunea se definește cu adresa IP a colegului în câmpul *Hostname*.

**1.15** *Data Dictionary Reports → Database Administration → Sessions → Sessions* afișează sesiunile, iar *About Your Database → National Language Support Parameters* afișează parametrii NLS.
