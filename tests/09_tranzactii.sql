-- =====================================================================
-- Testul lucrarii 9: efectul comenzilor DML din exemplele ghidate,
-- idempotenta, erorile asteptate, punctele de salvare si faptul ca,
-- dupa ROLLBACK, datele de lucru raman neschimbate.
-- Testul nu foloseste DDL (ar confirma tranzactia).
-- =====================================================================
DECLARE
  v_nr      NUMBER;
  v_asteptat NUMBER;
  v_txt     VARCHAR2(4000);
  v_stare   VARCHAR2(20);
  PROCEDURE verifica(p_conditie BOOLEAN, p_mesaj VARCHAR2) IS
  BEGIN
    IF p_conditie IS NULL OR NOT p_conditie THEN
      RAISE_APPLICATION_ERROR(-20001, 'ESEC: ' || p_mesaj);
    END IF;
  END;
BEGIN
  -- 9.2.1 returnarea exemplarului BIB-0001: exact o linie
  UPDATE imprumuturi
  SET    data_returnare = TRUNC(SYSDATE)
  WHERE  pk_exemplar = (SELECT pk_exemplar FROM exemplare WHERE cod_inventar = 'BIB-0001')
  AND    data_returnare IS NULL;
  verifica(SQL%ROWCOUNT = 1, 'returnarea BIB-0001 modifica o linie (' || SQL%ROWCOUNT || ')');

  -- 9.2.2 prelungirea: UPDATE modifica exact liniile gasite de SELECT-ul cu aceeasi conditie
  SELECT COUNT(*) INTO v_asteptat
  FROM   imprumuturi i
  WHERE  i.data_returnare IS NULL
  AND    i.data_scadenta >= TRUNC(SYSDATE)
  AND    i.pk_cititor IN (SELECT ci.pk_cititor FROM cititori ci
                          JOIN categorii_cititori cat ON cat.pk_categorie = ci.pk_categorie
                          WHERE cat.denumire = 'Cadru didactic');
  UPDATE imprumuturi i
  SET    i.data_scadenta = i.data_scadenta + 7,
         i.observatii    = 'prelungit cu 7 zile'
  WHERE  i.data_returnare IS NULL
  AND    i.data_scadenta >= TRUNC(SYSDATE)
  AND    i.pk_cititor IN (SELECT ci.pk_cititor FROM cititori ci
                          JOIN categorii_cititori cat ON cat.pk_categorie = ci.pk_categorie
                          WHERE cat.denumire = 'Cadru didactic');
  verifica(SQL%ROWCOUNT = v_asteptat, 'prelungirea: ' || SQL%ROWCOUNT || ' linii, asteptate ' || v_asteptat);

  -- 9.2.3 generarea penalitatilor este idempotenta (a doua rulare: 0 linii)
  FOR k IN 1 .. 2 LOOP
    INSERT INTO penalitati (pk_imprumut, suma, data_emitere)
    SELECT i.pk_imprumut, (i.data_returnare - i.data_scadenta) * cat.penalitate_zi, i.data_returnare
    FROM   imprumuturi i
    JOIN   cititori ci            ON ci.pk_cititor = i.pk_cititor
    JOIN   categorii_cititori cat ON cat.pk_categorie = ci.pk_categorie
    WHERE  i.data_returnare > i.data_scadenta
    AND    NOT EXISTS (SELECT 1 FROM penalitati p WHERE p.pk_imprumut = i.pk_imprumut);
    v_nr := SQL%ROWCOUNT;
  END LOOP;
  verifica(v_nr = 0, 'a doua generare a penalitatilor nu insereaza nimic (' || v_nr || ')');

  -- 9.2.4 cititorul cu istoric nu poate fi sters: ORA-02292
  BEGIN
    DELETE FROM cititori WHERE email = 'andrei.popescu@exemplu.ro';
    verifica(FALSE, 'stergerea cititorului cu istoric trebuia refuzata');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE = -20001 THEN RAISE; END IF;
      verifica(SQLCODE = -2292, 'stergerea cititorului: ORA-02292 (a fost ' || SQLCODE || ')');
  END;

  -- 9.2.5 MERGE: doua categorii actualizate, una inserata
  -- (sursa este o subinterogare, nu o tabela: CREATE TABLE ar confirma tranzactia)
  MERGE INTO categorii_cititori c
  USING (SELECT 'Student' AS denumire, 4 AS nr_max, 14 AS zile, 0.50 AS penalitate FROM dual UNION ALL
         SELECT 'Masterand', 4, 21, 0.50 FROM dual UNION ALL
         SELECT 'Extern', 2, 10, 1.50 FROM dual) r
  ON    (c.denumire = r.denumire)
  WHEN MATCHED THEN
    UPDATE SET c.nr_max_imprumuturi = r.nr_max, c.zile_imprumut = r.zile, c.penalitate_zi = r.penalitate
  WHEN NOT MATCHED THEN
    INSERT (denumire, nr_max_imprumuturi, zile_imprumut, penalitate_zi)
    VALUES (r.denumire, r.nr_max, r.zile, r.penalitate);
  verifica(SQL%ROWCOUNT = 3, 'MERGE: 3 linii (' || SQL%ROWCOUNT || ')');
  SELECT COUNT(*) INTO v_nr FROM categorii_cititori;
  verifica(v_nr = 5, 'dupa MERGE sunt 5 categorii (' || v_nr || ')');
  ROLLBACK;

  -- 9.2.6 punctele de salvare: penalitatea esueaza, primele doua operatii raman
  SELECT stare INTO v_stare FROM exemplare WHERE cod_inventar = 'BIB-0014';
  UPDATE imprumuturi SET data_returnare = TRUNC(SYSDATE)
  WHERE  pk_exemplar = (SELECT pk_exemplar FROM exemplare WHERE cod_inventar = 'BIB-0014')
  AND    data_returnare IS NULL;
  verifica(SQL%ROWCOUNT = 1, 'returnarea BIB-0014 modifica o linie');
  SAVEPOINT dupa_returnare;
  UPDATE exemplare SET stare = 'DETERIORAT' WHERE cod_inventar = 'BIB-0014';
  SAVEPOINT dupa_stare;
  BEGIN
    INSERT INTO penalitati (pk_imprumut, suma, data_emitere)
    VALUES ((SELECT MAX(pk_imprumut) FROM imprumuturi
             WHERE pk_exemplar = (SELECT pk_exemplar FROM exemplare WHERE cod_inventar = 'BIB-0014')),
            -50, TRUNC(SYSDATE));
    verifica(FALSE, 'penalitatea negativa trebuia refuzata');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE = -20001 THEN RAISE; END IF;
      verifica(SQLCODE = -2290, 'penalitatea negativa: ORA-02290 (a fost ' || SQLCODE || ')');
  END;
  ROLLBACK TO dupa_stare;
  SELECT e.stare || '/' || NVL2(i.data_returnare, 'returnat', 'in curs') INTO v_txt
  FROM   exemplare e JOIN imprumuturi i ON i.pk_exemplar = e.pk_exemplar
  WHERE  e.cod_inventar = 'BIB-0014'
  AND    i.pk_imprumut = (SELECT MAX(pk_imprumut) FROM imprumuturi WHERE pk_exemplar = e.pk_exemplar);
  verifica(v_txt = 'DETERIORAT/returnat', 'dupa ROLLBACK TO dupa_stare: ' || v_txt);

  -- dupa ROLLBACK, datele de lucru sunt cele initiale
  ROLLBACK;
  SELECT stare INTO v_txt FROM exemplare WHERE cod_inventar = 'BIB-0014';
  verifica(v_txt = v_stare, 'starea BIB-0014 revine la ' || v_stare || ' (este ' || v_txt || ')');
  SELECT (SELECT COUNT(*) FROM imprumuturi WHERE data_returnare IS NULL) || '/' ||
         (SELECT COUNT(*) FROM penalitati) || '/' || (SELECT COUNT(*) FROM categorii_cititori) || '/' ||
         (SELECT COUNT(*) FROM imprumuturi WHERE observatii = 'prelungit cu 7 zile')
  INTO   v_txt FROM dual;
  verifica(v_txt = '13/34/4/0', 'datele dupa ROLLBACK: ' || v_txt);
END;
/
