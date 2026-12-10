-- =====================================================================
-- Testul lucrarii 10: vederile, WITH CHECK OPTION, indexul pe expresie,
-- dreptul acordat echipei vecine si sinonimul creat de ea.
-- =====================================================================
DECLARE
  v_nr  NUMBER;
  v_txt VARCHAR2(4000);
  PROCEDURE verifica(p_conditie BOOLEAN, p_mesaj VARCHAR2) IS
  BEGIN
    IF p_conditie IS NULL OR NOT p_conditie THEN
      RAISE_APPLICATION_ERROR(-20001, 'ESEC: ' || p_mesaj);
    END IF;
  END;
BEGIN
  -- 10.2.1 vederea v_catalog: valida, o linie pe carte
  SELECT status INTO v_txt FROM user_objects WHERE object_name = 'V_CATALOG' AND object_type = 'VIEW';
  verifica(v_txt = 'VALID', 'vederea V_CATALOG este valida (' || v_txt || ')');
  SELECT COUNT(*) INTO v_nr FROM v_catalog;
  verifica(v_nr = 29, 'v_catalog are 29 de linii (' || v_nr || ')');
  SELECT COUNT(*) INTO v_nr FROM v_catalog WHERE domeniu = 'Roman';
  verifica(v_nr = 9, '9 romane in catalog (' || v_nr || ')');
  SELECT autori || '/' || exemplare INTO v_txt FROM v_catalog WHERE titlu = 'Ion';
  verifica(v_txt = 'Liviu Rebreanu/3', 'Ion in catalog: ' || v_txt);

  -- 10.2.2 WITH CHECK OPTION refuza scoaterea liniei din vedere
  BEGIN
    UPDATE v_carti_engleza SET limba = 'română' WHERE titlu = 'Clean Code';
    verifica(FALSE, 'UPDATE prin v_carti_engleza trebuia refuzat');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE = -20001 THEN RAISE; END IF;
      verifica(SQLCODE = -1402, 'WITH CHECK OPTION: ORA-01402 (a fost ' || SQLCODE || ')');
  END;
  -- o modificare care pastreaza linia in vedere este permisa
  UPDATE v_carti_engleza SET nr_pagini = nr_pagini WHERE titlu = 'Clean Code';
  verifica(SQL%ROWCOUNT = 1, 'UPDATE permis prin v_carti_engleza');
  ROLLBACK;

  -- 10.2.3 indexul pe expresie
  SELECT index_type INTO v_txt FROM user_indexes WHERE index_name = 'IX_CITITORI_NUME_UPPER';
  verifica(v_txt = 'FUNCTION-BASED NORMAL', 'indexul pe UPPER(nume): ' || v_txt);

  -- 10.2.4 dreptul acordat echipei vecine si sinonimul ei
  SELECT COUNT(*) INTO v_nr FROM user_tab_privs_made
  WHERE  grantee = 'BIB_6403_2' AND table_name = 'V_CATALOG' AND privilege = 'SELECT';
  verifica(v_nr = 1, 'SELECT pe V_CATALOG acordat lui BIB_6403_2');
  SELECT COUNT(*) INTO v_nr FROM user_tab_privs_made
  WHERE  grantee = 'BIB_6403_2' AND table_name = 'CITITORI';
  verifica(v_nr = 0, 'niciun drept pe CITITORI pentru BIB_6403_2');
  SELECT COUNT(*) INTO v_nr FROM dba_synonyms
  WHERE  owner = 'BIB_6403_2' AND synonym_name = 'CATALOG_COLEGI'
  AND    table_owner = 'BIB_6403_1' AND table_name = 'V_CATALOG';
  verifica(v_nr = 1, 'sinonimul CATALOG_COLEGI al echipei vecine');

  -- datele de lucru au ramas neschimbate (rezervarea de test a vecinilor a fost anulata)
  SELECT COUNT(*) INTO v_nr FROM rezervari;
  verifica(v_nr = 9, '9 rezervari (' || v_nr || ')');
END;
/
