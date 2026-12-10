-- =====================================================================
-- Testul lucrarii 3: cele 12 tabele din Anexa A, cu constrangerile
-- numite explicit, si comportamentul constrangerilor la date gresite.
-- =====================================================================
DECLARE
  v_nr  NUMBER;
  v_dom NUMBER;
  PROCEDURE verifica(p_conditie BOOLEAN, p_mesaj VARCHAR2) IS
  BEGIN
    IF p_conditie IS NULL OR NOT p_conditie THEN
      RAISE_APPLICATION_ERROR(-20001, 'ESEC: ' || p_mesaj);
    END IF;
  END;
  -- comanda trebuie refuzata cu eroarea p_cod (ex. -1 = ORA-00001)
  PROCEDURE refuza(p_sql VARCHAR2, p_cod NUMBER, p_mesaj VARCHAR2) IS
  BEGIN
    EXECUTE IMMEDIATE p_sql;
    RAISE_APPLICATION_ERROR(-20001, 'ESEC: comanda trebuia refuzata - ' || p_mesaj);
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE = -20001 THEN RAISE; END IF;
      verifica(SQLCODE = p_cod, p_mesaj || ': se astepta ' || p_cod || ', s-a primit ' || SQLERRM);
  END;
BEGIN
  SELECT COUNT(*) INTO v_nr FROM user_tables
  WHERE  table_name IN ('DOMENII', 'EDITURI', 'AUTORI', 'CARTI', 'CARTI_AUTORI', 'EXEMPLARE',
                        'CATEGORII_CITITORI', 'CITITORI', 'BIBLIOTECARI', 'IMPRUMUTURI', 'REZERVARI', 'PENALITATI');
  verifica(v_nr = 12, 'trebuie sa existe cele 12 tabele ale bazei BIBLIOTECA (sunt ' || v_nr || ')');

  -- cheile (P, U, R) ale celor 12 tabele au nume explicite, nu SYS_C... (NOT NULL,
  -- vederile WITH CHECK OPTION din Lucrarea 10 si jurnalul din Lucrarea 12 pot avea nume generate)
  SELECT COUNT(*) INTO v_nr FROM user_constraints
  WHERE  constraint_name LIKE 'SYS\_C%' ESCAPE '\' AND constraint_type IN ('P', 'U', 'R')
  AND    table_name IN ('DOMENII', 'EDITURI', 'AUTORI', 'CARTI', 'CARTI_AUTORI', 'EXEMPLARE',
                        'CATEGORII_CITITORI', 'CITITORI', 'BIBLIOTECARI', 'IMPRUMUTURI', 'REZERVARI', 'PENALITATI');
  verifica(v_nr = 0, 'cheile si constrangerile UNIQUE trebuie sa aiba nume explicite');

  SELECT COUNT(*) INTO v_nr FROM user_constraints WHERE constraint_type = 'R';
  verifica(v_nr = 14, 'schema trebuie sa aiba 14 chei straine (are ' || v_nr || ')');

  -- fiecare cheie straina are un index care incepe cu coloana ei (exercitiul 3.15)
  SELECT COUNT(*) INTO v_nr
  FROM   user_constraints c JOIN user_cons_columns cc ON cc.constraint_name = c.constraint_name
  WHERE  c.constraint_type = 'R'
  AND    NOT EXISTS (SELECT 1 FROM user_ind_columns ic
                     WHERE ic.table_name = cc.table_name AND ic.column_name = cc.column_name
                     AND   ic.column_position = 1);
  verifica(v_nr = 0, 'toate cheile straine trebuie sa aiba index');

  -- valoarea implicita a tarii unei edituri
  INSERT INTO edituri (denumire) VALUES ('Editura de test L03');
  SELECT COUNT(*) INTO v_nr FROM edituri WHERE denumire = 'Editura de test L03' AND tara = 'România';
  verifica(v_nr = 1, 'tara implicita a unei edituri trebuie sa fie Romania');

  INSERT INTO domenii (cod_domeniu, denumire) VALUES ('TST03', 'Domeniu de test')
  RETURNING pk_domeniu INTO v_dom;
  refuza('INSERT INTO domenii (cod_domeniu, denumire) VALUES (''TST03'', ''Dublura'')', -1, 'cod de domeniu duplicat');
  refuza('INSERT INTO carti (titlu, pk_domeniu, an_aparitie) VALUES (''Din viitor'', ' || v_dom || ', 2500)', -2290, 'an de aparitie 2500');
  refuza('INSERT INTO carti (titlu, pk_domeniu) VALUES (''Fara domeniu'', -1)', -2291, 'domeniu inexistent');
  refuza('INSERT INTO carti (titlu) VALUES (''Fara domeniu'')', -1400, 'domeniu lipsa');
  refuza('INSERT INTO exemplare (cod_inventar, pk_carte, stare) VALUES (''X'', -1, ''VECHI'')', -2290, 'stare necunoscuta');
  refuza('INSERT INTO autori (nume, an_nastere, an_deces) VALUES (''X'', 1900, 1850)', -2290, 'decesul inaintea nasterii');
  -- exemplar si cititor existente: triggerul din Lucrarea 12 le citeste inaintea constrangerilor
  refuza('INSERT INTO imprumuturi (pk_exemplar, pk_cititor, data_imprumut, data_scadenta) ' ||
         'VALUES (2, 1, DATE ''2026-11-15'', DATE ''2026-11-01'')', -2290, 'scadenta inaintea imprumutului');
  refuza('INSERT INTO rezervari (pk_carte, pk_cititor, data_rezervare, stare) ' ||
         'VALUES (-1, -1, SYSDATE, ''NOUA'')', -2290, 'stare de rezervare necunoscuta');
  refuza('INSERT INTO penalitati (pk_imprumut, suma, data_emitere) VALUES (-1, 0, SYSDATE)', -2290, 'penalitate de 0 lei');
  ROLLBACK;
END;
/
