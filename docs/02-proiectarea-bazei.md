# Lucrarea 2. Proiectarea bazei de date BIBLIOTECA

> [!IMPORTANT]
> **Obiectivele lucrării**
>
> - transformați cerințele unei biblioteci într-un model entitate-asociere;
> - identificați problemele unui model prost proiectat și le corectați prin normalizare;
> - alegeți cheile primare, cheile străine și cardinalitățile relațiilor;
> - citiți și explicați schema relațională a bazei BIBLIOTECA, pe care o veți implementa în lucrarea următoare.

## 2.1 Obiectivul etapei

Pornești de la cerințele bibliotecii și ajungi la schema relațională cu douăsprezece tabele. Pe drum analizezi un model greșit, construiești modelul entitate-asociere și normalizezi o fișă de împrumut. Etapa nu adaugă cod: adaugă diagramele (`docs/img/`) pe care se sprijină scriptul de creare din Lucrarea 3.

## 2.2 Ce trebuie să știi dinainte

> [!NOTE]
> **Înainte de a începe**
>
> Recitiți capitolul 3 din curs (*Proiectarea bazei de date*), în special secțiunile despre cheile primare, relațiile mai-mulți-la-mai-mulți și formele normale. Pentru desene puteți folosi hârtia, draw.io sau modulul **Data Modeler** din SQL Developer.

Din [Lucrarea 1](01-mediul-de-lucru.md): lista celor douăsprezece tabele și conexiunea la `XEPDB1`.

## 2.3 Cerințele bibliotecii

### Teorie

Proiectarea începe cu **cerințele**: ce informații păstrează organizația și ce întrebări pune datelor. Substantivele din cerințe devin, de obicei, candidați pentru **entități** (lucruri despre care păstrăm date), iar verbele, pentru **asocieri** între ele. Rapoartele cerute arată ce trebuie să se poată calcula din date.

### În proiect

Biblioteca universității dorește o aplicație care să înlocuiască fișele de hârtie. În urma discuțiilor cu bibliotecarii au rezultat următoarele cerințe:

- Catalogul conține **cărți** (titluri), fiecare cu ISBN, titlu, editură, an de apariție, număr de pagini și limbă. O carte poate avea **mai mulți autori**, iar ordinea lor pe copertă contează.
- Cărțile sunt clasificate pe **domenii**, organizate ierarhic: *Tehnică* conține *Informatică*, care conține *Baze de date* și *Programare*.
- Biblioteca deține, pentru un titlu, unul sau mai multe **exemplare** fizice. Fiecare exemplar are cod de inventar, data achiziției, preț, raftul pe care se află și o stare: nou, bun, uzat, deteriorat, pierdut sau casat.
- **Cititorii** sunt încadrați în **categorii** (student, cadru didactic, personal, extern). Categoria stabilește câte cărți pot fi împrumutate simultan, pentru câte zile și penalitatea pe zi de întârziere.
- Un **împrumut** se referă la un exemplar, un cititor și bibliotecarul care l-a înregistrat; se păstrează data împrumutului, data scadenței și data returnării.
- Un cititor poate **rezerva** un titlu care nu are exemplare disponibile; rezervarea poate fi activă, onorată sau anulată.
- La returnarea cu întârziere se emite o **penalitate**, care se plătește ulterior.
- **Bibliotecarii** sunt organizați ierarhic: fiecare are un șef, cu excepția directorului bibliotecii.

Rapoartele cerute:
- cărțile disponibile pe raft;
- împrumuturile restante;
- cititorii cu penalități neplătite;
- cele mai citite cărți și cei mai activi cititori;
- statistici pe domenii și pe edituri.

### Rezultat

Entitățile care rezultă din cerințe: domeniu, editură, autor, carte, exemplar, categorie de cititori, cititor, bibliotecar, împrumut, rezervare, penalitate. Exercițiul 2.1 vă cere să le completați cu atribute și chei.

## 2.4 Analiza unui model inițial

### Teorie

Un model făcut în grabă ascunde **anomalii**: date care se repetă, care se contrazic sau care nu pot fi înregistrate. Cele mai frecvente semne:
- **grupurile repetitive** (coloane numerotate);
- **valorile scrise ca text liber** în loc de referințe;
- **coloanele calculate stocate**;
- **confuzia dintre un obiect și copiile lui**.

