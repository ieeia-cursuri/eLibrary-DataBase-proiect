# Soluții – Lucrarea 12. Triggere, pachete și proiectul final

Exercițiile sunt în [lecția 12](../docs/12-triggere-pachete.md). Interogările de mai jos sunt și în [sql/L12_solutii.sql](sql/L12_solutii.sql), rulate de testele proiectului.

**12.1** Triggerul este cel din exemplul ghidat. Testele:

```sql
INSERT INTO imprumuturi (pk_exemplar, pk_cititor)
VALUES ((SELECT pk_exemplar FROM exemplare WHERE cod_inventar = 'BIB-0003'), 1);
-- ORA-20101: Exemplarul nu poate fi împrumutat (stare: CASAT).

INSERT INTO imprumuturi (pk_exemplar, pk_cititor)
VALUES ((SELECT pk_exemplar FROM exemplare WHERE cod_inventar = 'BIB-0002'),
        (SELECT pk_cititor FROM cititori WHERE nume = 'Nistor' AND prenume = 'Diana'));
-- ORA-20102: Cititorul este inactiv.
```

**12.2** Tabela și triggerul sunt cele din exemplul ghidat.

```sql
UPDATE exemplare SET stare = 'UZAT'       WHERE cod_inventar = 'BIB-0010';
UPDATE exemplare SET stare = 'DETERIORAT' WHERE cod_inventar = 'BIB-0011';
UPDATE exemplare SET stare = 'BUN'        WHERE cod_inventar = 'BIB-0016';
SELECT e.cod_inventar, h.stare_veche, h.stare_noua, h.utilizator, h.moment
FROM   istoric_stare_exemplare h JOIN exemplare e ON e.pk_exemplar = h.pk_exemplar
ORDER  BY h.moment;
ROLLBACK;   -- stările (și jurnalul) revin la datele de referință
```

**12.3**

```sql
CREATE OR REPLACE TRIGGER trg_exemplare_cod_biu
BEFORE INSERT OR UPDATE OF cod_inventar ON exemplare
FOR EACH ROW
BEGIN
  :NEW.cod_inventar := UPPER(TRIM(:NEW.cod_inventar));
END;
/

INSERT INTO exemplare (cod_inventar, pk_carte) VALUES ('  bib-0500 ', 1);
SELECT cod_inventar FROM exemplare WHERE cod_inventar = 'BIB-0500';
ROLLBACK;
```

**12.4**

```sql
ALTER TABLE penalitati ADD CONSTRAINT ck_penalitati_plata
  CHECK (data_plata IS NULL OR data_plata >= data_emitere);

UPDATE penalitati SET data_plata = data_emitere - 1 WHERE ROWNUM = 1;   -- ORA-02290
```

Partea `data_plata IS NULL OR` este, strict, inutilă (o condiție `CHECK` cu rezultat necunoscut este acceptată), dar face intenția explicită.

**12.5**

```sql
CREATE OR REPLACE TRIGGER trg_imprumuturi_rezervare_ai
AFTER INSERT ON imprumuturi
FOR EACH ROW
BEGIN
  UPDATE rezervari
  SET    stare = 'ONORATA'
  WHERE  stare = 'ACTIVA'
  AND    pk_cititor = :NEW.pk_cititor
  AND    pk_carte = (SELECT pk_carte FROM exemplare WHERE pk_exemplar = :NEW.pk_exemplar);
END;
/
```

Triggerul modifică altă tabelă (`rezervari`), deci nu apare problema tabelei în schimbare.

**12.6**

```sql
CREATE OR REPLACE TRIGGER trg_exemplare_bd
BEFORE DELETE ON exemplare
FOR EACH ROW
DECLARE
  v_nr NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_nr FROM imprumuturi WHERE pk_exemplar = :OLD.pk_exemplar;
  IF v_nr > 0 THEN
    RAISE_APPLICATION_ERROR(-20106, 'Exemplarul ' || :OLD.cod_inventar || ' are ' || v_nr
      || ' împrumuturi în istoric și nu poate fi șters. Marcați-l CASAT.');
  END IF;
END;
/
```

