# Soluții – Lucrarea 11. PL/SQL: blocuri, funcții și proceduri

Exercițiile sunt în [lecția 11](../docs/11-plsql.md). Interogările de mai jos sunt și în [sql/L11_solutii.sql](sql/L11_solutii.sql), rulate de testele proiectului.

**11.1**

```sql
SET SERVEROUTPUT ON
DECLARE
  v_carti     NUMBER;
  v_exemplare NUMBER;
  v_cititori  NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_carti     FROM carti;
  SELECT COUNT(*) INTO v_exemplare FROM exemplare;
  SELECT COUNT(*) INTO v_cititori  FROM cititori WHERE activ = 'D';
  DBMS_OUTPUT.PUT_LINE('Cărți: ' || v_carti || ', exemplare: ' || v_exemplare
                       || ', cititori activi: ' || v_cititori);
END;
/
```

**11.2**

```sql
DECLARE
  v_cod   exemplare.cod_inventar%TYPE := 'BIB-0014';
  v_titlu carti.titlu%TYPE;
  v_stare exemplare.stare%TYPE;
  v_raft  exemplare.raft%TYPE;
BEGIN
  SELECT c.titlu, e.stare, e.raft
  INTO   v_titlu, v_stare, v_raft
  FROM   exemplare e
  JOIN   carti c ON c.pk_carte = e.pk_carte
  WHERE  e.cod_inventar = v_cod;

  DBMS_OUTPUT.PUT_LINE(v_cod || ': „' || v_titlu || '”, stare ' || v_stare || ', raftul ' || v_raft);
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    DBMS_OUTPUT.PUT_LINE('Nu există exemplarul ' || v_cod || '.');
END;
/
```

**11.3**

```sql
DECLARE
  v_cod domenii.cod_domeniu%TYPE := 'ROM';
  v_nr  PLS_INTEGER := 0;
BEGIN
  FOR r IN (SELECT c.titlu, c.an_aparitie
            FROM   carti c
            JOIN   domenii d ON d.pk_domeniu = c.pk_domeniu
            WHERE  d.cod_domeniu = v_cod
            ORDER  BY c.titlu)
  LOOP
    v_nr := v_nr + 1;
    DBMS_OUTPUT.PUT_LINE(v_nr || '. ' || r.titlu || ' (' || r.an_aparitie || ')');
  END LOOP;

  IF v_nr = 0 THEN
    DBMS_OUTPUT.PUT_LINE('Domeniul ' || v_cod || ' nu are cărți.');
  END IF;
END;
/
```

**11.4**

```sql
CREATE OR REPLACE FUNCTION nr_disponibile (p_pk_carte IN carti.pk_carte%TYPE)
RETURN NUMBER
IS
  v_nr NUMBER;
BEGIN
  SELECT COUNT(*)
  INTO   v_nr
  FROM   exemplare e
  WHERE  e.pk_carte = p_pk_carte
  AND    e.stare NOT IN ('PIERDUT', 'CASAT', 'DETERIORAT')
  AND    NOT EXISTS (SELECT 1 FROM imprumuturi i
                     WHERE  i.pk_exemplar = e.pk_exemplar AND i.data_returnare IS NULL);
  RETURN v_nr;
END nr_disponibile;
/

SELECT titlu, nr_disponibile(pk_carte) AS disponibile FROM carti ORDER BY titlu;
```

**11.5**

```sql
CREATE OR REPLACE FUNCTION varsta (p_data_nasterii IN DATE)
RETURN NUMBER
IS
BEGIN
  RETURN TRUNC(MONTHS_BETWEEN(TRUNC(SYSDATE), p_data_nasterii) / 12);
END varsta;
/

SELECT nume, prenume, data_nasterii, varsta(data_nasterii) AS varsta
FROM   cititori
ORDER  BY varsta DESC NULLS LAST;
```

Pentru o dată `NULL`, funcția returnează `NULL` (orice operație cu `NULL` dă `NULL`).

**11.6**

