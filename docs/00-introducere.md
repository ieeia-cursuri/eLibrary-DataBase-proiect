# Despre acest îndrumar

## 0.1 Obiectivul etapei

Afli ce construim în cele 12 lucrări: baza de date **BIBLIOTECA** a unei biblioteci universitare, în Oracle Database 21c Express Edition. Afli cum este organizată o lucrare și cum folosești repository-ul de pe GitHub: cum alegi o etapă, cum o descarci și cum rulezi testele ei.

## 0.2 Ce trebuie să știi dinainte

Nimic special. Ai nevoie de un calculator cu Windows 10/11 și de un cont GitHub. Instalarea serverului Oracle și a SQL Developer este descrisă în capitolul 2 al volumului de curs și, pe scurt, în Lucrarea 1.

## 0.3 Aplicația BIBLIOTECA

### Teorie

Îndrumarul de laborator însoțește volumul de curs *Baze de date și limbajul SQL* și transformă noțiunile prezentate acolo în deprinderi practice. Volumul de curs construiește, pas cu pas, baza de date a unei facultăți. Îndrumarul lucrează pe un domeniu diferit, astfel încât fiecare noțiune să fie exersată de două ori, în contexte diferite.

Lucrările urmăresc ciclul de viață real al unei baze de date:

1. pregătirea mediului de lucru;
2. proiectarea modelului;
3. crearea structurii și încărcarea datelor;
4. interogarea datelor, din ce în ce mai complexă;
5. modificarea datelor în condiții de siguranță;
6. organizarea și securizarea obiectelor;
7. programarea regulilor bibliotecii direct în baza de date (PL/SQL).

### În proiect

**Aplicația BIBLIOTECA** gestionează cărțile, exemplarele, cititorii, împrumuturile, rezervările și penalitățile unei biblioteci universitare. Baza de date are douăsprezece tabele:

| Tabelă | Conținut |
|---|---|
| `domenii` | domeniile cărților, organizate ierarhic (Tehnică → Informatică → Baze de date) |
| `edituri` | editurile |
| `autori` | autorii |
| `carti` | titlurile din catalog |
| `carti_autori` | autorii fiecărei cărți (o carte poate avea mai mulți autori) |
| `exemplare` | exemplarele fizice ale fiecărei cărți, cu cod de inventar și stare |
| `categorii_cititori` | regulile de împrumut pe categorii: studenți, cadre didactice, personal, externi |
| `cititori` | cititorii înscriși |
| `bibliotecari` | angajații bibliotecii, cu șeful fiecăruia |
| `imprumuturi` | împrumuturile de exemplare, cu data scadenței și a returnării |
| `rezervari` | rezervările de titluri |
| `penalitati` | penalitățile pentru returnarea cu întârziere |

Schema completă este prezentată în Lucrarea 2, scriptul de creare în Anexa A (`sql/lab_Anexa_A_schema.sql`, Lucrarea 3), iar datele de lucru în Anexa B (`sql/lab_Anexa_B_date.sql`, Lucrarea 4).

### Rezultat

La finalul Lucrării 12, baza conține tabelele și datele de lucru, plus:
- vederile pentru catalog;
- indecșii și drepturile de acces;
- funcțiile și procedurile bibliotecii;
- triggerele care impun regulile de împrumut;
- pachetul `pkg_biblioteca`, care reunește operațiile bibliotecii: împrumut, returnare, prelungire, rezervare.

