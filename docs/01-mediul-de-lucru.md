# Lucrarea 1. Mediul de lucru: conectarea la baza de date

> [!IMPORTANT]
> **Obiectivele lucrării**
>
> - verificați că serverul Oracle XE funcționează și cunoașteți componentele lui;
> - vă conectați la baza conectabilă `XEPDB1` din SQL Developer și din SQL\*Plus;
> - executați comenzi și scripturi, interpretați rezultatele și mesajele de eroare;
> - aflați, interogând dicționarul de date, cine sunteți, unde sunteți conectați și ce drepturi aveți.

## 1.1 Obiectivul etapei

Pregătești mediul de lucru pentru toate lucrările: serverul Oracle Database 21c XE și clientul SQL Developer. Te conectezi cu contul echipei la baza conectabilă `XEPDB1`, rulezi primele comenzi și afli din dicționarul de date ce drepturi are contul. Etapa adaugă și varianta Docker a serverului (`docker-compose.yml`), pentru lucrul acasă.

## 1.2 Ce trebuie să știi dinainte

> [!NOTE]
> **Înainte de a începe**
>
> - serverul Oracle Database 21c XE instalat (volumul de curs, capitolul 2), **sau** Docker Desktop (secțiunea 1.4), **sau** acces la un server partajat;
> - SQL Developer dezarhivat și pornit;
> - contul echipei, creat de administratorul bazei de date (secțiunea 1.3). În acest îndrumar folosim, ca exemplu, contul `bib_6403_1` (grupa 6403, echipa 1).

Despre organizarea lucrărilor și a repository-ului: [lecția 0](00-introducere.md).

## 1.3 Componentele serverului și contul echipei

### Teorie

Când lucrați cu SQL Developer, aveți de-a face cu trei componente:

| Componentă | Rol | Unde o găsiți |
|---|---|---|
| **Instanța** bazei de date | procesele și memoria serverului, care execută comenzile | serviciul Windows `OracleServiceXE` |
| **Listener-ul** | primește conexiunile pe portul 1521 și le trimite instanței | serviciul `OracleOraDB21Home1TNSListener` |
| **Clientul** | programul în care scrieți comenzile | SQL Developer, SQL\*Plus, o aplicație C# |

O conexiune este descrisă de patru elemente:
- **gazda**: calculatorul serverului (`localhost` sau o adresă IP);
- **portul**: 1521;
- **serviciul**: `XEPDB1`;
- **contul**: utilizator și parolă.

Dacă oricare dintre ele este greșit, conexiunea eșuează, iar mesajul de eroare vă spune, de regulă, care anume.

Oracle XE 21c este un server **multitenant**:
- containerul rădăcină (`CDB$ROOT`, la care duce SID-ul `xe`) găzduiește una sau mai multe **baze conectabile** (*pluggable databases*);
- XE vine cu o singură bază conectabilă, `XEPDB1`;
- conturile echipelor și tabelele bibliotecii stau în `XEPDB1`.

![Drumul unei comenzi: de la SQL Developer, prin listener, la baza conectabilă XEPDB1](img/drumul-comenzii.png)

*Figura 1.1. Drumul unei comenzi: de la SQL Developer, prin listener, la baza conectabilă XEPDB1*

### În proiect

> [!NOTE]
> **Pentru administrator: Crearea conturilor pentru echipe**
>
> Conturile se creează de administrator, conectat ca `SYSTEM` la serviciul `XEPDB1`. Scriptul de mai jos creează contul unei echipe; se repetă pentru fiecare echipă.
>
> ```sql
> CREATE USER bib_6403_1 IDENTIFIED BY "Bib6403_1"
>   DEFAULT TABLESPACE users QUOTA 200M ON users;
>
> GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE,
>       CREATE PROCEDURE, CREATE TRIGGER, CREATE SYNONYM, CREATE MATERIALIZED VIEW
>   TO bib_6403_1;
> GRANT SELECT_CATALOG_ROLE TO bib_6403_1;   -- planuri de execuție, v$session
> ```
>
> Un cont care are încă sesiuni deschise nu poate fi șters. Sesiunile se identifică în vederea `v$session` și se închid forțat de administrator:
>
> ```sql
> SELECT sid, serial#, username, program, logon_time FROM v$session WHERE username = 'BIB_6403_1';
> ALTER SYSTEM KILL SESSION '123,4567' IMMEDIATE;   -- valorile sid,serial# din interogarea de mai sus
> DROP USER bib_6403_1 CASCADE;
> ```

