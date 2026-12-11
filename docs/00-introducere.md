# Despre acest îndrumar

## 0.1 Obiectivul etapei

Afli ce construim în cele 12 lucrări: baza de date **BIBLIOTECA** a unei biblioteci universitare, în Oracle Database 21c Express Edition. Afli cum este organizată o lucrare și cum folosești repository-ul de pe GitHub: cum alegi o etapă, cum o descarci și cum rulezi testele ei. Afli și cum lucrezi pe o ramură proprie, cum îți salvezi munca (pe calculator și pe GitHub) și cum o compari cu soluția.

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

Dacă folosești Git pentru prima dată, secțiunea următoare, 0.7, explică pe larg acești pași și cum îți salvezi munca.

### Rezultat

```powershell
git tag
```

```text
etapa-00
etapa-01
...
```

## 0.7 Cum lucrezi cu etapele și cum îți salvezi munca

Dacă folosești Git pentru prima dată, citește această secțiune înainte de Lucrarea 1. Ea răspunde la trei întrebări: cum ajungi la proiectul unei etape, cum scrii propriile rezolvări fără să le pierzi și cum le compari cu soluția.

### Fără Git: citești, descarci, compari

Poți urma îndrumarul și fără să scrii nicio comandă Git:

- **Lecțiile** se citesc direct pe GitHub, în folderul `docs/` al repository-ului [ieeia-cursuri/eLibrary-DataBase-proiect](https://github.com/ieeia-cursuri/eLibrary-DataBase-proiect), sau pe site-ul îndrumarului, https://ieeia-cursuri.github.io/eLibrary-DataBase-proiect/.
- **Proiectul unei etape** se descarcă din pagina **Releases** a repository-ului: alegi etapa (de exemplu `etapa-05`), apoi **Source code (zip)**. În aceeași pagină găsești și documentul Word al îndrumarului, așa cum era la acea etapă.
- **Diferențele dintre două etape** se văd în browser. De exemplu, tot ce s-a schimbat de la Lucrarea 4 la Lucrarea 5: https://github.com/ieeia-cursuri/eLibrary-DataBase-proiect/compare/etapa-04...etapa-05. Schimbă numerele din adresă pentru alte etape.
- **Pentru rulare** ai nevoie de Oracle SQL Developer și de un server Oracle XE: instalat pe Windows sau pornit în Docker Desktop cu `docker compose up -d` (secțiunea 0.5 și Lucrarea 1). Testele automate cer Docker Desktop.

Când vrei să rezolvi singur lucrările, Git devine util: îți păstrează fiecare variantă și îți arată exact prin ce diferă rezolvarea ta de soluție.

### Patru noțiuni: commit, tag, ramură, HEAD

#### Teorie

- **Commit** – o „fotografie” a tuturor fișierelor proiectului la un moment dat, cu un mesaj care spune ce s-a schimbat. Commit-urile se înșiră unul după altul și formează **istoricul**. Fiecare are un cod unic, de exemplu `c8c477d`.
- **Tag** (etichetă) – un **semn de carte fix**, pus pe un commit. `etapa-05` arată mereu același commit: proiectul de la sfârșitul Lucrării 5. Tag-urile îndrumarului nu se mută niciodată.
- **Ramură** (*branch*) – un **semn de carte care avansează**. Când faci un commit pe o ramură, ramura se mută singură pe commit-ul nou. Ramura principală a proiectului se numește `main` și conține ultima versiune.
- **HEAD** – înseamnă **„tu ești aici”**: commit-ul ale cărui fișiere le vezi acum în folder. De obicei, HEAD arată spre o ramură și, prin ea, spre ultimul ei commit.

#### În proiect

Istoricul proiectului, simplificat. Fiecare `o` este un commit:

```text
  etapa-00   etapa-03   etapa-04   etapa-05          etapa-13
     |          |          |          |                 |
     o-- ... ---o----------o----------o---- ... --------o  <- main  <- HEAD
```

Fiecare tag arată spre commit-ul de la sfârșitul unei lucrări. `main` arată spre ultimul commit. După `git clone`, HEAD arată spre `main`, deci în folder vezi ultima versiune a proiectului.

#### Rezultat

`git log --oneline --decorate` afișează istoricul, cu tag-urile și ramurile fiecărui commit. De exemplu:

```text
c8c477d (tag: etapa-04) Etapa 4: Popularea bazei de date
902b120 (tag: etapa-03) Etapa 3: Crearea tabelelor și a constrângerilor
```

### Starea „detached HEAD” și ramura proprie

#### Teorie

`git switch --detach etapa-04` (sau varianta mai veche, `git checkout etapa-04`) mută HEAD pe commit-ul etichetat `etapa-04`, iar fișierele din folder devin cele de la sfârșitul Lucrării 4. Un tag nu avansează, deci HEAD nu mai stă pe o ramură, ci direct pe un commit. Git numește această stare **detached HEAD** („HEAD desprins”):

```text
  etapa-00   etapa-03   etapa-04   etapa-05          etapa-13
     |          |          |          |                 |
     o-- ... ---o----------o----------o---- ... --------o  <- main
                           ^
                          HEAD
```

Ca să privești proiectul unei etape, starea aceasta e perfectă. Problema apare dacă scrii rezolvări și faci commit-uri în ea. Commit-urile noi (`A`, `B`) pornesc din `etapa-04`, dar **nicio ramură nu le ține minte**: doar HEAD arată spre ele.

```text
                       etapa-04
                           |
     o-- ... ---o----------o----------o---- ... --------o  <- main
                            \
                             A----B  <- HEAD  (nicio ramură nu le ține minte)
```

După `git switch main`, HEAD pleacă spre `main`, iar `A` și `B` rămân fără niciun nume. Nu le mai vezi în `git log`, iar Git le șterge singur după o vreme. Git te avertizează, dar avertismentul se trece ușor cu vederea.

#### În proiect

Soluția este să creezi o ramură proprie chiar de la început, într-un singur pas:

```powershell
git switch -c incercarea-mea etapa-04
```

`switch -c` (*create*) creează ramura `incercarea-mea` pe commit-ul `etapa-04` și te mută pe ea. Fișierele din folder sunt cele de la sfârșitul Lucrării 4, ca după `--detach`, dar acum lucrezi pe o ramură. Fiecare commit nou o face să avanseze:

```text
                       etapa-04
                           |
     o-- ... ---o----------o----------o---- ... --------o  <- main
                            \
                             A----B  <- incercarea-mea  <- HEAD
```

> [!TIP]
> **Sfat: Tag-ul e pentru privit, ramura e pentru lucrat**
>
> Ca să citești sau să rulezi proiectul unei etape, `git switch --detach etapa-NN` este suficient. Ca să scrii propriile rezolvări, pornește întotdeauna o ramură: `git switch -c incercarea-mea etapa-NN`.

#### Rezultat

`git switch --detach etapa-04` afișează doar commit-ul pe care ai ajuns:

```text
HEAD is now at c8c477d Etapa 4: Popularea bazei de date
```

`git checkout etapa-04` ajunge în aceeași stare, dar afișează și un mesaj lung (Git 2.51), în care Git însuși recomandă `git switch -c`:

```text
Note: switching to 'etapa-04'.

You are in 'detached HEAD' state. You can look around, make experimental
changes and commit them, and you can discard any commits you make in this
state without impacting any branches by switching back to a branch.

If you want to create a new branch to retain commits you create, you may
do so (now or later) by using -c with the switch command. Example:

  git switch -c <new-branch-name>
...
HEAD is now at c8c477d Etapa 4: Popularea bazei de date
```

Avertismentul care apare dacă ai făcut totuși un commit în starea *detached HEAD* și pleci spre `main`:

```text
Warning: you are leaving 1 commit behind, not connected to
any of your branches:

  c832b5d Incercarea mea

If you want to keep it by creating a new branch, this may be a good time
to do so with:

 git branch <new-branch-name> c832b5d
```

Dacă vezi acest mesaj, munca nu e încă pierdută: rulează imediat comanda propusă, cu un nume de ramură (`git branch salvare c832b5d`, cu codul din mesajul tău). Iar cu ramura creată de la început:

```text
PS> git switch -c incercarea-mea etapa-04
Switched to a new branch 'incercarea-mea'
```

### Cum îți salvezi munca: trei niveluri

#### Teorie

Munca ta poate fi salvată în trei locuri, fiecare mai sigur decât cel dinainte:

| Nivel | Ce faci | Unde ajunge munca | Te apără de |
|---|---|---|---|
| 1. Fișierul | **Ctrl+S** în SQL Developer sau în editor | pe disc | închiderea editorului |
| 2. Istoricul local | `git add` + `git commit` | în istoricul Git din folderul proiectului | o modificare greșită: te întorci la orice commit |
| 3. Copia online | `git push` | pe GitHub, în contul tău | pierderea sau schimbarea calculatorului |

#### În proiect

**Nivelul 2: commit-ul.** Trei comenzi, pe ramura ta:

```powershell
git status
git add .
git commit -m "Lucrarea 5: primele exemple si exercitiile 5.1-5.3"
```

- `git status` arată ce s-a schimbat de la ultimul commit: fișierele modificate și fișierele noi (*untracked*, pe care Git nu le urmărește încă).
- `git add .` pregătește toate schimbările din folderul curent (punctul) pentru commit.
- `git commit -m "..."` face „fotografia”, cu un mesaj scurt despre ce ai lucrat.

În exemplul de mai jos, pornit de la `etapa-04`, ai reprodus primele exemple ghidate ale Lucrării 5 în `sql/L05_select.sql` și ai rezolvat exercițiile 5.1–5.3 în `solutii/sql/L05_solutii.sql`. Sunt aceleași nume ca în repository, ca să le poți compara direct cu soluția.

> [!TIP]
> **Sfat: Commit-uri dese, ca niște puncte de salvare**
>
> De fiecare dată când ceva merge (o interogare dă rezultatul corect, un exercițiu e gata), fă un commit. Dacă după aceea strici ceva, te întorci la ultimul punct bun.

**Nivelul 3: copia online.** Repository-ul îndrumarului este complet: toate etapele sunt deja publicate. De aceea, după `git clone` ai pe calculator **tot îndrumarul**: istoricul, toate etapele și toate tag-urile. Nu mai ai nevoie de repository-ul îndrumarului ca să lucrezi. Pentru o copie de siguranță online, îți faci **propriul repository** pe GitHub și lucrezi în el complet independent. Poate fi **public** sau **privat**; privat înseamnă că rezolvările tale nu sunt vizibile pentru alții.

1. Pe GitHub (un cont gratuit e suficient): **New repository** (butonul **+** din dreapta sus) → un nume, de exemplu `elibrary-db` → **Public** sau **Private** → **nu** bifa *Add a README*: repository-ul trebuie să fie gol → **Create repository**.
2. În folderul proiectului de pe calculator:

```powershell
git remote set-url origin https://github.com/numele-tau/elibrary-db.git
git push -u origin --all
git push origin --tags
```

`numele-tau` este numele contului tău de GitHub, iar `elibrary-db` numele ales pentru repository.

- `git remote set-url origin ...` schimbă adresa lui `origin` (adresa de la care ai clonat): până acum era repository-ul îndrumarului, de acum este repository-ul tău.
- `git push -u origin --all` trimite toate ramurile (`main` și ramurile tale, de exemplu `incercarea-mea`). `-u` (*upstream*) ține minte legătura dintre fiecare ramură și copia ei online; după aceea, un simplu `git push` e suficient.
- `git push origin --tags` trimite tag-urile, adică etapele (`etapa-00` … `etapa-13`). Astfel, și repository-ul tău online are toate etapele, pentru comparații.

La primul push, Git îți cere să te autentifici pe GitHub, într-o fereastră a browserului.

**Rutina zilnică**, după ce ai lucrat:

```powershell
git add .
git commit -m "ce am lucrat azi"
git push
```

> [!NOTE]
> **Observație: Copia online este doar o copie de siguranță**
>
> Poți lucra și fără ea: după `git clone`, totul există deja pe calculatorul tău (etapele, soluțiile, istoricul). Copia online te apără doar de pierderea sau schimbarea calculatorului.

#### Rezultat

`git status` după ce ai creat cele două fișiere:

```text
On branch incercarea-mea
Untracked files:
  (use "git add <file>..." to include in what will be committed)
	solutii/sql/L05_solutii.sql
	sql/L05_select.sql

nothing added to commit but untracked files present (use "git add" to track)
```

Commit-ul:

```text
[incercarea-mea e79d69a] Lucrarea 5: primele exemple si exercitiile 5.1-5.3
 2 files changed, 34 insertions(+)
 create mode 100644 solutii/sql/L05_solutii.sql
 create mode 100644 sql/L05_select.sql
```

La primul `git push -u origin --all`, Git confirmă legătura pentru fiecare ramură:

```text
branch 'incercarea-mea' set up to track 'origin/incercarea-mea'.
branch 'main' set up to track 'origin/main'.
```

Iar `git push origin --tags` trimite cele 14 etape:

```text
 * [new tag]         etapa-00 -> etapa-00
 * [new tag]         etapa-01 -> etapa-01
...
 * [new tag]         etapa-13 -> etapa-13
```

> [!TIP]
> **Sfat: Dacă profesorul publică o corectură**
>
> Repository-ul tău nu mai este legat de cel al îndrumarului. Ca să primești o corectură, adaugă adresa îndrumarului cu numele `curs` și adu noutățile:
>
> ```powershell
> git remote add curs https://github.com/ieeia-cursuri/eLibrary-DataBase-proiect.git
> git fetch curs --tags
> ```
>
> Prima comandă se dă o singură dată. Corecturile ajung în `curs/main`: le vezi cu `git log --oneline main..curs/main`, iar `git switch main`, apoi `git merge curs/main` le aduc în ramura ta `main`.

### Compară-ți rezolvarea cu soluția

#### În proiect

Ai pornit de la `etapa-04` și ai rezolvat singur Lucrarea 5. Soluția este tag-ul `etapa-05`: exemplele ghidate în `sql/L05_select.sql`, soluțiile exercițiilor în `solutii/05-interogari-o-tabela.md` (cu explicații) și în `solutii/sql/L05_solutii.sql`.

```powershell
git diff --stat etapa-05 -- sql/ solutii/sql/
git diff etapa-05 -- solutii/sql/L05_solutii.sql
```

- `git diff etapa-05` arată, rând cu rând, prin ce diferă fișierele tale de soluția Lucrării 5. Rândurile cu `-` sunt în soluție și lipsesc la tine; rândurile cu `+` sunt la tine și nu sunt în soluție. Ieșirea lungă se parcurge cu săgețile; ieși cu tasta `q`.
- Diferă și lecțiile, testele și documentul Word, pentru că ele vin odată cu etapa. Ca să vezi doar scripturile, pune după `--` folderele sau fișierele care te interesează. `--stat` afișează doar lista fișierelor și numărul de rânduri diferite.

Ca să te muți între versiuni, schimbi ramura:

```powershell
git switch main
git switch incercarea-mea
```

`git switch main` aduce în folder ultima versiune a îndrumarului, iar `git switch incercarea-mea` te întoarce la munca ta. Fă întâi commit: cu modificări nesalvate în Git, schimbarea ramurii se oprește cu eroarea `Your local changes to the following files would be overwritten by checkout`.

#### Rezultat

`git diff --stat etapa-05 -- sql/ solutii/sql/`, după ce ai rezolvat doar începutul lucrării:

```text
 solutii/sql/L05_solutii.sql | 101 +-------------------------------------------
 sql/L05_select.sql          |  28 ------------
 2 files changed, 1 insertion(+), 128 deletions(-)
```

Începutul lui `git diff etapa-05 -- solutii/sql/L05_solutii.sql`:

```text
@@ -7,106 +7,7 @@
 SELECT denumire, oras FROM edituri ORDER BY denumire;
 
 -- 5.2
-SELECT titlu, an_aparitie FROM carti WHERE limba = 'engleză' ORDER BY titlu;
+SELECT titlu, an_aparitie FROM carti WHERE limba = 'engleză';
 
 -- 5.3
 SELECT titlu, an_aparitie FROM carti WHERE an_aparitie BETWEEN 1900 AND 1950 ORDER BY an_aparitie;
-
--- 5.4
-SELECT nume, prenume FROM autori WHERE tara = 'România' ORDER BY nume, prenume;
```

Exercițiile 5.1 și 5.3 sunt identice cu soluția. La 5.2, soluția ordonează titlurile (`ORDER BY titlu`), iar rezolvarea ta nu. Rândurile cu `-` de la 5.4 încolo sunt exercițiile pe care nu le-ai rezolvat încă. Nu uita: o rezolvare diferită poate fi la fel de corectă; verific-o rulând-o în SQL Developer.

### Varianta fără linie de comandă

Aceiași pași se pot face și cu butoane:

- **GitHub Desktop** (https://desktop.github.com): *Clone repository*, *Current branch → New branch*, *Commit to incercarea-mea*, apoi *Push origin*. Adresa lui `origin` se schimbă și din *Repository → Repository settings → Remote*, cu adresa repository-ului tău.
- **Panoul Source Control din VS Code** (iconița cu ramificații din bara din stânga), dacă deschizi folderul proiectului în VS Code: lista fișierelor modificate, butonul **+** (echivalentul lui `git add`), câmpul pentru mesaj și butonul **Commit**, apoi **Sync Changes** (trimite commit-urile noi în repository-ul tău, ca `git push`). Pentru o ramură nouă, încă netrimisă, butonul se numește **Publish Branch**. Numele ramurii apare în colțul din stânga jos; un clic pe el te lasă să creezi o ramură sau să schimbi ramura.

> [!NOTE]
> **Observație: Unde rulezi comenzile git**
>
> Pe Windows, comenzile `git` din această secțiune merg la fel în PowerShell și în **Git Bash**, terminalul instalat odată cu Git (clic dreapta în folder → *Open Git Bash here*). Restul comenzilor din îndrumar sunt scrise pentru PowerShell.

## 0.8 Testele automate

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

## 0.9 Documentul Word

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

## 0.10 Testează

1. Pornește Docker Desktop.
2. Din folderul proiectului, rulează testele:

   ```powershell
   powershell -ExecutionPolicy Bypass -File tests/ruleaza.ps1
   ```

3. Rezultatul așteptat se termină cu `TOATE TESTELE AU TRECUT.`

## 0.11 Lucrează singur

1. Creează-ți un cont GitHub, dacă nu ai unul, și deschide pagina organizației [github.com/ieeia-cursuri](https://github.com/ieeia-cursuri).
2. Descarcă etapa `etapa-00` (cu Git sau ca zip) și rulează testele.
3. Citește tabelul cu cele douăsprezece tabele de mai sus și notează, pentru fiecare, ce informații crezi că păstrează. Vei compara notițele cu schema din Lucrarea 2.

## 0.12 Ce s-a schimbat

Etapa 0 este punctul de plecare:
- această lecție, `README.md`, `PLAN.md`;
- modelul Word (`model/`) și generatorul documentului (`scripts/`);
- rulatorul de teste (`tests/ruleaza.ps1`, `tests/ruleaza.sh`), cu primul test, `tests/00_server.sql`;
- testarea automată pe GitHub (`.github/workflows/teste.yml`).
