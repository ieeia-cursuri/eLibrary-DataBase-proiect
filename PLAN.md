# Planul proiectului eLibrary DB (Baze de date și SQL – aplicația BIBLIOTECA)

Sursa conținutului: îndrumarul `model/eLibrary-DataBase-proiect.docx` (Ediția 2026): Despre acest îndrumar + 12 lucrări + Probleme de sinteză + anexele A (schema), B (datele de lucru), C (soluțiile).
Etapa `etapa-NN` corespunde Lucrării N. `etapa-00` este „Despre acest îndrumar”, iar `etapa-13` sunt „Problemele de sinteză”.

## Etapele

- [x] `etapa-00` – Despre acest îndrumar: scheletul repo-ului, generatorul Word, rulatorul de teste
- [x] `etapa-01` – Mediul de lucru: Oracle XE (instalat sau în Docker), SQL Developer, SQL\*Plus
- [x] `etapa-02` – Proiectarea bazei de date BIBLIOTECA
- [x] `etapa-03` – Crearea tabelelor și a constrângerilor: `sql/lab_Anexa_A_schema.sql`
- [x] `etapa-04` – Popularea bazei de date: `sql/lab_Anexa_B_date.sql`
- [x] `etapa-05` – Interogări pe o singură tabelă
- [x] `etapa-06` – Joncțiuni
- [x] `etapa-07` – Gruparea datelor și rapoarte statistice
- [x] `etapa-08` – Subinterogări, expresii WITH și funcții analitice
- [x] `etapa-09` – Modificarea datelor și tranzacții
- [x] `etapa-10` – Vederi, indecși și drepturi de acces
- [x] `etapa-11` – PL/SQL: blocuri, funcții și proceduri
- [x] `etapa-12` – Triggere, pachete și proiectul final
- [x] `etapa-13` – Probleme de sinteză

## Decizii (2026-12-10)