Același script este în proiect, în [docker/cont-echipa.sql](../docker/cont-echipa.sql). Serverul din Docker îl rulează singur la prima pornire (secțiunea 1.4).

### Rezultat

Pe un server instalat pe Windows, deschideți consola *Services* (`Win + R`, `services.msc`). Verificați că serviciile `OracleServiceXE` și `OracleOraDB21Home1TNSListener` au starea *Running*. Apoi, într-o fereastră `cmd`, rulați:

```text
lsnrctl status
```

În lista *Services Summary* trebuie să apară serviciul `xepdb1`. Dacă lipsește, fie baza de date încă pornește (așteptați un minut), fie serviciul `OracleServiceXE` este oprit.

## 1.4 Serverul în Docker (varianta pentru acasă)

### Teorie

**Docker** rulează programe în **containere**: medii izolate, pornite dintr-o **imagine** care conține deja programul instalat și configurat. Imaginea `gvenzl/oracle-xe:21-slim` conține Oracle Database 21c XE, cu aceeași bază conectabilă `XEPDB1` ca serverul instalat pe Windows. Datele bazei stau într-un **volum** Docker, care se păstrează când containerul este oprit sau recreat.

Fișierul `docker-compose.yml` descrie containerul: imaginea, portul publicat, volumele și scripturile rulate la prima pornire. Comanda `docker compose up -d` îl pornește.

### În proiect

[docker-compose.yml](../docker-compose.yml):

```yaml
services:
  db:
    image: gvenzl/oracle-xe:21-slim
    container_name: elib-db
    environment:
      ORACLE_PASSWORD: ${ORACLE_PASSWORD:-oracle}   # parola lui SYS si SYSTEM (doar pentru laborator)
    ports:
      # 1522 pe calculator: portul 1521 este de obicei ocupat de Oracle XE instalat local
      - "127.0.0.1:${DB_PORT:-1522}:1521"
    volumes:
      - elib-data:/opt/oracle/oradata
      - ./sql:/sql:ro
      - ./docker:/docker:ro
      - ./docker/initdb:/container-entrypoint-initdb.d:ro
```

Câteva decizii:
- **Portul.** Containerul ascultă tot pe 1521, dar pe calculator este publicat pe **1522**. Dacă aveți și Oracle XE instalat, listener-ul lui ocupă deja portul 1521.
- **Doar local.** `127.0.0.1:` face serverul accesibil doar de pe calculatorul vostru, nu din rețea.
- **Prima pornire.** La prima pornire (volum gol), scriptul [docker/initdb/01-biblioteca.sh](../docker/initdb/01-biblioteca.sh) creează contul echipei cu `docker/cont-echipa.sql`. Din lucrările 3 și 4 încolo, rulează și schema (Anexa A) și datele de lucru (Anexa B), dacă fișierele lor există deja în `sql/`.

Comenzile:

```powershell
docker compose up -d          # porneste serverul (prima data descarca imaginea, ~2,5 GB)
docker compose ps             # starea: (healthy) = gata de lucru
docker compose logs -f db     # mesajele serverului (Ctrl+C pentru iesire)
docker compose stop           # opreste serverul; datele raman
docker compose down -v        # sterge serverul SI datele; la urmatorul "up" se creeaza din nou
```

### Rezultat

```powershell
docker compose ps
```

```text
NAME      IMAGE                      COMMAND                  SERVICE   CREATED          STATUS                    PORTS
elib-db   gvenzl/oracle-xe:21-slim   "container-entrypoin…"   db        15 minutes ago   Up 15 minutes (healthy)   127.0.0.1:1522->1521/tcp
```

Starea `(healthy)` apare după aproximativ 30 de secunde. În jurnal (`docker compose logs db`), ultimul mesaj al primei porniri este `DATABASE IS READY TO USE!`.

## 1.5 Conexiunea din SQL Developer

### Teorie