```sql
SELECT calificativ_cititor(pk_cititor) AS calificativ, COUNT(*) AS nr_cititori
FROM   cititori
GROUP  BY calificativ_cititor(pk_cititor)
ORDER  BY nr_cititori DESC;
```

**11.7**

```sql
CREATE OR REPLACE FUNCTION autori_carte (p_pk_carte IN carti.pk_carte%TYPE)
RETURN VARCHAR2
IS
  v_lista VARCHAR2(1000);
BEGIN
  FOR r IN (SELECT a.prenume, a.nume
            FROM   carti_autori ca
            JOIN   autori a ON a.pk_autor = ca.pk_autor
            WHERE  ca.pk_carte = p_pk_carte
            ORDER  BY ca.ordine)
  LOOP
    IF v_lista IS NOT NULL THEN
      v_lista := v_lista || ', ';
    END IF;
    v_lista := v_lista || SUBSTR(r.prenume, 1, 1) || '. ' || r.nume;
  END LOOP;
  RETURN v_lista;
END autori_carte;
/

SELECT titlu, autori_carte(pk_carte) AS autori FROM carti ORDER BY titlu;
```

**11.8**

```sql
CREATE OR REPLACE FUNCTION penalitate_curenta (p_pk_imprumut IN imprumuturi.pk_imprumut%TYPE)
RETURN NUMBER
IS
  v_scadenta  imprumuturi.data_scadenta%TYPE;
  v_returnare imprumuturi.data_returnare%TYPE;
  v_pe_zi     categorii_cititori.penalitate_zi%TYPE;
BEGIN
  SELECT i.data_scadenta, i.data_returnare, cat.penalitate_zi
  INTO   v_scadenta, v_returnare, v_pe_zi
  FROM   imprumuturi i
  JOIN   cititori ci            ON ci.pk_cititor = i.pk_cititor
  JOIN   categorii_cititori cat ON cat.pk_categorie = ci.pk_categorie
  WHERE  i.pk_imprumut = p_pk_imprumut;

  IF v_returnare IS NOT NULL OR v_scadenta >= TRUNC(SYSDATE) THEN
    RETURN 0;
  END IF;
  RETURN (TRUNC(SYSDATE) - v_scadenta) * v_pe_zi;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RETURN NULL;
END penalitate_curenta;
/

SELECT pk_imprumut, data_scadenta, penalitate_curenta(pk_imprumut) AS de_plata
FROM   imprumuturi
WHERE  data_returnare IS NULL
ORDER  BY de_plata DESC;
```

**11.9**

```sql
BEGIN
  prelungeste_imprumut('BIB-0019', 45);           -- -20001: durată în afara intervalului
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/
BEGIN
  prelungeste_imprumut('BIB-0030');               -- -20002: împrumut restant (Dune, Rusu)
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/
BEGIN
  prelungeste_imprumut('BIB-0001');               -- -20003: Ion are o rezervare activă
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/
BEGIN
  prelungeste_imprumut('BIB-0002');               -- -20004: exemplarul nu este împrumutat
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/
ROLLBACK;
```

**11.10**

```sql
CREATE OR REPLACE PROCEDURE achita_penalitati (
  p_email IN  cititori.email%TYPE,
  p_suma  OUT NUMBER
)
IS
  v_pk_cititor cititori.pk_cititor%TYPE;
BEGIN
  SELECT pk_cititor INTO v_pk_cititor FROM cititori WHERE email = p_email;

  SELECT NVL(SUM(p.suma), 0)
  INTO   p_suma
  FROM   penalitati p
  JOIN   imprumuturi i ON i.pk_imprumut = p.pk_imprumut
  WHERE  i.pk_cititor = v_pk_cititor
  AND    p.data_plata IS NULL;

  UPDATE penalitati p
  SET    p.data_plata = TRUNC(SYSDATE)
  WHERE  p.data_plata IS NULL
  AND    p.pk_imprumut IN (SELECT pk_imprumut FROM imprumuturi WHERE pk_cititor = v_pk_cititor);
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20010, 'Nu există cititorul cu adresa ' || p_email || '.');
END achita_penalitati;
/

DECLARE
  v_suma NUMBER;
BEGIN
  achita_penalitati('alexandru.rusu@exemplu.ro', v_suma);
  DBMS_OUTPUT.PUT_LINE('S-au achitat ' || v_suma || ' lei.');
END;
/
```