Cheia străină produce `ORA-02292: integrity constraint (BIB_6403_1.FK_IMPRUMUTURI_EXEMPLAR) violated - child record found`, un mesaj tehnic, dar garantat în orice situație. Triggerul dă un mesaj clar și o recomandare, dar este doar un strat suplimentar: **cheia străină rămâne obligatorie**, pentru că un trigger poate fi dezactivat.

**12.7**

```sql
CREATE OR REPLACE TRIGGER trg_imprumuturi_returnare_bu
BEFORE UPDATE OF data_returnare ON imprumuturi
FOR EACH ROW
WHEN (OLD.data_returnare IS NOT NULL)
BEGIN
  IF TRUNC(SYSDATE) <> :OLD.data_returnare THEN
    RAISE_APPLICATION_ERROR(-20107, 'Data returnării unui împrumut încheiat nu mai poate fi modificată.');
  END IF;
END;
/
```

„Corectarea în aceeași zi” înseamnă că modificarea are loc în ziua în care a fost înregistrată returnarea (presupunem că data returnării este ziua înregistrării).

**12.8**

```sql
CREATE TABLE audit_penalitati (
  pk_audit     NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  operatie     VARCHAR2(6)   NOT NULL,
  pk_penalitate NUMBER       NOT NULL,
  suma_veche   NUMBER(8,2),
  suma_noua    NUMBER(8,2),
  plata_veche  DATE,
  plata_noua   DATE,
  utilizator   VARCHAR2(128) DEFAULT USER NOT NULL,
  moment       TIMESTAMP     DEFAULT SYSTIMESTAMP NOT NULL
);

CREATE OR REPLACE TRIGGER trg_penalitati_audit
AFTER UPDATE OR DELETE ON penalitati
FOR EACH ROW
DECLARE
  -- UPDATING și DELETING sunt predicate PL/SQL: nu pot apărea în comanda SQL
  v_operatie audit_penalitati.operatie%TYPE := CASE WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
BEGIN
  INSERT INTO audit_penalitati (operatie, pk_penalitate, suma_veche, suma_noua, plata_veche, plata_noua)
  VALUES (v_operatie, :OLD.pk_penalitate, :OLD.suma, :NEW.suma, :OLD.data_plata, :NEW.data_plata);
END;
/
```

*Corectură față de îndrumarul tipărit:* acolo, expresia `CASE WHEN UPDATING ...` era scrisă direct în `VALUES`. Predicatele `UPDATING`/`DELETING` există doar în PL/SQL, iar comanda `INSERT` este SQL, deci triggerul se compila cu eroarea `ORA-00920: invalid relational operator`. Operația se calculează întâi într-o variabilă.

La `DELETE`, valorile `:NEW` sunt `NULL`.

**12.9**

```sql
CREATE OR REPLACE TRIGGER trg_imprumuturi_data_biu
BEFORE INSERT OR UPDATE OF data_imprumut ON imprumuturi
FOR EACH ROW
BEGIN
  IF :NEW.data_imprumut > SYSDATE THEN
    RAISE_APPLICATION_ERROR(-20109, 'Data împrumutului nu poate fi în viitor.');
  END IF;
END;
/
```

O constrângere `CHECK` trebuie să fie deterministă: rezultatul ei nu poate depinde de momentul verificării. `SYSDATE` se schimbă, deci o linie validă astăzi ar putea deveni invalidă (sau invers) fără să fie modificată (`ORA-02436`).

Dacă triggerul `trg_imprumuturi_bi` din 12.1 completează data împrumutului, ordinea execuției triggerelor `BEFORE` pe aceeași tabelă nu este garantată. Se poate impune cu clauza `FOLLOWS trg_imprumuturi_bi` sau, mai simplu, verificarea se mută în `trg_imprumuturi_bi`.

**12.10 – 12.12** Corpul pachetului reunește funcțiile și procedurile din Lucrarea 11. Pentru claritate, codul de mai jos este complet; în soluțiile voastre puteți apela din pachet funcțiile independente deja create.