SQL Developer păstrează **conexiuni**: gazda, portul, serviciul și contul, salvate sub un nume. O conexiune deschisă are o **foaie de lucru** (*worksheet*) în care scrieți comenzi. Există două moduri de execuție:

| Comanda | Ce execută | Unde apare rezultatul |
|---|---|---|
| `Ctrl + Enter` | comanda pe care se află cursorul | grila *Query Result* |
| `F5` (*Run Script*) | toate comenzile din foaie | ca text, în *Script Output* |

### În proiect

În panoul **Connections** apăsați **+** și completați:

| Câmp | Valoare |
|---|---|
| Name | `bib_xepdb1` |
| Username / Password | contul și parola echipei (`bib_6403_1` / `Bib6403_1`) |
| Connection Type | Basic |
| Hostname / Port | `localhost` / `1521` (serverul instalat) sau `1522` (serverul din Docker) sau adresa serverului din laborator |
| **Service name** | `XEPDB1` |

Apăsați **Test** (trebuie să apară *Status: Success*), apoi **Save** și **Connect**.

Explorați zonele principale ale aplicației:
- panoul **Connections**: deschideți nodul conexiunii; deocamdată nodul *Tables* este gol;
- butonul **SQL History** (`F8`): istoricul comenzilor executate;
- **Format** (`Ctrl + F7`): aranjează automat codul;
- **Tools → Preferences → Database → NLS**: setați *Date Format* la `DD.MM.YYYY` (formatul folosit în rezultatele din îndrumar);
- **File → Save**: salvați foaia de lucru ca fișier `L01_mediu.sql`.

### Rezultat

Primele comenzi, din [sql/L01_mediu.sql](../sql/L01_mediu.sql). Executați-le cu `Ctrl + Enter`:

```sql
SELECT USER AS cont,
       SYS_CONTEXT('USERENV', 'CON_NAME') AS baza_de_date,
       SYS_CONTEXT('USERENV', 'SID')      AS sesiune,
       SYSDATE                            AS data_curenta
FROM   dual;
```

| CONT | BAZA_DE_DATE | SESIUNE | DATA_CURENTA |
|---|---|---|---|
| BIB_6403_1 | XEPDB1 | 21 | 10.12.2026 |

Coloana `BAZA_DE_DATE` trebuie să afișeze `XEPDB1`. Numărul sesiunii și data diferă la voi. Tabela `dual` este o tabelă specială, cu o singură linie, folosită când dorim să evaluăm expresii care nu depind de nicio tabelă.

Rulați acum aceleași comenzi cu `F5`. Rezultatul apare ca text, în *Script Output*. Regula practică: `Ctrl + Enter` pentru a vedea rezultatul unei interogări într-o grilă, `F5` pentru a rula un script cu mai multe comenzi.

## 1.6 Conectarea din SQL\*Plus

### Teorie

**SQL\*Plus** este clientul în linie de comandă, instalat odată cu serverul. Este util pentru scripturile automate și atunci când nu aveți interfață grafică. Șirul de conectare **EZConnect** are forma `utilizator@gazda:port/serviciu`.

### În proiect

Cu serverul instalat pe Windows:

```text
sqlplus bib_6403_1@localhost:1521/XEPDB1
```

Cu serverul din Docker, SQL\*Plus este deja în container:

```powershell
docker exec -it elib-db sqlplus bib_6403_1/Bib6403_1@//localhost/XEPDB1
```

Testele automate ale proiectului folosesc tot SQL\*Plus din container ([tests/sqlplus.sh](../tests/sqlplus.sh)).

### Rezultat

După conectare, rulați `SHOW USER` și `SELECT SYSDATE FROM dual;`. Ieșiți cu `EXIT`.

```text
Connected to:
Oracle Database 21c Express Edition Release 21.0.0.0.0 - Production
Version 21.3.0.0.0

SQL> SHOW USER
USER is "BIB_6403_1"
```

## 1.7 Ce știe baza de date despre voi: dicționarul de date

### Teorie

**Dicționarul de date** este o colecție de tabele și vederi întreținute de server, care descriu tot ce există în baza de date: conturi, tabele, coloane, constrângeri, drepturi. Vederile cu prefixul `USER_` descriu obiectele contului curent (`user_tables`, `user_users`, `user_ts_quotas`), iar `session_privs` listează drepturile active în sesiune.