**11.11**

```sql
CREATE OR REPLACE PROCEDURE adauga_carte (
  p_titlu       IN  carti.titlu%TYPE,
  p_isbn        IN  carti.isbn%TYPE,
  p_editura     IN  edituri.denumire%TYPE,
  p_cod_domeniu IN  domenii.cod_domeniu%TYPE,
  p_an          IN  carti.an_aparitie%TYPE,
  p_pk_carte    OUT carti.pk_carte%TYPE
)
IS
  v_pk_editura edituri.pk_editura%TYPE;
  v_pk_domeniu domenii.pk_domeniu%TYPE;
BEGIN
  BEGIN
    SELECT pk_editura INTO v_pk_editura FROM edituri WHERE denumire = p_editura;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      INSERT INTO edituri (denumire) VALUES (p_editura)
      RETURNING pk_editura INTO v_pk_editura;
  END;

  SELECT pk_domeniu INTO v_pk_domeniu FROM domenii WHERE cod_domeniu = p_cod_domeniu;

  INSERT INTO carti (isbn, titlu, pk_editura, pk_domeniu, an_aparitie)
  VALUES (p_isbn, p_titlu, v_pk_editura, v_pk_domeniu, p_an)
  RETURNING pk_carte INTO p_pk_carte;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20011, 'Domeniul ' || p_cod_domeniu || ' nu există.');
  WHEN DUP_VAL_ON_INDEX THEN
    RAISE_APPLICATION_ERROR(-20012, 'Există deja o carte cu ISBN-ul ' || p_isbn || '.');
END adauga_carte;
/
```

Blocul interior tratează separat căutarea editurii, astfel încât excepția `NO_DATA_FOUND` a editurii să nu fie confundată cu cea a domeniului.

**11.12**

```sql
CREATE OR REPLACE PROCEDURE imprumuta (
  p_cod_inventar   IN exemplare.cod_inventar%TYPE,
  p_email_cititor  IN cititori.email%TYPE,
  p_pk_bibliotecar IN bibliotecari.pk_bibliotecar%TYPE
)
IS
  v_pk_exemplar exemplare.pk_exemplar%TYPE;
  v_stare       exemplare.stare%TYPE;
  v_pk_cititor  cititori.pk_cititor%TYPE;
  v_activ       cititori.activ%TYPE;
  v_max         categorii_cititori.nr_max_imprumuturi%TYPE;
  v_zile        categorii_cititori.zile_imprumut%TYPE;
  v_nr          NUMBER;
BEGIN
  BEGIN
    SELECT pk_exemplar, stare INTO v_pk_exemplar, v_stare
    FROM   exemplare WHERE cod_inventar = p_cod_inventar;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20021, 'Exemplarul ' || p_cod_inventar || ' nu există.');
  END;

  IF v_stare IN ('PIERDUT', 'CASAT', 'DETERIORAT') THEN
    RAISE_APPLICATION_ERROR(-20022, 'Exemplarul nu poate fi împrumutat (stare: ' || v_stare || ').');
  END IF;

  SELECT COUNT(*) INTO v_nr
  FROM   imprumuturi WHERE pk_exemplar = v_pk_exemplar AND data_returnare IS NULL;
  IF v_nr > 0 THEN
    RAISE_APPLICATION_ERROR(-20023, 'Exemplarul este deja împrumutat.');
  END IF;

  BEGIN
    SELECT ci.pk_cititor, ci.activ, cat.nr_max_imprumuturi, cat.zile_imprumut
    INTO   v_pk_cititor, v_activ, v_max, v_zile
    FROM   cititori ci
    JOIN   categorii_cititori cat ON cat.pk_categorie = ci.pk_categorie
    WHERE  ci.email = p_email_cititor;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20024, 'Nu există cititorul cu adresa ' || p_email_cititor || '.');
  END;

  IF v_activ = 'N' THEN
    RAISE_APPLICATION_ERROR(-20025, 'Cititorul este inactiv.');
  END IF;

  SELECT COUNT(*) INTO v_nr
  FROM   imprumuturi WHERE pk_cititor = v_pk_cititor AND data_returnare IS NULL;
  IF v_nr >= v_max THEN
    RAISE_APPLICATION_ERROR(-20026, 'Cititorul a atins numărul maxim de împrumuturi (' || v_max || ').');
  END IF;

  SELECT COUNT(*) INTO v_nr
  FROM   penalitati p JOIN imprumuturi i ON i.pk_imprumut = p.pk_imprumut
  WHERE  i.pk_cititor = v_pk_cititor AND p.data_plata IS NULL;
  IF v_nr > 0 THEN
    RAISE_APPLICATION_ERROR(-20027, 'Cititorul are penalități neplătite.');
  END IF;

  INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta)
  VALUES (v_pk_exemplar, v_pk_cititor, p_pk_bibliotecar, TRUNC(SYSDATE), TRUNC(SYSDATE) + v_zile);
END imprumuta;
/
```