1. **Numele repo-ului:** `ieeia-cursuri/eLibrary-DataBase-proiect`, ca folderul local în care titularul a pus modelul. Proiectul pereche, aplicația desktop, este `ieeia-cursuri/eLibrary-Aplicatie-proiect`.
2. **Serverul:** îndrumarul folosește Oracle XE 21c instalat pe Windows (port 1521). Proiectul adaugă varianta Docker cu imaginea `gvenzl/oracle-xe:21-slim` (aceeași versiune, 21c XE, cu `XEPDB1`), fără instalare. Portul publicat implicit este **1522**, ca să nu intre în conflict cu un Oracle XE instalat local (listener-ul acestuia ocupă 1521). Imaginea recomandă `gvenzl/oracle-free` (23ai), dar păstrăm 21c XE, ca rezultatele să coincidă cu îndrumarul.
3. **Contul echipei** este cel din îndrumar: `bib_6403_1` / `Bib6403_1`, cu drepturile din caseta „Pentru administrator” (Lucrarea 1). Parola rămâne în repo, doar pentru laboratorul local.
4. **Structura codului ca în îndrumar:** `sql/` în rădăcină, cu numele de fișiere din îndrumar (`lab_Anexa_B_date.sql`, `L05_select.sql`...), **nu** sub `src/`. Este o abatere de la regula comună: studentul își compară fișierele 1:1 cu ale îndrumarului.
5. **Lecțiile** păstrează conținutul îndrumarului, rearanjat după structura comună: obiectiv, ce trebuie să știi, noțiuni cu Teorie / În proiect / Rezultat, capcane, Testează, Lucrează singur (exercițiile, pe niveluri), Verificați-vă înțelegerea (răspunsurile din Anexa C, în `<details>`), Ce s-a schimbat.
6. **Soluțiile (Anexa C)** sunt în `solutii/NN-*.md`, în același tag cu lucrarea. Interogările din soluții sunt și în `solutii/sql/LNN_solutii.sql`, rulate de teste, ca să fie verificate pe datele de lucru. În Word, soluțiile apar ca anexă.
7. **Ritmul:** toate etapele se fac cap-coadă: commit, tag, push și release la fiecare etapă, fără oprire pentru confirmare. Titularul verifică la final.
8. **Word:** pandoc cu `--reference-doc` = o copie a modelului, completată cu stilurile din `scripts/stiluri-extra.xml`, plus filtrul Lua `scripts/word.lua` (pagina de gardă a modelului, cuprinsul, casetele colorate, codul SQL colorat ca în model). Fără Python.
9. **Casetele din lecții** folosesc sintaxa GitHub. Tipul casetei din model îl dă titlul îngroșat de pe primul rând: `[!IMPORTANT]` = Obiectivele lucrării, `[!NOTE]` = Observație (sau **Înainte de a începe**, **Pentru administrator**), `[!TIP]` = Sfat (sau **Bune practici**), `[!WARNING]` = Atenție.
10. **Testele** sunt blocuri PL/SQL cu o procedură locală `verifica(conditie, mesaj)`, rulate cu SQL\*Plus în containerul separat `elib-test` (fără port, fără volum). Ordinea: Anexa A, Anexa B, `sql/LNN_*.sql` — de două ori —, apoi `solutii/sql/` și `tests/`. Un fișier eșuează la orice `ORA-`, `SP2-` sau obiect compilat cu erori.
11. **SQL\*Plus și comentariile:** în SQL Developer, `...); -- 1` este corect, dar SQL\*Plus nu recunoaște `;` urmat de comentariu pe același rând. Fișierele din îndrumar rămân neschimbate; rulatorul (`tests/sqlplus.sh`) și scriptul de inițializare Docker elimină comentariul de la final de rând înainte de rulare.
12. **Scripturile lucrărilor (`sql/LNN_*.sql`)** lasă datele de lucru neschimbate: modificările demonstrative se încheie cu `ROLLBACK`, obiectele de experiment se șterg. Obiectele care fac parte din baza finală (vederi, indecși, funcții, proceduri, triggere, pachetul) se creează cu `CREATE OR REPLACE` sau după ștergerea celor existente, ca scriptul să poată fi rulat din nou.
13. **Echipa vecină (Lucrarea 10):** exemplele cu drepturi de acces au nevoie de al doilea cont, `bib_6403_2` / `Bib6403_2` (`docker/cont-vecin.sql`), creat la prima pornire a containerului și în containerul de test. Fișierele `*_vecin.sql` rulează în acest cont (`tests/sqlplus.sh`) și vin după fișierul echipei în ordinea alfabetică. Erorile intenționate din scripturile lucrărilor și din soluții sunt prinse într-un bloc PL/SQL, ca scriptul să ruleze până la capăt.
14. **Soluțiile cu DDL (Lucrările 9–12):** în `solutii/sql/LNN_solutii.sql`, înaintea fiecărei comenzi `CREATE`/`DROP`/`ALTER` se anulează modificările de probă (`ROLLBACK`), pentru că DDL-ul ar confirma tranzacția; `COMMIT`-urile din soluții devin `ROLLBACK`. Triggerele din exercițiile 12.3–12.9 se șterg la finalul fișierului de soluții, ca testele să verifice baza în starea din lecție; corpul pachetului `pkg_biblioteca` (proiectul final) rămâne.
15. **Site-ul cursului (GitHub Pages, 11.12.2026, la cererea titularului):** lecțiile și soluțiile se publică și ca site, la `https://ieeia-cursuri.github.io/eLibrary-DataBase-proiect/`, cu **MkDocs + tema Material**, la fel ca în celelalte cursuri IEEIA (pilotul: `eStudent-DataBase-curs`, decizia 17). Fișierele: `mkdocs.yml`, `scripts/site_hooks.py` (același în toate cursurile), `scripts/site.css`, `scripts/site-requirements.txt` (versiunea fixată) și `.github/workflows/site.yml`. Lecțiile **nu se scriu altfel pentru site**: la construire, casetele GitHub devin casete MkDocs (cu numele din Word), `<details>` devine casetă pliabilă, legăturile spre fișierele din afara `docs/` duc la GitHub (`main`), iar sub titlul fiecărei lecții `NN-*.md` apar butoanele etapei (zip-ul tag-ului, release-ul cu Word-ul, fișierele tag-ului, `compare` cu etapa anterioară, soluțiile). Site-ul arată starea de pe `main` și se reconstruiește la fiecare push pe `main` cu `mkdocs build --strict`: o legătură sau o ancoră greșită oprește publicarea. Python e necesar doar acolo (sau local, opțional); studenții nu instalează nimic. Tag-urile publicate nu se schimbă.