Aceeași bază este folosită apoi de aplicația desktop din proiectul separat [eLibrary-Aplicatie-proiect](https://github.com/ieeia-cursuri/eLibrary-Aplicatie-proiect) (C#, Windows Forms).

## 0.4 Structura unei lucrări

### Teorie

Fiecare lucrare este gândită pentru aproximativ două ore de lucru. În documentul Word (îndrumarul), are aceeași structură:

- **Obiectivele lucrării**: ce vei ști să faci la final;
- **Înainte de a începe**: ce trebuie să ai pregătit și ce capitole din volumul de curs îți sunt utile;
- **Noțiuni esențiale**: o sinteză scurtă, orientată spre practică;
- **Exemple ghidate**: probleme rezolvate pas cu pas pe baza bibliotecii, pe care le reproduci în SQL Developer;
- **Capcane frecvente**: greșelile pe care le fac cel mai des începătorii;
- **Exerciții**, pe trei niveluri de dificultate;
- **Verificați-vă înțelegerea**: întrebări scurte de autoevaluare.

| Nivel | Semnificație | Recomandare |
|---|---|---|
| Nivelul 1 – de bază | aplicarea directă a noțiunilor din lucrare | se rezolvă integral în timpul lucrării |
| Nivelul 2 – intermediar | combinarea mai multor noțiuni, inclusiv din lucrările anterioare | se rezolvă în timpul lucrării sau individual |
| Nivelul 3 – avansat | probleme deschise, apropiate de situațiile reale | pentru aprofundare și autoevaluare |

### În proiect

În acest repository, fiecare lucrare este o **lecție** în `docs/NN-*.md`, cu teoria și practica puse în paralel. Fiecare noțiune are trei părți:

- *Teorie*: noțiunea explicată;
- *În proiect*: cum apare noțiunea în baza BIBLIOTECA, cu fragmentul de cod și fișierul în care se află;
- *Rezultat*: ce vezi când rulezi.

Urmează secțiunile *Capcane frecvente*, *Testează* (comenzile exacte), *Lucrează singur* (exercițiile), *Verificați-vă înțelegerea* (răspunsurile sunt ascunse sub „Răspunsuri”) și *Ce s-a schimbat* față de etapa anterioară.

Exercițiile sunt numerotate cu numărul lucrării și numărul exercițiului (de exemplu **5.12**). **Soluțiile** (Anexa C a îndrumarului) sunt în `solutii/NN-*.md`, câte un fișier pe lucrare. Interogările din soluții sunt și în `solutii/sql/LNN_solutii.sql`, rulate automat de teste. Încearcă întotdeauna să rezolvi singur un exercițiu înainte de a consulta soluția: pentru multe probleme există mai multe soluții corecte, iar a ta poate fi la fel de bună ca cea propusă.

### Rezultat

Structura repository-ului la final:

```text
model/        îndrumarul Word primit (nu se modifică; dă stilurile documentului generat)
docs/         lecțiile, câte una pe etapă (00-introducere.md ... 13-probleme-de-sinteza.md)
sql/          scripturile: Anexa A (schema), Anexa B (datele), LNN_*.sql (exemplele lucrărilor)
docker/       crearea contului echipei, pentru serverul din Docker
solutii/      soluțiile exercițiilor (Anexa C), NN-*.md și sql/LNN_solutii.sql
tests/        testele automate (tests/ruleaza.ps1)
scripts/      generarea documentului Word; scripts/date/ generează împrumuturile din Anexa B
word/         documentul Word generat (eLibrary-DataBase-proiect.docx)
```

## 0.5 Platforma de lucru

### Teorie

Toate lucrările folosesc:
- **Oracle Database 21c Express Edition** (XE), cu baza de date conectabilă `XEPDB1`;
- mediul de dezvoltare **Oracle SQL Developer**.

Fiecare echipă (una sau două persoane) folosește un cont propriu, în care construiește și folosește baza de date a bibliotecii. Exemplele folosesc contul `bib_6403_1` (grupa 6403, echipa 1).

### În proiect

Ai două variante pentru server, iar Lucrarea 1 le descrie pe amândouă:

| Varianta | Când o folosești | Conexiunea |
|---|---|---|
| Oracle XE instalat pe Windows (ca în îndrumar) | în laborator sau dacă ai instalat serverul după volumul de curs | `localhost:1521/XEPDB1` |
| Oracle XE în Docker (`docker-compose.yml`, din Lucrarea 1) | acasă, fără instalare; serverul pornește cu o comandă și creează singur contul echipei | `localhost:1522/XEPDB1` |

Testele automate folosesc întotdeauna Docker, într-un container separat (`elib-test`), ca să nu atingă baza ta de lucru.

### Rezultat

Ce trebuie instalat:

| Program | Pentru ce |
|---|---|
| [Oracle SQL Developer](https://www.oracle.com/database/sqldeveloper/technologies/download/) | editorul SQL (se dezarhivează, nu se instalează) |
| Oracle Database 21c XE **sau** [Docker Desktop](https://www.docker.com/products/docker-desktop/) | serverul |
| [Git](https://git-scm.com/downloads) | descărcarea etapelor (opțional: se poate lucra și cu arhive zip) |

## 0.6 Cum folosești acest repository

### Teorie

Repository-ul are câte un **tag** pentru fiecare lucrare: `etapa-00`, `etapa-01`, …, `etapa-13`. Un tag este o etichetă pusă pe o versiune a proiectului. Tag-ul `etapa-NN` conține proiectul exact în starea de la sfârșitul lucrării NN. Pentru fiecare tag există un **release** pe GitHub, cu documentul Word atașat. Documentul conține capitolele lucrărilor 0…NN și soluțiile lor.

### În proiect

Descarci o etapă cu Git:

```powershell
git clone https://github.com/ieeia-cursuri/eLibrary-DataBase-proiect
cd eLibrary-DataBase-proiect
git switch --detach etapa-03          # proiectul la sfarsitul lucrarii 3
```

Fără Git: pagina [Releases](https://github.com/ieeia-cursuri/eLibrary-DataBase-proiect/releases) → etapa dorită → *Source code (zip)* și documentul Word.

Vrei să rezolvi singur o lucrare și să compari apoi cu soluția? Pornește o ramură de la etapa anterioară:

```powershell
git switch -c incercarea-mea etapa-04   # pornesti de la sfarsitul lucrarii 4
# ... rezolvi lucrarea 5 ...
git diff etapa-05 -- sql/                # compari cu solutia
```

### Rezultat

```powershell
git tag
```

```text
etapa-00
etapa-01
...
```

## 0.7 Testele automate

### Teorie

Un **test automat** este un script care verifică singur un rezultat și spune clar „trecut” sau „eșuat”. Testele acestui proiect sunt blocuri PL/SQL care verifică datele și obiectele bazei. Când o condiție nu este îndeplinită, blocul se oprește cu o eroare și afișează mesajul `ESEC: ...`. (PL/SQL este limbajul de programare al Oracle și se studiază în Lucrarea 11. Până atunci, poți citi testele ca pe o listă de condiții.)

### În proiect

Scriptul `tests/ruleaza.ps1` face următorii pași:
1. pornește în Docker un server Oracle XE gol (containerul `elib-test`), în care creează contul `bib_6403_1`;
2. rulează de **două ori** scripturile din `sql/`: schema (Anexa A), datele (Anexa B), apoi exemplele lucrărilor (`sql/LNN_*.sql`). A doua rulare verifică faptul că scripturile pot fi rulate din nou fără erori;
3. rulează soluțiile din `solutii/sql/` și testele din `tests/`;
4. oprește și șterge containerul.

Fiecare fișier este rulat cu **SQL\*Plus**, clientul Oracle în linie de comandă (`tests/sqlplus.sh`). Un fișier este considerat eșuat dacă:
- o comandă dă o eroare `ORA-`;
- SQL\*Plus nu înțelege o comandă (`SP2-`);
- un obiect PL/SQL se compilează cu erori.

Testul etapei 0, `tests/00_server.sql`, verifică doar conexiunea și drepturile contului:

```sql
verifica(SYS_CONTEXT('USERENV', 'CON_NAME') = 'XEPDB1', 'conexiunea trebuie sa fie la XEPDB1');
verifica(USER = 'BIB_6403_1', 'contul curent trebuie sa fie BIB_6403_1');
```

Pe GitHub, aceleași teste rulează automat la fiecare publicare (fișierul `.github/workflows/teste.yml`, fila *Actions* a repository-ului).

### Rezultat

```powershell
powershell -ExecutionPolicy Bypass -File tests/ruleaza.ps1
```

```text
Pornesc serverul de test (elib-test)...
Scripturile din sql/ (rularea 1 din 2):
  (inca nu exista scripturi)
Scripturile din sql/ (rularea 2 din 2):
  (inca nu exista scripturi)
Testele din tests/:
  [OK]   tests/00_server.sql
TOATE TESTELE AU TRECUT.
```

Prima rulare descarcă imaginea Oracle XE (aproximativ 2,5 GB) și durează câteva minute. Rulările următoare durează în jur de un minut.

> [!TIP]
> **Sfat: Organizați-vă munca**
>
> Creați pe calculator un folder pentru laborator și salvați fiecare lucrare într-un fișier separat (`L05_select.sql`, `L06_join.sql`…). Scrieți înaintea fiecărui exercițiu un comentariu cu numărul lui (`-- 5.12`). La final veți avea o colecție completă de exemple, foarte utilă la recapitulare. Repository-ul folosește aceleași nume: `sql/L05_select.sql` conține exemplele ghidate ale Lucrării 5.

## 0.8 Documentul Word

### Teorie

Îndrumarul în format Word (`word/eLibrary-DataBase-proiect.docx`) se **generează** din lecțiile Markdown, cu programul `pandoc`. Nu se editează de mână. Stilurile (titlurile, antetul, casetele colorate, culorile codului) sunt cele ale modelului din `model/`.

### În proiect

```powershell
powershell -ExecutionPolicy Bypass -File scripts/genereaza-word.ps1
```

Scriptul copiază modelul, îi adaugă stilurile din `scripts/stiluri-extra.xml` și rulează `pandoc` cu filtrul `scripts/word.lua`. Filtrul face:
- pagina de gardă și cuprinsul;
- casetele colorate, din casetele GitHub (`> [!NOTE]`, `> [!TIP]`, `> [!WARNING]`, `> [!IMPORTANT]`);
- blocurile de cod SQL, colorate ca în model.

### Rezultat

```text
Generat word/eLibrary-DataBase-proiect.docx (etapa-00) din 1 fisiere.
```

Cuprinsul se actualizează la deschiderea documentului: Word întreabă dacă actualizează câmpurile; răspunde *Yes*.

## 0.9 Testează

1. Pornește Docker Desktop.
2. Din folderul proiectului, rulează testele:

   ```powershell
   powershell -ExecutionPolicy Bypass -File tests/ruleaza.ps1
   ```

3. Rezultatul așteptat se termină cu `TOATE TESTELE AU TRECUT.`

## 0.10 Lucrează singur

1. Creează-ți un cont GitHub, dacă nu ai unul, și deschide pagina organizației [github.com/ieeia-cursuri](https://github.com/ieeia-cursuri).
2. Descarcă etapa `etapa-00` (cu Git sau ca zip) și rulează testele.
3. Citește tabelul cu cele douăsprezece tabele de mai sus și notează, pentru fiecare, ce informații crezi că păstrează. Vei compara notițele cu schema din Lucrarea 2.

## 0.11 Ce s-a schimbat

Etapa 0 este punctul de plecare:
- această lecție, `README.md`, `PLAN.md`;
- modelul Word (`model/`) și generatorul documentului (`scripts/`);
- rulatorul de teste (`tests/ruleaza.ps1`, `tests/ruleaza.sh`), cu primul test, `tests/00_server.sql`;
- testarea automată pe GitHub (`.github/workflows/teste.yml`).
