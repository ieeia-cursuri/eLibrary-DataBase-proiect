-- =====================================================================
-- Lucrarea 11. PL/SQL: blocuri, functii si proceduri
-- Exemplele ghidate ale lucrarii, in ordinea din lectie (docs/11-plsql.md).
-- Functia calificativ_cititor si procedura prelungeste_imprumut raman in schema
-- (CREATE OR REPLACE); modificarea facuta de procedura se anuleaza la final.
-- =====================================================================

-- 11.2.1 Un bloc anonim
SET SERVEROUTPUT ON
DECLARE
  v_titlu       carti.titlu%TYPE := 'Ion';
  v_total       NUMBER;
  v_disponibile NUMBER;
BEGIN
  SELECT COUNT(*),
         SUM(CASE WHEN NOT EXISTS (SELECT 1 FROM imprumuturi i
                                   WHERE  i.pk_exemplar = e.pk_exemplar
                                   AND    i.data_returnare IS NULL)
                  THEN 1 ELSE 0 END)
  INTO   v_total, v_disponibile
  FROM   exemplare e
  JOIN   carti c ON c.pk_carte = e.pk_carte
  WHERE  c.titlu = v_titlu
  AND    e.stare NOT IN ('PIERDUT', 'CASAT');

  DBMS_OUTPUT.PUT_LINE('Cartea „' || v_titlu || '”: ' || v_total || ' exemplare utilizabile, '
                       || v_disponibile || ' disponibile.');
END;
/

-- 11.2.2 Cursor: lista imprumuturilor restante
BEGIN
  FOR r IN (SELECT ci.nume || ' ' || ci.prenume AS cititor,
                   c.titlu,
                   TRUNC(SYSDATE) - i.data_scadenta AS zile
            FROM   imprumuturi i
            JOIN   cititori ci  ON ci.pk_cititor = i.pk_cititor
            JOIN   exemplare e  ON e.pk_exemplar = i.pk_exemplar
            JOIN   carti c      ON c.pk_carte = e.pk_carte
            WHERE  i.data_returnare IS NULL
            AND    i.data_scadenta < TRUNC(SYSDATE)
            ORDER  BY zile DESC)
  LOOP
    DBMS_OUTPUT.PUT_LINE(RPAD(r.cititor, 22) || RPAD(r.titlu, 30) || LPAD(r.zile, 4) || ' zile');
  END LOOP;
END;
/

-- 11.2.3 O functie apelabila din SQL
CREATE OR REPLACE FUNCTION calificativ_cititor (p_pk_cititor IN cititori.pk_cititor%TYPE)
RETURN VARCHAR2
IS
  v_total     NUMBER;
  v_intarziat NUMBER;
  v_procent   NUMBER;
BEGIN
  SELECT COUNT(*),
         SUM(CASE WHEN data_returnare > data_scadenta THEN 1 ELSE 0 END)
  INTO   v_total, v_intarziat
  FROM   imprumuturi
  WHERE  pk_cititor = p_pk_cititor
  AND    data_returnare IS NOT NULL;

  IF v_total = 0 THEN
    RETURN 'FĂRĂ ISTORIC';
  END IF;

  v_procent := 100 * v_intarziat / v_total;
  RETURN CASE
           WHEN v_procent = 0  THEN 'FOARTE BUN'
           WHEN v_procent < 20 THEN 'BUN'
           WHEN v_procent < 50 THEN 'SATISFĂCĂTOR'
           ELSE 'NESATISFĂCĂTOR'
         END;
END calificativ_cititor;
/

SELECT nume, prenume, calificativ_cititor(pk_cititor) AS calificativ
FROM   cititori
ORDER  BY nume;

-- 11.2.4 O procedura cu validari
CREATE OR REPLACE PROCEDURE prelungeste_imprumut (
  p_cod_inventar IN exemplare.cod_inventar%TYPE,
  p_zile         IN NUMBER DEFAULT 7
)
IS
  v_pk_imprumut imprumuturi.pk_imprumut%TYPE;
  v_scadenta    imprumuturi.data_scadenta%TYPE;
  v_pk_carte    carti.pk_carte%TYPE;
  v_rezervari   NUMBER;
BEGIN
  IF p_zile NOT BETWEEN 1 AND 30 THEN
    RAISE_APPLICATION_ERROR(-20001, 'Prelungirea trebuie să fie între 1 și 30 de zile.');
  END IF;

  SELECT i.pk_imprumut, i.data_scadenta, e.pk_carte
  INTO   v_pk_imprumut, v_scadenta, v_pk_carte
  FROM   imprumuturi i
  JOIN   exemplare e ON e.pk_exemplar = i.pk_exemplar
  WHERE  e.cod_inventar = p_cod_inventar
  AND    i.data_returnare IS NULL;

  IF v_scadenta < TRUNC(SYSDATE) THEN
    RAISE_APPLICATION_ERROR(-20002, 'Împrumutul este restant și nu mai poate fi prelungit.');
  END IF;

  SELECT COUNT(*) INTO v_rezervari
  FROM   rezervari
  WHERE  pk_carte = v_pk_carte AND stare = 'ACTIVA';

  IF v_rezervari > 0 THEN
    RAISE_APPLICATION_ERROR(-20003, 'Cartea este rezervată de alți cititori.');
  END IF;

  UPDATE imprumuturi
  SET    data_scadenta = data_scadenta + p_zile
  WHERE  pk_imprumut = v_pk_imprumut;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20004, 'Exemplarul ' || p_cod_inventar || ' nu este împrumutat.');
END prelungeste_imprumut;
/

-- cele trei apeluri din lectie; erorile asteptate sunt afisate, ca scriptul sa continue
BEGIN
  prelungeste_imprumut('BIB-0019', 7);                       -- reuseste
  DBMS_OUTPUT.PUT_LINE('BIB-0019: prelungit.');
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('BIB-0019: ' || SQLERRM);
END;
/

BEGIN
  prelungeste_imprumut('BIB-0001', 7);                       -- esueaza: cartea Ion are o rezervare activa
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('BIB-0001: ' || SQLERRM);
END;
/

BEGIN
  prelungeste_imprumut('BIB-0002', 7);                       -- esueaza: exemplarul nu este imprumutat
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('BIB-0002: ' || SQLERRM);
END;
/

-- procedura nu face COMMIT; in laborator anulam prelungirea, ca datele sa ramana neschimbate
ROLLBACK;
