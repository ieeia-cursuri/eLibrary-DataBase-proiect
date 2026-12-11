# Baze de date și SQL – aplicația BIBLIOTECA

**Îndrumar de laborator în 12 lucrări, cu exerciții și soluții.**
Baza de date a unei biblioteci universitare (cărți, exemplare, cititori, împrumuturi, rezervări, penalități), construită pas cu pas în **Oracle Database 21c XE**, cu SQL și PL/SQL.

Fiecare lucrare are o etapă, adică un tag `etapa-NN`. Un tag conține proiectul exact în starea de la sfârșitul lucrării. Pentru fiecare etapă găsești:

- **lecția**, cu teoria și partea practică puse în paralel (`docs/NN-*.md`);
- **scripturile**: schema și datele de lucru (anexele A și B), exemplele lucrării (`sql/LNN_*.sql`);
- **soluțiile exercițiilor** (`solutii/NN-*.md`, interogările și în `solutii/sql/`);
- **testele** automate ale etapei;
- **documentul Word** al îndrumarului, atașat release-ului.

Aplicația desktop care folosește această bază de date: [eLibrary-Aplicatie-proiect](https://github.com/ieeia-cursuri/eLibrary-Aplicatie-proiect).
Toate cursurile: [github.com/ieeia-cursuri](https://github.com/ieeia-cursuri)

📖 **Citește cursul online:** [ieeia-cursuri.github.io/eLibrary-DataBase-proiect](https://ieeia-cursuri.github.io/eLibrary-DataBase-proiect/) (lecțiile și soluțiile, cu căutare).

## Cuprinsul etapelor

| Etapa | Lucrarea | Lecția | Stare |
|----|----|----|----|
| `etapa-00` | Despre acest îndrumar | [00-introducere](docs/00-introducere.md) | publicată |
| `etapa-01` | Mediul de lucru: conectarea la baza de date | [01-mediul-de-lucru](docs/01-mediul-de-lucru.md) | publicată |
| `etapa-02` | Proiectarea bazei de date BIBLIOTECA | [02-proiectarea-bazei](docs/02-proiectarea-bazei.md) | publicată |
| `etapa-03` | Crearea tabelelor și a constrângerilor | [03-tabele-constrangeri](docs/03-tabele-constrangeri.md) | publicată |
| `etapa-04` | Popularea bazei de date | [04-popularea-bazei](docs/04-popularea-bazei.md) | publicată |
| `etapa-05` | Interogări pe o singură tabelă | [05-interogari-o-tabela](docs/05-interogari-o-tabela.md) | publicată |
| `etapa-06` | Joncțiuni: interogări pe mai multe tabele | [06-jonctiuni](docs/06-jonctiuni.md) | publicată |
| `etapa-07` | Gruparea datelor și rapoarte statistice | [07-grupare-rapoarte](docs/07-grupare-rapoarte.md) | publicată |
| `etapa-08` | Subinterogări, expresii WITH și funcții analitice | [08-subinterogari-analitice](docs/08-subinterogari-analitice.md) | publicată |
| `etapa-09` | Modificarea datelor și tranzacții | [09-modificari-tranzactii](docs/09-modificari-tranzactii.md) | publicată |
| `etapa-10` | Vederi, indecși și drepturi de acces | [10-vederi-indecsi-drepturi](docs/10-vederi-indecsi-drepturi.md) | publicată |
| `etapa-11` | PL/SQL: blocuri, funcții și proceduri | [11-plsql](docs/11-plsql.md) | publicată |
| `etapa-12` | Triggere, pachete și proiectul final | [12-triggere-pachete](docs/12-triggere-pachete.md) | publicată |
| `etapa-13` | Probleme de sinteză | [13-probleme-sinteza](docs/13-probleme-sinteza.md) | publicată |

## Ce trebuie instalat

| Program | Pentru ce | Când |
|----|----|----|
| [Oracle SQL Developer](https://www.oracle.com/database/sqldeveloper/technologies/download/) | editorul SQL | Lucrarea 1 |
| Oracle Database 21c XE **sau** [Docker Desktop](https://www.docker.com/products/docker-desktop/) | serverul (Docker este necesar și pentru testele automate) | Lucrarea 1 |
| [Git](https://git-scm.com/downloads) | descărcarea etapelor | opțional |
| [pandoc](https://pandoc.org/installing.html) | doar pentru a regenera documentul Word | opțional |

## Cum folosești o etapă

```powershell
git clone https://github.com/ieeia-cursuri/eLibrary-DataBase-proiect
cd eLibrary-DataBase-proiect
git switch --detach etapa-00          # proiectul la sfarsitul etapei alese
```

Fără Git: pagina [Releases](https://github.com/ieeia-cursuri/eLibrary-DataBase-proiect/releases) → etapa dorită → *Source code (zip)* și documentul Word.

Vrei să rezolvi singur lucrarea următoare și să compari apoi cu soluția?

```powershell
git switch -c incercarea-mea etapa-00   # pornesti de la etapa 0
git diff etapa-01                       # la final, compari cu solutia
```

## Testele

Au nevoie de Docker pornit. Pornesc un server Oracle XE separat (containerul `elib-test`), construiesc baza din `sql/` de două ori, rulează soluțiile și testele, apoi șterg containerul:

```powershell
powershell -ExecutionPolicy Bypass -File tests/ruleaza.ps1
```

Pe Linux/macOS: `bash tests/ruleaza.sh`. Prima rulare descarcă imaginea `gvenzl/oracle-xe:21-slim` (aproximativ 2,5 GB).

## Documentul Word

```powershell
powershell -ExecutionPolicy Bypass -File scripts/genereaza-word.ps1
```

Rezultatul este `word/eLibrary-DataBase-proiect.docx`, cu stilurile modelului din `model/`. Nu se editează de mână.

## Site-ul cursului

Lecțiile și soluțiile se pot citi și ca site: **[ieeia-cursuri.github.io/eLibrary-DataBase-proiect](https://ieeia-cursuri.github.io/eLibrary-DataBase-proiect/)**. Site-ul are meniu cu lucrările, căutare și, sub titlul fiecărei lecții, butoanele etapei: codul (zip), documentul Word, fișierele de pe GitHub, diferențele față de etapa anterioară și soluțiile. Arată conținutul ultimei etape (`main`); codul unei etape anume îl iei de la tag-ul ei.

Site-ul se reconstruiește automat la fiecare push pe `main` (`.github/workflows/site.yml`), cu [MkDocs](https://www.mkdocs.org/) și tema Material, din aceleași fișiere `docs/*.md` și `solutii/` ca documentul Word. Ca să-l vezi local înainte de publicare (opțional, cere Python 3):

```powershell
pip install -r scripts/site-requirements.txt
mkdocs serve        # apoi deschizi http://127.0.0.1:8000/eLibrary-DataBase-proiect/
```

## Probleme frecvente

| Simptom | Cauza și rezolvarea |
|----|----|
| `Nu pot porni containerul de test` | Docker Desktop nu este pornit. Pornește-l și așteaptă până apare *Engine running*. |
| testele se opresc la `docker compose up` după un timp lung | prima rulare descarcă imaginea Oracle (2,5 GB); rulează din nou după descărcare |