Test: `EXEC imprumuta('BIB-0002', 'paul.zaharia@exemplu.ro', 2)` reușește; `EXEC imprumuta('BIB-0003', ...)` eșuează (casat); `EXEC imprumuta('BIB-0001', ...)` eșuează (deja împrumutat).

Două sesiuni care împrumută simultan același exemplar pot trece amândouă de verificarea „deja împrumutat”. Soluția robustă blochează exemplarul la citire: `SELECT ... FROM exemplare WHERE cod_inventar = ... FOR UPDATE`.

**11.13**

```sql
CREATE OR REPLACE PROCEDURE returneaza (p_cod_inventar IN exemplare.cod_inventar%TYPE)
IS
  v_pk_imprumut imprumuturi.pk_imprumut%TYPE;
  v_scadenta    imprumuturi.data_scadenta%TYPE;
  v_pe_zi       categorii_cititori.penalitate_zi%TYPE;
  v_suma        NUMBER;
BEGIN
  SELECT i.pk_imprumut, i.data_scadenta, cat.penalitate_zi
  INTO   v_pk_imprumut, v_scadenta, v_pe_zi
  FROM   imprumuturi i
  JOIN   exemplare e            ON e.pk_exemplar = i.pk_exemplar
  JOIN   cititori ci            ON ci.pk_cititor = i.pk_cititor
  JOIN   categorii_cititori cat ON cat.pk_categorie = ci.pk_categorie
  WHERE  e.cod_inventar = p_cod_inventar
  AND    i.data_returnare IS NULL;

  UPDATE imprumuturi SET data_returnare = TRUNC(SYSDATE) WHERE pk_imprumut = v_pk_imprumut;

  IF TRUNC(SYSDATE) > v_scadenta THEN
    v_suma := (TRUNC(SYSDATE) - v_scadenta) * v_pe_zi;
    INSERT INTO penalitati (pk_imprumut, suma, data_emitere)
    VALUES (v_pk_imprumut, v_suma, TRUNC(SYSDATE));
    DBMS_OUTPUT.PUT_LINE('Returnat cu întârziere: penalitate ' || TO_CHAR(v_suma, 'FM9990.00') || ' lei.');
  ELSE
    DBMS_OUTPUT.PUT_LINE('Returnat în termen.');
  END IF;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20031, 'Exemplarul ' || p_cod_inventar || ' nu este împrumutat.');
END returneaza;
/
```

**11.14**

