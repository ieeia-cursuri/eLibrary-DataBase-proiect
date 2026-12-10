-- =====================================================================
-- Testul capitolului 13: raportul pe edituri construit pas cu pas
-- (problema 13.1) si obiectele create de solutii.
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
  -- 13.3 numarul de linii dupa fiecare jonctiune externa
  SELECT (SELECT COUNT(*) FROM edituri) || '/' ||
         (SELECT COUNT(*) FROM edituri ed LEFT JOIN carti c ON c.pk_editura = ed.pk_editura) || '/' ||
         (SELECT COUNT(*) FROM edituri ed LEFT JOIN carti c ON c.pk_editura = ed.pk_editura
                 LEFT JOIN exemplare e ON e.pk_carte = c.pk_carte) || '/' ||
         (SELECT COUNT(*) FROM edituri ed LEFT JOIN carti c ON c.pk_editura = ed.pk_editura
                 LEFT JOIN exemplare e ON e.pk_carte = c.pk_carte
                 LEFT JOIN imprumuturi i ON i.pk_exemplar = e.pk_exemplar)
  INTO   v_txt FROM dual;
  verifica(v_txt = '11/29/57/190', 'liniile dupa fiecare pas: ' || v_txt);

  -- 13.1 raportul: Polirom are 7 carti, 17 exemplare, 72 de imprumuturi
  SELECT COUNT(DISTINCT c.pk_carte) || '/' || COUNT(DISTINCT e.pk_exemplar) || '/' || COUNT(i.pk_imprumut)
  INTO   v_txt
  FROM   edituri ed
  LEFT JOIN carti c       ON c.pk_editura = ed.pk_editura
  LEFT JOIN exemplare e   ON e.pk_carte = c.pk_carte
  LEFT JOIN imprumuturi i ON i.pk_exemplar = e.pk_exemplar
  WHERE  ed.denumire = 'Polirom';
  verifica(v_txt = '7/17/72', 'Polirom: ' || v_txt);

  -- obiectele create de solutii sunt valide; triggerul 13.14 a fost sters
  SELECT COUNT(*) INTO v_nr FROM user_objects
  WHERE  object_name IN ('TRIMITE_REAMINTIRI', 'SCOR_POPULARITATE', 'V_RAPORT_LUNAR') AND status = 'VALID';
  verifica(v_nr = 3, 'procedura, functia si vederea din solutii sunt valide (' || v_nr || ')');
  SELECT COUNT(*) INTO v_nr FROM user_triggers WHERE trigger_name LIKE 'TRG_EXEMPLARE_CASARE%';
  verifica(v_nr = 0, 'triggerul 13.14 nu ramane in schema');

  -- 13.13 scorul de popularitate (depinde de data curenta: verificam doar ca este calculat)
  SELECT COUNT(*) INTO v_nr FROM carti WHERE scor_popularitate(pk_carte) > 0;
  verifica(v_nr > 0, 'scorul de popularitate este calculat (' || v_nr || ' carti cu scor pozitiv)');

  -- 13.15 raportul lunar acopera toate imprumuturile
  SELECT SUM(nr_imprumuturi) INTO v_nr FROM v_raport_lunar;
  verifica(v_nr = 188, 'raportul lunar insumeaza 188 de imprumuturi (' || v_nr || ')');
END;
/