### În proiect

O primă versiune a bazei de date, realizată fără o analiză atentă, conținea patru tabele:

![Modelul inițial: elementele marcate cu roșu ascund probleme de proiectare](img/model-initial.png)

*Figura 2.1. Modelul inițial: elementele marcate cu roșu ascund probleme de proiectare*

### Rezultat

| Problemă | Explicație | Soluția |
|---|---|---|
| `pk_autor1`, `pk_autor2`, `pk_autor3` | grup repetitiv: încalcă prima formă normală; o carte cu patru autori nu poate fi înregistrată, iar căutarea „toate cărțile unui autor” trebuie să verifice trei coloane | tabela de legătură `carti_autori` |
| `domeniu` ca text | aceeași valoare scrisă diferit (`Stiinte`, `Științe`) produce inconsistențe; domeniile nu pot fi organizate ierarhic | tabela `domenii`, cu referință la domeniul părinte |
| împrumutul se face pe `pk_carte` | nu se poate ști care exemplar fizic este la cititor; o carte cu trei exemplare apare „împrumutată” la primul împrumut | tabela `exemplare`; împrumutul referă exemplarul |
| `varsta` | valoare care se schimbă în fiecare an; devine falsă fără ca cineva să o modifice | se păstrează `data_nasterii`, iar vârsta se calculează |
| `calificativ` | valoare derivată din istoricul împrumuturilor; trebuie recalculată la fiecare împrumut | se calculează printr-o interogare sau o funcție |
| `sex` | dată personală care nu servește niciunui raport cerut | se elimină (principiul minimizării datelor, GDPR) |
| `data_end` | regula de împrumut (14 zile, 30 de zile) nu este reprezentată nicăieri | tabela `categorii_cititori` |

## 2.5 Modelul entitate-asociere

### Teorie

Modelul **entitate-asociere** (EA) descrie entitățile, atributele lor și asocierile dintre ele, independent de serverul folosit. Fiecare capăt al unei asocieri are o **cardinalitate**: câte instanțe ale unei entități se pot lega de o instanță a celeilalte (1 sau mai multe, obligatoriu sau opțional). O asociere poate avea **atribute proprii**, ca datele unui împrumut.

### În proiect

Împrumutul și rezervarea sunt asocieri între cititori și exemplare, respectiv titluri, cu atribute proprii (datele):

![Modelul entitate-asociere al bibliotecii (cardinalitățile sunt notate la capetele asocierilor)](img/model-ea.png)

*Figura 2.2. Modelul entitate-asociere al bibliotecii (cardinalitățile sunt notate la capetele asocierilor)*

### Rezultat

Trei tipuri de relații care vor apărea frecvent în exercițiile de interogare:

- **unu-la-mai-mulți**: o editură publică mai multe cărți; o carte are mai multe exemplare; un cititor face mai multe împrumuturi;
- **mai-mulți-la-mai-mulți**: o carte are mai mulți autori, iar un autor scrie mai multe cărți; se implementează prin tabela de legătură `carti_autori`, a cărei cheie primară este combinația `(pk_carte, pk_autor)`;
- **relații recursive** (o tabelă care se referă la ea însăși): un domeniu are un domeniu părinte; un bibliotecar are un șef.

## 2.6 Schema relațională

### Teorie

Modelul EA se transformă în **schemă relațională** după reguli simple:
- fiecare entitate devine o tabelă, cu o cheie primară;
- o asociere 1:N devine o **cheie străină** în tabela de pe partea „mai mulți”;
- o asociere M:N devine o **tabelă de legătură**, cu cheile celor două entități.

### În proiect

Transformând entitățile în tabele și asocierile în chei străine, obținem schema celor douăsprezece tabele ale bazei BIBLIOTECA:

![Schema relațională a bazei de date BIBLIOTECA](img/schema-relationala.png)

*Figura 2.3. Schema relațională a bazei de date BIBLIOTECA*

### Rezultat

Câteva decizii de proiectare merită reținute:

- fiecare tabelă are o **cheie primară surogat** (`pk_...`), generată automat; ISBN-ul și codul de inventar sunt chei naturale, protejate prin constrângeri de unicitate;
- se rezervă un **titlu** (`rezervari.pk_carte`), dar se împrumută un **exemplar** (`imprumuturi.pk_exemplar`);
- stările **restant** și **disponibil** nu sunt păstrate în nicio coloană; ele se deduc din date:
  - un împrumut este restant dacă `data_returnare` este `NULL` și `data_scadenta` a trecut;
  - un exemplar este disponibil dacă nu are niciun împrumut nereturnat și nu este pierdut sau casat;