```sql
CREATE OR REPLACE PROCEDURE fisa_cititor (p_email IN cititori.email%TYPE)
IS
  v_ci   cititori%ROWTYPE;
  v_cat  categorii_cititori.denumire%TYPE;
  v_nr   PLS_INTEGER := 0;
BEGIN
  SELECT * INTO v_ci FROM cititori WHERE email = p_email;
  SELECT denumire INTO v_cat FROM categorii_cititori WHERE pk_categorie = v_ci.pk_categorie;

  DBMS_OUTPUT.PUT_LINE('FIȘA CITITORULUI');
  DBMS_OUTPUT.PUT_LINE('Nume:        ' || v_ci.nume || ' ' || v_ci.prenume);
  DBMS_OUTPUT.PUT_LINE('Categorie:   ' || v_cat || CASE v_ci.activ WHEN 'N' THEN ' (inactiv)' END);
  DBMS_OUTPUT.PUT_LINE('Înscris la:  ' || TO_CHAR(v_ci.data_inscriere, 'DD.MM.YYYY'));
  DBMS_OUTPUT.PUT_LINE('Calificativ: ' || calificativ_cititor(v_ci.pk_cititor));

  DBMS_OUTPUT.PUT_LINE('Împrumuturi în curs:');
  FOR r IN (SELECT c.titlu, i.data_scadenta
            FROM   imprumuturi i
            JOIN   exemplare e ON e.pk_exemplar = i.pk_exemplar
            JOIN   carti c     ON c.pk_carte = e.pk_carte
            WHERE  i.pk_cititor = v_ci.pk_cititor AND i.data_returnare IS NULL
            ORDER  BY i.data_scadenta)
  LOOP
    v_nr := v_nr + 1;
    DBMS_OUTPUT.PUT_LINE('  - ' || r.titlu || ', scadent la ' || TO_CHAR(r.data_scadenta, 'DD.MM.YYYY')
                         || CASE WHEN r.data_scadenta < TRUNC(SYSDATE)
                                 THEN ' (RESTANT de ' || (TRUNC(SYSDATE) - r.data_scadenta) || ' zile)' END);
  END LOOP;
  IF v_nr = 0 THEN
    DBMS_OUTPUT.PUT_LINE('  niciunul');
  END IF;

  v_nr := 0;
  DBMS_OUTPUT.PUT_LINE('Penalități neplătite:');
  FOR r IN (SELECT p.suma, p.data_emitere
            FROM   penalitati p JOIN imprumuturi i ON i.pk_imprumut = p.pk_imprumut
            WHERE  i.pk_cititor = v_ci.pk_cititor AND p.data_plata IS NULL)
  LOOP
    v_nr := v_nr + 1;
    DBMS_OUTPUT.PUT_LINE('  - ' || TO_CHAR(r.suma, 'FM9990.00') || ' lei, emisă la '
                         || TO_CHAR(r.data_emitere, 'DD.MM.YYYY'));
  END LOOP;
  IF v_nr = 0 THEN
    DBMS_OUTPUT.PUT_LINE('  niciuna');
  END IF;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    DBMS_OUTPUT.PUT_LINE('Nu există cititorul cu adresa ' || p_email || '.');
END fisa_cititor;
/
```

**11.15**

```sql
CREATE OR REPLACE FUNCTION cale_domeniu (p_pk_domeniu IN domenii.pk_domeniu%TYPE)
RETURN VARCHAR2
IS
  v_pk       domenii.pk_domeniu%TYPE := p_pk_domeniu;
  v_denumire domenii.denumire%TYPE;
  v_parinte  domenii.pk_domeniu_parinte%TYPE;
  v_cale     VARCHAR2(1000);
BEGIN
  WHILE v_pk IS NOT NULL LOOP
    SELECT denumire, pk_domeniu_parinte
    INTO   v_denumire, v_parinte
    FROM   domenii
    WHERE  pk_domeniu = v_pk;

    v_cale := v_denumire || CASE WHEN v_cale IS NOT NULL THEN ' > ' || v_cale END;
    v_pk   := v_parinte;
  END LOOP;
  RETURN v_cale;
END cale_domeniu;
/

SELECT cod_domeniu, cale_domeniu(pk_domeniu) AS cale FROM domenii ORDER BY cale;
```
