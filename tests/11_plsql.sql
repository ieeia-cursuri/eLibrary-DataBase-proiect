-- =====================================================================
-- Testul lucrarii 11: functia calificativ_cititor si toate ramurile
-- procedurii prelungeste_imprumut. Modificarile se anuleaza la final.
-- =====================================================================
DECLARE
  v_nr       NUMBER;
  v_txt      VARCHAR2(4000);
  v_cod      exemplare.cod_inventar%TYPE;
  v_scadenta DATE;
  PROCEDURE verifica(p_conditie BOOLEAN, p_mesaj VARCHAR2) IS
  BEGIN
    IF p_conditie IS NULL OR NOT p_conditie THEN
      RAISE_APPLICATION_ERROR(-20901, 'ESEC: ' || p_mesaj);
    END IF;
  END;
  -- apeleaza procedura si verifica eroarea proprie asteptata
  PROCEDURE refuza(p_cod VARCHAR2, p_zile NUMBER, p_eroare NUMBER) IS
  BEGIN
    prelungeste_imprumut(p_cod, p_zile);
    verifica(FALSE, 'prelungirea ' || p_cod || ' trebuia refuzata cu ' || p_eroare);
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE = -20901 THEN RAISE; END IF;
      verifica(SQLCODE = p_eroare, 'prelungirea ' || p_cod || ': eroarea ' || p_eroare || ' (a fost ' || SQLCODE || ')');
  END;
BEGIN
  -- obiectele sunt valide
  SELECT COUNT(*) INTO v_nr FROM user_objects
  WHERE  object_name IN ('CALIFICATIV_CITITOR', 'PRELUNGESTE_IMPRUMUT') AND status = 'VALID';
  verifica(v_nr = 2, 'functia si procedura sunt valide (' || v_nr || ')');

  -- 11.2.3 distributia calificativelor
  SELECT LISTAGG(calificativ || '=' || nr, ',') WITHIN GROUP (ORDER BY calificativ) INTO v_txt
  FROM  (SELECT calificativ_cititor(pk_cititor) AS calificativ, COUNT(*) AS nr
         FROM cititori GROUP BY calificativ_cititor(pk_cititor));
  verifica(v_txt = 'BUN=4,FOARTE BUN=4,FĂRĂ ISTORIC=1,NESATISFĂCĂTOR=1,SATISFĂCĂTOR=8', 'calificative: ' || v_txt);
  SELECT calificativ_cititor(pk_cititor) INTO v_txt FROM cititori WHERE nume = 'Zaharia';
  verifica(v_txt = 'FĂRĂ ISTORIC', 'Zaharia Paul: ' || v_txt);

  -- 11.2.4 ramura reusita: scadenta creste cu 7 zile
  SELECT i.data_scadenta INTO v_scadenta
  FROM   imprumuturi i JOIN exemplare e ON e.pk_exemplar = i.pk_exemplar
  WHERE  e.cod_inventar = 'BIB-0019' AND i.data_returnare IS NULL;
  prelungeste_imprumut('BIB-0019', 7);
  SELECT COUNT(*) INTO v_nr
  FROM   imprumuturi i JOIN exemplare e ON e.pk_exemplar = i.pk_exemplar
  WHERE  e.cod_inventar = 'BIB-0019' AND i.data_returnare IS NULL AND i.data_scadenta = v_scadenta + 7;
  verifica(v_nr = 1, 'BIB-0019 prelungit cu 7 zile');

  -- ramurile de eroare
  refuza('BIB-0019', 0, -20001);   -- numar de zile invalid
  SELECT MIN(e.cod_inventar) INTO v_cod
  FROM   imprumuturi i JOIN exemplare e ON e.pk_exemplar = i.pk_exemplar
  WHERE  i.data_returnare IS NULL AND i.data_scadenta < TRUNC(SYSDATE);
  refuza(v_cod, 7, -20002);        -- imprumut restant
  refuza('BIB-0001', 7, -20003);   -- Ion are o rezervare activa
  refuza('BIB-0002', 7, -20004);   -- exemplarul nu este imprumutat

  ROLLBACK;
END;
/
