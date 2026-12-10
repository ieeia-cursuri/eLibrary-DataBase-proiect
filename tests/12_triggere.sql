-- =====================================================================
-- Testul lucrarii 12: triggerele din exemplele ghidate si operatiile
-- pachetului pkg_biblioteca (corpul vine din solutiile 12.10-12.12),
-- pe scenariul din exercitiul 12.13. Modificarile se anuleaza la final.
-- =====================================================================
DECLARE
  v_nr       NUMBER;
  v_txt      VARCHAR2(4000);
  v_carte    carti.pk_carte%TYPE;
  v_scadenta DATE;
  PROCEDURE verifica(p_conditie BOOLEAN, p_mesaj VARCHAR2) IS
  BEGIN
    IF p_conditie IS NULL OR NOT p_conditie THEN
      RAISE_APPLICATION_ERROR(-20901, 'ESEC: ' || p_mesaj);
    END IF;
  END;
  -- comanda trebuie refuzata de trigger cu eroarea data
  PROCEDURE refuza(p_sql VARCHAR2, p_eroare NUMBER, p_mesaj VARCHAR2) IS
  BEGIN
    EXECUTE IMMEDIATE p_sql;
    verifica(FALSE, p_mesaj || ': comanda trebuia refuzata');
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE = -20901 THEN RAISE; END IF;
      verifica(SQLCODE = p_eroare, p_mesaj || ': eroarea ' || p_eroare || ' (a fost ' || SQLCODE || ')');
  END;
BEGIN
  -- obiectele lucrarii sunt valide
  SELECT COUNT(*) INTO v_nr FROM user_objects
  WHERE  object_name IN ('TRG_IMPRUMUTURI_BI', 'TRG_EXEMPLARE_STARE_AU', 'PKG_BIBLIOTECA') AND status = 'VALID';
  verifica(v_nr = 4, 'cele doua triggere, specificatia si corpul pachetului sunt valide (' || v_nr || ')');

  -- 12.2.1 triggerul completeaza datele imprumutului
  INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar)
  VALUES ((SELECT pk_exemplar FROM exemplare WHERE cod_inventar = 'BIB-0002'),
          (SELECT pk_cititor FROM cititori WHERE email = 'paul.zaharia@exemplu.ro'), 2);
  SELECT COUNT(*) INTO v_nr FROM imprumuturi
  WHERE  pk_imprumut = (SELECT MAX(pk_imprumut) FROM imprumuturi)
  AND    data_imprumut = TRUNC(SYSDATE) AND data_scadenta = TRUNC(SYSDATE) + 14;
  verifica(v_nr = 1, 'triggerul completeaza data imprumutului si scadenta (+14 zile pentru Student)');
  ROLLBACK;

  -- 12.2.1 si 12.1: triggerul refuza exemplarul casat si cititorul inactiv
  refuza('INSERT INTO imprumuturi (pk_exemplar, pk_cititor) VALUES ((SELECT pk_exemplar FROM exemplare WHERE cod_inventar = ''BIB-0003''), 1)',
         -20101, 'exemplarul casat BIB-0003');
  refuza('INSERT INTO imprumuturi (pk_exemplar, pk_cititor) VALUES ((SELECT pk_exemplar FROM exemplare WHERE cod_inventar = ''BIB-0002''), ' ||
         '(SELECT pk_cititor FROM cititori WHERE nume = ''Nistor'' AND prenume = ''Diana''))',
         -20102, 'cititoarea inactiva Nistor Diana');

  -- 12.2.2 jurnalul: o linie pentru o schimbare reala, niciuna pentru aceeasi valoare
  UPDATE exemplare SET stare = 'UZAT' WHERE cod_inventar IN ('BIB-0007', 'BIB-0008');
  UPDATE exemplare SET stare = stare  WHERE cod_inventar = 'BIB-0009';
  SELECT COUNT(*) INTO v_nr FROM istoric_stare_exemplare;
  verifica(v_nr = 2, 'jurnalul are 2 linii (' || v_nr || ')');
  ROLLBACK;
  SELECT COUNT(*) INTO v_nr FROM istoric_stare_exemplare;
  verifica(v_nr = 0, 'ROLLBACK anuleaza si jurnalul (' || v_nr || ')');

  -- 12.13 scenariul complet al pachetului
  SELECT pk_carte INTO v_carte FROM carti WHERE titlu = 'Plumb';
  verifica(pkg_biblioteca.nr_disponibile(v_carte) = 0, 'Plumb nu are exemplare disponibile');
  pkg_biblioteca.rezerva(v_carte, 'paul.zaharia@exemplu.ro');
  pkg_biblioteca.returneaza('BIB-0026');                       -- returnare cu intarziere
  SELECT COUNT(*) INTO v_nr FROM penalitati
  WHERE  pk_imprumut = (SELECT MAX(pk_imprumut) FROM imprumuturi
                        WHERE pk_exemplar = (SELECT pk_exemplar FROM exemplare WHERE cod_inventar = 'BIB-0026'))
  AND    suma > 0;
  verifica(v_nr = 1, 'returnarea intarziata emite o penalitate');
  verifica(pkg_biblioteca.nr_disponibile(v_carte) = 1, 'dupa returnare, Plumb are un exemplar disponibil');

  pkg_biblioteca.imprumuta('BIB-0026', 'paul.zaharia@exemplu.ro', 2);
  SELECT stare INTO v_txt FROM rezervari
  WHERE  pk_carte = v_carte AND pk_cititor = (SELECT pk_cititor FROM cititori WHERE email = 'paul.zaharia@exemplu.ro')
  AND    data_rezervare = TRUNC(SYSDATE);
  verifica(v_txt = 'ONORATA', 'rezervarea devine ONORATA la imprumut (' || v_txt || ')');

  SELECT i.data_scadenta INTO v_scadenta
  FROM   imprumuturi i JOIN exemplare e ON e.pk_exemplar = i.pk_exemplar
  WHERE  e.cod_inventar = 'BIB-0026' AND i.data_returnare IS NULL;
  pkg_biblioteca.prelungeste('BIB-0026', 7);
  SELECT COUNT(*) INTO v_nr
  FROM   imprumuturi i JOIN exemplare e ON e.pk_exemplar = i.pk_exemplar
  WHERE  e.cod_inventar = 'BIB-0026' AND i.data_returnare IS NULL AND i.data_scadenta = v_scadenta + 7;
  verifica(v_nr = 1, 'prelungirea muta scadenta cu 7 zile');

  pkg_biblioteca.returneaza('BIB-0026');                       -- returnare in termen
  verifica(pkg_biblioteca.nr_disponibile(v_carte) = 1, 'la final, exemplarul este din nou disponibil');
  ROLLBACK;

  -- datele de lucru au ramas neschimbate
  SELECT (SELECT COUNT(*) FROM imprumuturi) || '/' || (SELECT COUNT(*) FROM penalitati) || '/' ||
         (SELECT COUNT(*) FROM rezervari)
  INTO   v_txt FROM dual;
  verifica(v_txt = '188/34/9', 'datele dupa ROLLBACK: ' || v_txt);
END;
/
