-- =====================================================================
-- Testul lucrarii 5: exemplele ghidate (interogari pe o singura tabela)
-- dau rezultatele afisate in lectie.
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
  -- 5.2.1 carti aparute dupa 2000; prima este cea mai noua
  SELECT COUNT(*) INTO v_nr FROM carti WHERE an_aparitie > 2000;
  verifica(v_nr = 11, '11 carti dupa 2000 (sunt ' || v_nr || ')');
  SELECT titlu INTO v_txt FROM carti WHERE an_aparitie > 2000
  ORDER BY an_aparitie DESC, titlu FETCH FIRST 1 ROW ONLY;
  verifica(v_txt = 'Baze de date relaționale. Culegere de probleme', 'cea mai noua carte: ' || v_txt);

  -- 5.2.2 autori fara anul nasterii; comparatia cu NULL nu gaseste nimic
  SELECT COUNT(*) INTO v_nr FROM autori WHERE an_nastere IS NULL;
  verifica(v_nr = 13, '13 autori fara an_nastere (sunt ' || v_nr || ')');
  SELECT COUNT(*) INTO v_nr FROM autori WHERE an_nastere = NULL;
  verifica(v_nr = 0, '= NULL nu returneaza linii');

  -- 5.2.3 cautare fara diferenta de majuscule
  SELECT COUNT(*) INTO v_nr FROM carti WHERE UPPER(titlu) LIKE '%CRIM%';
  verifica(v_nr = 2, '2 titluri cu CRIM (sunt ' || v_nr || ')');
  SELECT COUNT(*) INTO v_nr FROM carti WHERE titlu LIKE '%crim%';
  verifica(v_nr = 0, 'LIKE fara UPPER este sensibil la majuscule');

  -- 5.2.4 raftul T2 si categoriile de pret
  SELECT COUNT(*), SUM(CASE WHEN pret < 50 THEN 0 WHEN pret < 200 THEN 0 ELSE 1 END)
  INTO   v_nr, v_txt FROM exemplare WHERE raft = 'T2';
  verifica(v_nr = 11 AND v_txt = '9', '11 exemplare pe T2, 9 scumpe (' || v_nr || '/' || v_txt || ')');

  -- 5.2.5 imprumuturile din martie 2026, interval semideschis
  SELECT COUNT(*), MIN(pk_imprumut) || '-' || MAX(pk_imprumut) INTO v_nr, v_txt
  FROM   imprumuturi
  WHERE  data_imprumut >= DATE '2026-03-01' AND data_imprumut < DATE '2026-04-01';
  verifica(v_nr = 15 AND v_txt = '106-120', '15 imprumuturi in martie 2026, pk 106-120 (' || v_nr || ', ' || v_txt || ')');

  -- 5.2.6 cele mai voluminoase cinci carti
  SELECT LISTAGG(nr_pagini, ',') WITHIN GROUP (ORDER BY nr_pagini DESC) INTO v_txt
  FROM  (SELECT nr_pagini FROM carti ORDER BY nr_pagini DESC FETCH FIRST 5 ROWS ONLY);
  verifica(v_txt = '1376,1312,1272,704,560', 'top 5 dupa pagini: ' || v_txt);
END;
/