### În proiect

Din [sql/L01_mediu.sql](../sql/L01_mediu.sql):

```sql
SELECT username, account_status, default_tablespace, created FROM user_users;
SELECT * FROM session_privs ORDER BY privilege;     -- drepturile active în sesiune
SELECT tablespace_name, max_bytes / 1024 / 1024 AS cota_mb FROM user_ts_quotas;
SELECT COUNT(*) AS nr_tabele FROM user_tables;
```

### Rezultat

| USERNAME | ACCOUNT_STATUS | DEFAULT_TABLESPACE | CREATED |
|---|---|---|---|
| BIB_6403_1 | OPEN | USERS | 10.12.2026 |

| PRIVILEGE |
|---|
| CREATE MATERIALIZED VIEW |
| CREATE PROCEDURE |
| CREATE SEQUENCE |
| CREATE SESSION |
| CREATE SYNONYM |
| CREATE TABLE |
| CREATE TRIGGER |
| CREATE VIEW |

| TABLESPACE_NAME | COTA_MB |
|---|---|
| USERS | 200 |

| NR_TABELE |
|---|
| 0 |

Contul are exact drepturile acordate de administrator, o cotă de 200 MB pe tablespace-ul `USERS` și încă nicio tabelă.

## 1.8 Capcane frecvente

> [!WARNING]
> **Atenție**
>
> - **SID în loc de Service name.** Conexiunea cu SID = `xe` vă duce în containerul rădăcină, unde contul echipei nu există: eroarea este `ORA-01017: invalid username/password`.
> - **Parola este sensibilă la majuscule.** `Bib6403_1` și `bib6403_1` sunt parole diferite.
> - **Firewall.** Conectarea la serverul altui calculator eșuează cu *The Network Adapter could not establish the connection* dacă portul 1521 este blocat.
> - **Rezultatul lipsește.** Dacă rulați cu `F5` o interogare, rezultatul nu apare în grilă, ci în *Script Output*.
> - **Portul greșit pentru Docker.** Serverul din Docker este pe portul **1522**. Pe 1521 răspunde (sau nu) serverul instalat pe Windows, care nu are contul creat de Docker.

## 1.9 Testează

1. Pornește serverul (Windows: serviciile Oracle; Docker: `docker compose up -d`, apoi așteaptă `(healthy)` în `docker compose ps`).
2. Creează conexiunea `bib_xepdb1` și rulează cu `F5` scriptul `sql/L01_mediu.sql`.
3. Testele automate (Docker pornit):

   ```powershell
   powershell -ExecutionPolicy Bypass -File tests/ruleaza.ps1
   ```

   ```text
   Fisierul docker-compose.yml:
     [OK]   docker-compose.yml este valid
   Scripturile din sql/ (rularea 1 din 2):
     [OK]   sql/L01_mediu.sql
   Scripturile din sql/ (rularea 2 din 2):
     [OK]   sql/L01_mediu.sql
   Solutiile din solutii/sql/:
     [OK]   solutii/sql/L01_solutii.sql
   Testele din tests/:
     [OK]   tests/00_server.sql
     [OK]   tests/01_mediu.sql
   TOATE TESTELE AU TRECUT.
   ```

## 1.10 Lucrează singur

Soluțiile sunt în [solutii/01-mediul-de-lucru.md](../solutii/01-mediul-de-lucru.md).

### Nivelul 1 – de bază

**1.1** Creați conexiunea `bib_xepdb1` și verificați cu interogarea din secțiunea 1.5 că sunteți conectați la `XEPDB1`, cu contul echipei.

**1.2** Afișați, într-o singură interogare pe tabela `dual`, numele contului, data curentă și ora curentă, aceasta din urmă în formatul `HH24:MI:SS`.

**1.3** Folosiți tabela `dual` ca un calculator: afișați rezultatul expresiilor `17 / 4`, `MOD(17, 4)`, `POWER(2, 10)` și `ROUND(SQRT(2), 4)`, fiecare cu un alias sugestiv.

**1.4** Concatenați, cu operatorul `||`, textul `Bine ați venit, ` cu numele contului curent și cu un semn de exclamare.

