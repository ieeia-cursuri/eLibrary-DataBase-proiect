-- =====================================================================
-- Testul lucrarii 4: datele de lucru din Anexa B sunt complete si
-- coerente (numarul de linii, imprumuturile in curs si restante,
-- penalitatile, regulile de imprumut).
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
  SELECT (SELECT COUNT(*) FROM domenii) || '/' || (SELECT COUNT(*) FROM edituri) || '/' ||
         (SELECT COUNT(*) FROM autori) || '/' || (SELECT COUNT(*) FROM carti) || '/' ||
         (SELECT COUNT(*) FROM carti_autori) || '/' || (SELECT COUNT(*) FROM exemplare) || '/' ||
         (SELECT COUNT(*) FROM categorii_cititori) || '/' || (SELECT COUNT(*) FROM cititori) || '/' ||
         (SELECT COUNT(*) FROM bibliotecari) || '/' || (SELECT COUNT(*) FROM imprumuturi) || '/' ||
         (SELECT COUNT(*) FROM rezervari) || '/' || (SELECT COUNT(*) FROM penalitati)
  INTO   v_txt FROM dual;
  verifica(v_txt = '13/11/32/29/37/56/4/18/4/188/9/34',
           'numarul de linii din cele 12 tabele (4.2.2): ' || v_txt);

  -- imprumuturile in curs sunt relative la data curenta: 13 in curs, dintre care 6 restante
  SELECT COUNT(*) INTO v_nr FROM imprumuturi WHERE data_returnare IS NULL;
  verifica(v_nr = 13, '13 imprumuturi in curs (sunt ' || v_nr || ')');
  SELECT COUNT(*) INTO v_nr FROM imprumuturi WHERE data_returnare IS NULL AND data_scadenta < TRUNC(SYSDATE);
  verifica(v_nr = 6, '6 imprumuturi restante (sunt ' || v_nr || ')');

  SELECT COUNT(*) || '/' || TO_CHAR(SUM(suma), 'FM990.00') INTO v_txt FROM penalitati WHERE data_plata IS NULL;
  verifica(v_txt = '8/56.00', '8 penalitati neplatite, 56 de lei: ' || v_txt);

  -- scadenta = data imprumutului + zilele categoriei cititorului
  SELECT COUNT(*) INTO v_nr
  FROM   imprumuturi i JOIN cititori c ON c.pk_cititor = i.pk_cititor
  JOIN   categorii_cititori cat ON cat.pk_categorie = c.pk_categorie
  WHERE  i.data_scadenta <> i.data_imprumut + cat.zile_imprumut;
  verifica(v_nr = 0, 'scadenta fiecarui imprumut respecta categoria cititorului');

  -- penalitatea = zilele de intarziere x penalitatea pe zi a categoriei
  SELECT COUNT(*) INTO v_nr
  FROM   penalitati p JOIN imprumuturi i ON i.pk_imprumut = p.pk_imprumut
  JOIN   cititori c ON c.pk_cititor = i.pk_cititor
  JOIN   categorii_cititori cat ON cat.pk_categorie = c.pk_categorie
  WHERE  p.suma <> (i.data_returnare - i.data_scadenta) * cat.penalitate_zi;
  verifica(v_nr = 0, 'suma fiecarei penalitati = zile de intarziere x penalitatea pe zi');

  -- fiecare returnare intarziata are o penalitate
  SELECT COUNT(*) INTO v_nr FROM imprumuturi i
  WHERE  i.data_returnare > i.data_scadenta
  AND    NOT EXISTS (SELECT 1 FROM penalitati p WHERE p.pk_imprumut = i.pk_imprumut);
  verifica(v_nr = 0, 'fiecare returnare intarziata are o penalitate');

  -- un exemplar nu este imprumutat de doua ori in acelasi timp
  SELECT COUNT(*) INTO v_nr
  FROM   imprumuturi a JOIN imprumuturi b
         ON b.pk_exemplar = a.pk_exemplar AND b.pk_imprumut > a.pk_imprumut
  WHERE  a.data_imprumut < NVL(b.data_returnare, DATE '9999-12-31')
  AND    b.data_imprumut < NVL(a.data_returnare, DATE '9999-12-31');
  verifica(v_nr = 0, 'imprumuturile aceluiasi exemplar nu se suprapun');

  -- niciun imprumut inaintea inscrierii cititorului
  SELECT COUNT(*) INTO v_nr FROM imprumuturi i JOIN cititori c ON c.pk_cititor = i.pk_cititor
  WHERE  i.data_imprumut < c.data_inscriere;
  verifica(v_nr = 0, 'niciun imprumut inaintea inscrierii cititorului');

  -- obiectele de experiment ale lucrarii au fost sterse
  SELECT COUNT(*) INTO v_nr FROM user_tables WHERE table_name IN ('CARTI_COPIE', 'CARTI_ENGLEZA');
  verifica(v_nr = 0, 'copiile de experiment (carti_copie, carti_engleza) trebuie sterse');
END;
/
