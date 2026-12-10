# eLibrary DB – reguli specifice proiectului

Citește întâi `../CLAUDE.md` (regulile comune) și `PLAN.md` (etapele și deciziile).

## Proiectul
- Repo: `ieeia-cursuri/eLibrary-DataBase-proiect` (public). Folder local: `D:\ieeia-cursuri\eLibrary-DataBase-proiect`.
- Conținutul vine din îndrumarul `model/eLibrary-DataBase-proiect.docx`: Despre acest îndrumar + 12 lucrări + Probleme de sinteză + anexele A (schema), B (datele), C (soluțiile).
- Tehnologii: Oracle Database 21c XE (`XEPDB1`), SQL Developer, SQL, PL/SQL. Docker: `gvenzl/oracle-xe:21-slim`, port local 1522.
- Etapa `etapa-NN` = Lucrarea N; `etapa-00` = Despre acest îndrumar; `etapa-13` = Probleme de sinteză.
- Proiectul pereche (aplicația desktop C# WinForms): `ieeia-cursuri/eLibrary-Aplicatie-proiect`.

## Abateri de la structura comună (vezi PLAN.md, deciziile 4–6)
- Codul stă în `sql/` (nu în `src/`), cu numele din îndrumar: `lab_Anexa_A_schema.sql`, `lab_Anexa_B_date.sql`, `LNN_<subiect>.sql`.
- Soluțiile: `solutii/NN-*.md` + `solutii/sql/LNN_solutii.sql`. Răspunsurile la autoevaluare: în lecție, în `<details>`.

## Comenzi
- Teste: `powershell -ExecutionPolicy Bypass -File tests/ruleaza.ps1` (sau `bash tests/ruleaza.sh`). Au nevoie de Docker pornit.
- Word: `powershell -ExecutionPolicy Bypass -File scripts/genereaza-word.ps1` → `word/eLibrary-DataBase-proiect.docx`.
- Release: `gh release create etapa-NN word/eLibrary-DataBase-proiect.docx --title "Etapa N: <titlu>" --notes-file docs/NN-<subiect>.md`.

## Convenții
- Casete GitHub; tipul exact din model îl dă titlul îngroșat de pe primul rând (vezi PLAN.md, decizia 9).
- Noțiuni: `## N.k Titlu`, apoi `### Teorie`, `### În proiect`, `### Rezultat`.
- Rezultatele afișate în lecții provin din rulări reale (SQL\*Plus în Docker).
- Comentariile SQL fără diacritice în scripturile noi; textul lecțiilor cu diacritice. Fișierele din îndrumar (anexele) rămân ca în îndrumar.
- Un test nou = fișier `tests/NN_*.sql`, bloc PL/SQL cu `verifica(conditie, mesaj)`.
- Scripturile `sql/LNN_*.sql` nu schimbă datele de lucru (DML demonstrativ → `ROLLBACK`) și pot fi rulate din nou.
- După fiecare etapă: cuprinsul din README, bifa din PLAN.md, catalogul `../_catalog/profile/README.md`.