```sql
CREATE OR REPLACE PACKAGE BODY pkg_biblioteca AS

  -- funcție privată: identificatorul cititorului după e-mail
  FUNCTION pk_cititor_dupa_email (p_email IN VARCHAR2) RETURN NUMBER IS
    v_pk NUMBER;
  BEGIN
    SELECT pk_cititor INTO v_pk FROM cititori WHERE email = p_email;
    RETURN v_pk;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20201, 'Nu există cititorul cu adresa ' || p_email || '.');
  END;

  FUNCTION nr_disponibile (p_pk_carte IN NUMBER) RETURN NUMBER IS
    v_nr NUMBER;
  BEGIN
    SELECT COUNT(*) INTO v_nr
    FROM   exemplare e
    WHERE  e.pk_carte = p_pk_carte
    AND    e.stare NOT IN ('PIERDUT', 'CASAT', 'DETERIORAT')
    AND    NOT EXISTS (SELECT 1 FROM imprumuturi i
                       WHERE i.pk_exemplar = e.pk_exemplar AND i.data_returnare IS NULL);
    RETURN v_nr;
  END;

  FUNCTION calificativ (p_pk_cititor IN NUMBER) RETURN VARCHAR2 IS
  BEGIN
    RETURN calificativ_cititor(p_pk_cititor);
  END;

  FUNCTION poate_imprumuta (p_pk_cititor IN NUMBER) RETURN VARCHAR2 IS
    v_activ cititori.activ%TYPE;
    v_max   NUMBER;
    v_nr    NUMBER;
  BEGIN
    SELECT ci.activ, cat.nr_max_imprumuturi
    INTO   v_activ, v_max
    FROM   cititori ci JOIN categorii_cititori cat ON cat.pk_categorie = ci.pk_categorie
    WHERE  ci.pk_cititor = p_pk_cititor;

    IF v_activ = 'N' THEN
      RETURN 'cititor inactiv';
    END IF;

    SELECT COUNT(*) INTO v_nr
    FROM   imprumuturi WHERE pk_cititor = p_pk_cititor AND data_returnare IS NULL;
    IF v_nr >= v_max THEN
      RETURN 'numărul maxim de împrumuturi (' || v_max || ') este atins';
    END IF;

    SELECT COUNT(*) INTO v_nr
    FROM   penalitati p JOIN imprumuturi i ON i.pk_imprumut = p.pk_imprumut
    WHERE  i.pk_cititor = p_pk_cititor AND p.data_plata IS NULL;
    IF v_nr > 0 THEN
      RETURN 'are penalități neplătite';
    END IF;

    RETURN 'DA';
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RETURN 'cititor inexistent';
  END;

  PROCEDURE imprumuta (p_cod_inventar IN VARCHAR2, p_email IN VARCHAR2, p_pk_bibliotecar IN NUMBER) IS
    v_pk_exemplar NUMBER;
    v_stare       exemplare.stare%TYPE;
    v_pk_cititor  NUMBER := pk_cititor_dupa_email(p_email);
    v_motiv       VARCHAR2(200);
    v_zile        NUMBER;
    v_nr          NUMBER;
  BEGIN
    BEGIN
      SELECT pk_exemplar, stare INTO v_pk_exemplar, v_stare
      FROM   exemplare WHERE cod_inventar = p_cod_inventar
      FOR UPDATE;                                   -- blochează exemplarul până la COMMIT
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20202, 'Exemplarul ' || p_cod_inventar || ' nu există.');
    END;

    IF v_stare IN ('PIERDUT', 'CASAT', 'DETERIORAT') THEN
      RAISE_APPLICATION_ERROR(-20203, 'Exemplarul nu poate fi împrumutat (stare: ' || v_stare || ').');
    END IF;

    SELECT COUNT(*) INTO v_nr
    FROM   imprumuturi WHERE pk_exemplar = v_pk_exemplar AND data_returnare IS NULL;
    IF v_nr > 0 THEN
      RAISE_APPLICATION_ERROR(-20204, 'Exemplarul este deja împrumutat.');
    END IF;

    v_motiv := poate_imprumuta(v_pk_cititor);
    IF v_motiv <> 'DA' THEN
      RAISE_APPLICATION_ERROR(-20205, 'Împrumut refuzat: ' || v_motiv || '.');
    END IF;

    SELECT cat.zile_imprumut INTO v_zile
    FROM   cititori ci JOIN categorii_cititori cat ON cat.pk_categorie = ci.pk_categorie
    WHERE  ci.pk_cititor = v_pk_cititor;

    INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar, data_imprumut, data_scadenta)
    VALUES (v_pk_exemplar, v_pk_cititor, p_pk_bibliotecar, TRUNC(SYSDATE), TRUNC(SYSDATE) + v_zile);

    -- onorarea rezervării (dacă nu există deja triggerul de la 12.5)
    UPDATE rezervari
    SET    stare = 'ONORATA'
    WHERE  stare = 'ACTIVA'
    AND    pk_cititor = v_pk_cititor
    AND    pk_carte = (SELECT pk_carte FROM exemplare WHERE pk_exemplar = v_pk_exemplar);
  END;

  PROCEDURE returneaza (p_cod_inventar IN VARCHAR2) IS
    v_pk_imprumut NUMBER;
    v_scadenta    DATE;
    v_pe_zi       NUMBER;
  BEGIN
    SELECT i.pk_imprumut, i.data_scadenta, cat.penalitate_zi
    INTO   v_pk_imprumut, v_scadenta, v_pe_zi
    FROM   imprumuturi i
    JOIN   exemplare e            ON e.pk_exemplar = i.pk_exemplar
    JOIN   cititori ci            ON ci.pk_cititor = i.pk_cititor
    JOIN   categorii_cititori cat ON cat.pk_categorie = ci.pk_categorie
    WHERE  e.cod_inventar = p_cod_inventar AND i.data_returnare IS NULL;

    UPDATE imprumuturi SET data_returnare = TRUNC(SYSDATE) WHERE pk_imprumut = v_pk_imprumut;

    IF TRUNC(SYSDATE) > v_scadenta THEN
      INSERT INTO penalitati (pk_imprumut, suma, data_emitere)
      VALUES (v_pk_imprumut, (TRUNC(SYSDATE) - v_scadenta) * v_pe_zi, TRUNC(SYSDATE));
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20206, 'Exemplarul ' || p_cod_inventar || ' nu este împrumutat.');
  END;

  PROCEDURE prelungeste (p_cod_inventar IN VARCHAR2, p_zile IN NUMBER DEFAULT 7) IS
  BEGIN
    prelungeste_imprumut(p_cod_inventar, p_zile);
  END;

  PROCEDURE rezerva (p_pk_carte IN NUMBER, p_email IN VARCHAR2) IS
    v_pk_cititor NUMBER := pk_cititor_dupa_email(p_email);
    v_nr         NUMBER;
  BEGIN
    IF nr_disponibile(p_pk_carte) > 0 THEN
      RAISE_APPLICATION_ERROR(-20207, 'Cartea are exemplare disponibile; nu este necesară rezervarea.');
    END IF;

    SELECT COUNT(*) INTO v_nr
    FROM   rezervari
    WHERE  pk_carte = p_pk_carte AND pk_cititor = v_pk_cititor AND stare = 'ACTIVA';
    IF v_nr > 0 THEN
      RAISE_APPLICATION_ERROR(-20208, 'Cititorul are deja o rezervare activă pentru această carte.');
    END IF;

    INSERT INTO rezervari (pk_carte, pk_cititor, data_rezervare, stare)
    VALUES (p_pk_carte, v_pk_cititor, TRUNC(SYSDATE), 'ACTIVA');
  END;

END pkg_biblioteca;
/
```