**1.5** Rulați exercițiile 1.2–1.4 o dată cu `Ctrl + Enter` și o dată cu `F5`. Notați, într-un comentariu, unde apare rezultatul în fiecare caz.

**1.6** Salvați foaia de lucru ca `L01_mediu.sql`, închideți-o și redeschideți-o din **File → Open**.

### Nivelul 2 – intermediar

**1.7** Schimbați formatul datei din **Tools → Preferences → Database → NLS** în `DD.MM.YYYY`, apoi în `YYYY-MM-DD`, și rulați după fiecare schimbare `SELECT SYSDATE FROM dual`. Ce observați? Care format este mai potrivit pentru sortarea datelor ca text?

**1.8** Conectați-vă la baza de date din SQL\*Plus, cu șirul de conectare EZConnect, și afișați contul curent și numele bazei conectabile.

**1.9** Afișați lista drepturilor din sesiunea curentă (`session_privs`). Pentru fiecare drept, scrieți un comentariu de un rând despre ce vă permite să faceți.

**1.10** Creați o tabelă de test cu o singură coloană numerică, inserați două valori, afișați-le, apoi ștergeți tabela. Verificați în `user_recyclebin` că tabela a ajuns în coșul de reciclare și recuperați-o cu `FLASHBACK TABLE`.

**1.11** Aflați, din dicționarul de date, cota de spațiu alocată contului (`user_ts_quotas`) și câți octeți ați folosit deja.

**1.12** Deschideți o a doua foaie de lucru independentă (`Ctrl + Shift + N`, *unshared*). Afișați numărul sesiunii (`SID`) în ambele foi. De ce diferă?

### Nivelul 3 – avansat

**1.13** Definiți în fișierul `tnsnames.ora` al calculatorului vostru un alias `BIB_LAB` pentru serviciul `XEPDB1` și creați în SQL Developer o conexiune de tip **TNS** care îl folosește. Ce avantaj are un alias față de scrierea adresei în fiecare conexiune?

**1.14** Conectați-vă la serverul colegului de lângă voi, folosind adresa IP a calculatorului acestuia (`ipconfig`). Ce trebuie configurat pe calculatorul lui pentru ca legătura să funcționeze?

**1.15** Explorați rapoartele predefinite din SQL Developer (**View → Reports → Data Dictionary Reports**). Găsiți raportul care afișează sesiunile deschise și pe cel care afișează parametrii NLS ai sesiunii.

## 1.11 Verificați-vă înțelegerea

> [!NOTE]
> **Verificați-vă înțelegerea**
>
> 1. Ce rol are listener-ul? Ce se întâmplă cu sesiunile deja deschise dacă listener-ul este oprit?
> 2. Care este diferența dintre o conexiune prin SID și una prin *Service name*?
> 3. De ce nu lucrăm direct cu contul `SYSTEM`?
> 4. În ce situație folosiți `F5` în locul combinației `Ctrl + Enter`?

<details>
<summary>Răspunsuri</summary>

**1.** Listener-ul primește cererile de conectare și le predă instanței. Dacă este oprit, sesiunile deja deschise continuă să funcționeze, dar nu se mai pot deschide sesiuni noi.

**2.** SID-ul identifică o instanță, iar numele serviciului identifică o bază de date (inclusiv o bază conectabilă). Conexiunea prin SID = `xe` ajunge în containerul rădăcină, cea prin serviciul `XEPDB1` în baza conectabilă.

**3.** Contul `SYSTEM` are drepturi asupra întregului server; o greșeală făcută cu el poate afecta toate schemele.

**4.** Când rulăm un script cu mai multe comenzi sau blocuri PL/SQL.

</details>

## 1.12 Ce s-a schimbat

```powershell
git diff --stat etapa-00 etapa-01
```

Etapa adaugă:
- serverul din Docker: `docker-compose.yml`, `docker/cont-echipa.sql`, `docker/initdb/01-biblioteca.sh`;
- primul script, `sql/L01_mediu.sql`;
- soluțiile: `solutii/01-mediul-de-lucru.md` și `solutii/sql/L01_solutii.sql`;
- testul `tests/01_mediu.sql`.