- regulile de împrumut sunt **date**, nu cod: dacă biblioteca schimbă durata împrumutului pentru studenți, se modifică o linie din `categorii_cititori`.

Schema se implementează în Lucrarea 3, cu scriptul din Anexa A.

## 2.7 Exemplu ghidat: normalizarea unei fișe de împrumut

### Teorie

**Normalizarea** elimină redundanța prin descompunerea tabelelor, pas cu pas:
- **1FN**: fiecare valoare este atomică (fără liste într-o celulă);
- **2FN**: în plus, nicio coloană nu depinde doar de o parte a cheii;
- **3FN**: în plus, nicio coloană nu depinde de o altă coloană care nu este cheie.

### În proiect

Vechile fișe de împrumut, transcrise într-un tabel Excel, arătau astfel:

| nr_fisa | cititor | email_cititor | categorie | zile_max | titlu | autori | editura | oras_editura | data_imprumut |
|---|---|---|---|---|---|---|---|---|---|
| 101 | Popescu Andrei | andrei.popescu@… | Student | 14 | Ion | Liviu Rebreanu | Polirom | Iași | 03.02.2025 |
| 102 | Popescu Andrei | andrei.popescu@… | Student | 14 | Database System Concepts | Silberschatz, Korth, Sudarshan | McGraw-Hill | New York | 10.02.2025 |
| 103 | Dumitrescu Ana | ana.dumitrescu@… | Cadru didactic | 30 | Ion | Liviu Rebreanu | Polirom | Iași | 12.02.2025 |

**Prima formă normală.** Coloana `autori` conține liste. Separăm autorii într-o tabelă proprie, cu câte o linie pentru fiecare pereche carte–autor.

**A doua formă normală.** Dacă identificăm o linie prin `(nr_fisa, titlu)`, datele cititorului depind doar de fișă, iar datele editurii doar de titlu: sunt **dependențe parțiale**. Separăm entitățile *Cititor*, *Carte* și *Împrumut*.

**A treia formă normală.** `zile_max` depinde de `categorie`, nu de cititor; `oras_editura` depinde de `editura`, nu de carte: sunt **dependențe tranzitive**. Separăm *Categorie* și *Editură*.

### Rezultat

Rezultatul este exact structura tabelelor `cititori`, `categorii_cititori`, `carti`, `edituri`, `autori`, `carti_autori` și `imprumuturi` din schema de mai sus.

## 2.8 Capcane frecvente

> [!WARNING]
> **Atenție**
>
> - **Coloane calculate stocate** (vârsta, numărul de exemplare disponibile, media, calificativul): se desincronizează de datele din care provin.
> - **Liste într-o coloană** (`autori = 'A, B, C'`) sau coloane numerotate (`telefon1`, `telefon2`): semnalează o relație unu-la-mai-mulți nemodelată.
> - **Cheia naturală folosită drept cheie primară**: ISBN-ul pare unic, dar cărțile vechi nu au ISBN, iar unele ediții reutilizează coduri.
> - **Confuzia dintre titlu și exemplar**, cea mai frecventă greșeală în modelarea bibliotecilor, magazinelor și depozitelor.

## 2.9 Testează

Lucrarea nu adaugă cod, deci testele automate sunt cele din etapa anterioară:

```powershell
powershell -ExecutionPolicy Bypass -File tests/ruleaza.ps1
```

Verificarea lucrării este comparația modelului vostru cu figurile 2.2 și 2.3 (exercițiul 2.9).

## 2.10 Lucrează singur

Soluțiile sunt în [solutii/02-proiectarea-bazei.md](../solutii/02-proiectarea-bazei.md).

### Nivelul 1 – de bază

**2.1** Enumerați entitățile bazei BIBLIOTECA și, pentru fiecare, trei atribute și cheia primară.

**2.2** Precizați cardinalitatea (1:1, 1:N sau M:N) pentru fiecare pereche: editură–carte; carte–autor; carte–exemplar; exemplar–împrumut; cititor–categorie; împrumut–penalitate; carte–rezervare.