Funcția `pk_cititor_dupa_email` nu apare în specificație, deci este **privată**: poate fi folosită doar în interiorul pachetului.

**12.13** Un scenariu posibil, cu cartea *Plumb* (un singur exemplar, `BIB-0026`, împrumutat și restant la data de referință):

```sql
SET SERVEROUTPUT ON
DECLARE
  v_carte carti.pk_carte%TYPE;

  PROCEDURE stare (p_pas VARCHAR2) IS
  BEGIN
    DBMS_OUTPUT.PUT_LINE('--- ' || p_pas);
    FOR r IN (SELECT ci.nume, i.data_imprumut, i.data_scadenta, i.data_returnare
              FROM   imprumuturi i
              JOIN   exemplare e ON e.pk_exemplar = i.pk_exemplar
              JOIN   cititori ci ON ci.pk_cititor = i.pk_cititor
              WHERE  e.cod_inventar = 'BIB-0026'
              AND    (i.data_returnare IS NULL OR i.data_returnare = TRUNC(SYSDATE))) LOOP
      DBMS_OUTPUT.PUT_LINE('împrumut: ' || r.nume || ', scadent ' || TO_CHAR(r.data_scadenta, 'DD.MM')
                           || ', returnat ' || NVL(TO_CHAR(r.data_returnare, 'DD.MM'), '-'));
    END LOOP;
    FOR r IN (SELECT ci.nume, rz.stare FROM rezervari rz JOIN cititori ci ON ci.pk_cititor = rz.pk_cititor
              WHERE  rz.pk_carte = v_carte AND rz.data_rezervare = TRUNC(SYSDATE)) LOOP
      DBMS_OUTPUT.PUT_LINE('rezervare: ' || r.nume || ' – ' || r.stare);
    END LOOP;
    DBMS_OUTPUT.PUT_LINE('disponibile: ' || pkg_biblioteca.nr_disponibile(v_carte));
  END;
BEGIN
  SELECT pk_carte INTO v_carte FROM carti WHERE titlu = 'Plumb';

  pkg_biblioteca.rezerva(v_carte, 'paul.zaharia@exemplu.ro');
  stare('1. Zaharia rezervă Plumb');

  pkg_biblioteca.returneaza('BIB-0026');
  stare('2. Exemplarul este returnat cu întârziere (penalitate)');
  FOR r IN (SELECT p.suma FROM penalitati p
            WHERE  p.pk_imprumut = (SELECT MAX(pk_imprumut) FROM imprumuturi
                                    WHERE pk_exemplar = (SELECT pk_exemplar FROM exemplare
                                                         WHERE cod_inventar = 'BIB-0026'))) LOOP
    DBMS_OUTPUT.PUT_LINE('penalitate emisă: ' || r.suma || ' lei');
  END LOOP;

  pkg_biblioteca.imprumuta('BIB-0026', 'paul.zaharia@exemplu.ro', 2);
  stare('3. Zaharia împrumută exemplarul');

  pkg_biblioteca.prelungeste('BIB-0026', 7);
  stare('4. Împrumutul este prelungit cu 7 zile');

  pkg_biblioteca.returneaza('BIB-0026');
  stare('5. Exemplarul este returnat în termen');

  ROLLBACK;
END;
/
```

Procedura locală `stare`, declarată în secțiunea `DECLARE`, evită repetarea codului de afișare. Pasul 5 creează un al doilea împrumut închis astăzi, deci procedura `stare` le afișează pe amândouă.

**12.14**

```sql
-- în contul vostru
GRANT EXECUTE ON pkg_biblioteca TO bib_6403_2;

-- în contul echipei vecine
SELECT * FROM bib_6403_1.imprumuturi;                           -- ORA-00942
EXEC bib_6403_1.pkg_biblioteca.imprumuta('BIB-0002', 'paul.zaharia@exemplu.ro', 2)
COMMIT;
```

Procedurile pachetului se execută cu drepturile proprietarului (*definer's rights*, comportamentul implicit), deci pot modifica tabelele, deși apelantul nu are drepturi pe ele. Modelul este mai sigur: apelantul nu poate ocoli regulile (numărul maxim de împrumuturi, penalitățile), nu poate modifica arbitrar date și nici nu poate citi tabele la care nu are acces; toate operațiile trec prin cod verificat.