## Corecturi și completări față de îndrumarul original

- **Datele de lucru (Anexa B):** fișierul `lab_Anexa_B_date.sql` distribuit cu îndrumarul nu a fost disponibil. Partea tipărită în Anexa B (domenii, edituri, autori, cărți, exemplare, categorii, cititori, bibliotecari, rezervări, primele împrumuturi) este copiată exact. Cele 188 de împrumuturi și 34 de penalități au fost **reconstruite** cu `scripts/date/genereaza-imprumuturi.mjs` (determinist), astfel încât rezultatele afișate în lucrări și în Anexa C să fie reproduse.
- **Soluția 4.12 (Anexa C):** `INSERT ALL` cu două ramuri pe tabela `domenii` eșuează cu `ORA-00001`, pentru că valoarea de identitate se generează o singură dată pentru fiecare linie a subinterogării. Soluția explică eroarea și dă varianta corectă cu `INSERT ... SELECT ... UNION ALL` (găsită de testele care rulează soluțiile).
- **Exemplul 5.2.5:** cu datele reconstruite, luna martie 2026 are 15 împrumuturi (pk 106–120), nu 12 cum arăta tabelul din îndrumar. Lecția afișează rezultatul real; la fel se procedează în toate lecțiile pentru rezultatele care depind de împrumuturile reconstruite.
- **Soluția 6.21 (Anexa C):** în îndrumar, aliasul `rol` apare doar în prima ramură a unei reuniuni cu trei ramuri, iar Oracle 21c respinge `ORDER BY ... rol` cu `ORA-00904`. Soluția are aliasul în fiecare ramură și explică eroarea.
- **Exemplul 10.2.3:** îndrumarul anticipa că, pe 18 cititori, optimizatorul alege citirea completă a tabelei; la rularea noastră planul folosește indexul (`INDEX RANGE SCAN`). Lecția arată planul real și explică ambele variante.
- **Soluția 10.14 (Anexa C)** conține doar condiția `WHERE`; în `solutii/sql/L10_solutii.sql` apare interogarea completă.
- **Soluția 12.8 (Anexa C):** triggerul de audit folosea `CASE WHEN UPDATING ...` direct în comanda `INSERT`; predicatul `UPDATING` există doar în PL/SQL, iar triggerul se compila cu `ORA-00920`. Soluția calculează operația într-o variabilă.
- **Exemplul 9.2.4:** eroarea raportată este pe `FK_REZERVARI_CITITOR` (cititorul are și rezervări), nu pe `FK_IMPRUMUTURI_CITITOR` ca în îndrumar.
- **Lecția 0** (actualizare pe `main`, 11.12.2026, la cererea titularului): secțiunea nouă **0.7 „Cum lucrezi cu etapele și cum îți salvezi munca”** – Git pentru începători: îndrumarul fără Git (Releases, `compare`), commit/tag/ramură/HEAD, starea *detached HEAD* și `git switch -c incercarea-mea etapa-04`, salvarea pe trei niveluri (repository propriu: `git remote set-url origin`, `push --all`, `push --tags`; corecturile prin remote-ul `curs`; fork-ul din prima variantă a fost scos tot pe 11.12.2026), compararea cu soluția (`git diff etapa-05 -- sql/ solutii/sql/`), GitHub Desktop și VS Code. Secțiunile următoare s-au renumerotat (0.8–0.12). Ieșirile provin din rulări reale, într-o copie temporară a repo-ului. Tag-urile publicate nu se schimbă: `etapa-00`…`etapa-13` au lecția fără această secțiune.