**2.3** Pentru fiecare cheie străină din schemă, precizați tabela părinte, tabela copil și ce informație „din lumea reală” exprimă legătura (de exemplu: `exemplare.pk_carte` – „exemplarul este o copie a cărții”).

**2.4** Explicați de ce cheia primară a tabelei `carti_autori` este compusă din două coloane. Ce s-ar întâmpla dacă ar fi doar `pk_carte`?

**2.5** Clasificați atributele următoare drept stocate sau calculate și justificați: data nașterii, vârsta, data scadenței, numărul de zile de întârziere, prețul exemplarului, numărul de exemplare ale unei cărți, suma penalității.

### Nivelul 2 – intermediar

**2.6** O bibliotecă păstrează abonamentele la reviste într-un singur tabel: `(revista, editura, telefon_editura, nr_numar, luna, an, articole)`, unde `articole` conține titlurile articolelor separate prin virgulă. Identificați încălcările formelor normale 1, 2 și 3 și propuneți structura normalizată.

**2.7** Pentru tabelul de mai jos, dați câte un exemplu concret de anomalie de inserare, de modificare și de ștergere:

| cod_inventar | titlu | editura | oras_editura | raft |
|---|---|---|---|---|
| BIB-0001 | Ion | Polirom | Iași | R1 |
| BIB-0002 | Ion | Polirom | Iași | R1 |
| BIB-0005 | Pădurea spânzuraților | Polirom | Iași | R1 |

**2.8** Data scadenței poate fi calculată din data împrumutului și din categoria cititorului. De ce este totuși stocată în tabela `imprumuturi`? (Indiciu: ce se întâmplă cu împrumuturile vechi dacă biblioteca schimbă regulile?)

**2.9** Desenați, pe hârtie sau în draw.io, diagrama EA a bibliotecii fără să priviți figura din lucrare, apoi comparați-o cu aceasta.

**2.10** Cum ați modela faptul că o carte poate fi tradusă: titlul original, traducătorul (care este tot o persoană) și limba originală? Propuneți modificările de schemă.

### Nivelul 3 – avansat

**2.11** Biblioteca dorește să organizeze **evenimente** (lansări de carte, ateliere), fiecare cu dată, sală, un bibliotecar organizator, eventual o carte prezentată și o listă de cititori participanți. Extindeți modelul cu tabelele necesare, precizând cheile primare, cheile străine și constrângerile.

**2.12** Cititorii doresc să poată acorda **recenzii** cărților:
- o notă de la 1 la 5 și un comentariu;
- cel mult o recenzie pe carte pentru fiecare cititor;
- doar pentru cărțile pe care le-au împrumutat.

Care dintre aceste reguli pot fi impuse prin constrângeri și care nu? Cum veți impune regulile rămase?

**2.13** Folosind modulul **Data Modeler** din SQL Developer, desenați modelul logic al bazei BIBLIOTECA și generați scriptul DDL. Comparați-l cu scriptul din Anexa A (Lucrarea 3).

## 2.11 Verificați-vă înțelegerea

> [!NOTE]
> **Verificați-vă înțelegerea**
>
> 1. Care este diferența dintre o carte și un exemplar? Ce tabelă referă împrumutul și de ce?
> 2. Ce este o relație recursivă? Dați două exemple din baza BIBLIOTECA.
> 3. De ce nu păstrăm o coloană `disponibil` în tabela `exemplare`?
> 4. Ce regulă de normalizare încalcă coloanele `pk_autor1`, `pk_autor2`, `pk_autor3`?

<details>
<summary>Răspunsuri</summary>

**1.** Cartea este titlul din catalog, exemplarul este obiectul fizic; împrumutul referă exemplarul, pentru că știm exact ce obiect se află la cititor.

**2.** O relație în care o tabelă se referă la ea însăși: domeniu–domeniu părinte, bibliotecar–șef.

**3.** Starea „disponibil” se deduce din împrumuturile nereturnate; o coloană separată s-ar putea desincroniza.

**4.** Prima formă normală (grup repetitiv).

</details>

## 2.12 Ce s-a schimbat

```powershell
git diff --stat etapa-01 etapa-02
```

Etapa adaugă:
- diagramele în `docs/img/`: modelul inițial, modelul EA, schema relațională;
- lecția de față și soluțiile `solutii/02-proiectarea-bazei.md`.
