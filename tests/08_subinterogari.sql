-- =====================================================================
-- Testul lucrarii 8: subinterogari, WITH, functii analitice si
-- interogari ierarhice din exemplele ghidate.
-- =====================================================================
DECLARE
  v_nr  NUMBER;
  v_nr2 NUMBER;
  v_txt VARCHAR2(4000);
  PROCEDURE verifica(p_conditie BOOLEAN, p_mesaj VARCHAR2) IS
  BEGIN
    IF p_conditie IS NULL OR NOT p_conditie THEN
      RAISE_APPLICATION_ERROR(-20001, 'ESEC: ' || p_mesaj);
    END IF;
  END;
BEGIN
  -- 8.2.1 carti peste media numarului de pagini
  SELECT COUNT(*) INTO v_nr FROM carti WHERE nr_pagini > (SELECT AVG(nr_pagini) FROM carti);
  verifica(v_nr = 8, '8 carti peste medie (sunt ' || v_nr || ')');

  -- 8.2.2 exemplare disponibile in domeniul 4
  SELECT COUNT(*) INTO v_nr
  FROM   exemplare e JOIN carti c ON c.pk_carte = e.pk_carte
  WHERE  e.stare NOT IN ('PIERDUT', 'CASAT')
  AND    NOT EXISTS (SELECT 1 FROM imprumuturi i
                     WHERE i.pk_exemplar = e.pk_exemplar AND i.data_returnare IS NULL)
  AND    c.pk_domeniu = 4;
  verifica(v_nr = 17, '17 exemplare disponibile in domeniul 4 (sunt ' || v_nr || ')');

  -- NOT EXISTS si LEFT JOIN ... IS NULL dau acelasi rezultat (exercitiul 8.14)
  SELECT COUNT(*) INTO v_nr FROM carti c
  WHERE NOT EXISTS (SELECT 1 FROM exemplare e JOIN imprumuturi i ON i.pk_exemplar = e.pk_exemplar
                    WHERE e.pk_carte = c.pk_carte);
  SELECT COUNT(*) INTO v_nr2 FROM carti c
  LEFT JOIN (SELECT DISTINCT e.pk_carte FROM exemplare e JOIN imprumuturi i ON i.pk_exemplar = e.pk_exemplar) x
         ON x.pk_carte = c.pk_carte
  WHERE x.pk_carte IS NULL;
  verifica(v_nr = v_nr2, 'NOT EXISTS (' || v_nr || ') = LEFT JOIN IS NULL (' || v_nr2 || ')');

  -- 8.2.3 raportul pe pasi: Database System Concepts
  WITH nr_exemplare AS (SELECT pk_carte, COUNT(*) AS exemplare FROM exemplare GROUP BY pk_carte),
       statistici AS (
         SELECT e.pk_carte, COUNT(*) AS total,
                SUM(CASE WHEN i.data_returnare IS NULL THEN 1 ELSE 0 END) AS la_cititori
         FROM imprumuturi i JOIN exemplare e ON e.pk_exemplar = i.pk_exemplar
         GROUP BY e.pk_carte)
  SELECT ne.exemplare || '/' || si.la_cititori || '/' || si.total INTO v_txt
  FROM   carti c
  JOIN   nr_exemplare ne ON ne.pk_carte = c.pk_carte
  JOIN   statistici si   ON si.pk_carte = c.pk_carte
  WHERE  c.titlu = 'Database System Concepts';
  verifica(v_txt = '2/1/13', 'Database System Concepts: ' || v_txt);

  -- 8.2.4 clasamentul: doi cititori la egalitate pe locul 3, locul 4 lipseste
  -- (FETCH FIRST impreuna cu RANK intr-un SELECT INTO da ORA-44201 in PL/SQL; folosim ROW_NUMBER)
  SELECT LISTAGG(loc, ',') WITHIN GROUP (ORDER BY loc) INTO v_txt FROM (
    SELECT loc, ROW_NUMBER() OVER (ORDER BY loc, pk_cititor) AS rn FROM (
      SELECT pk_cititor, RANK() OVER (ORDER BY COUNT(*) DESC) AS loc
      FROM imprumuturi GROUP BY pk_cititor))
  WHERE rn <= 6;
  verifica(v_txt = '1,2,3,3,5,5', 'locurile din clasament: ' || v_txt);

  -- 8.2.5 LAG: zilele pe raft ale exemplarului BIB-0001
  SELECT LISTAGG(NVL(TO_CHAR(zile), '-'), ',') WITHIN GROUP (ORDER BY data_imprumut) INTO v_txt FROM (
    SELECT i.data_imprumut,
           i.data_imprumut - LAG(i.data_returnare) OVER (ORDER BY i.data_imprumut) AS zile
    FROM   imprumuturi i JOIN exemplare e ON e.pk_exemplar = i.pk_exemplar
    WHERE  e.cod_inventar = 'BIB-0001' AND i.data_returnare IS NOT NULL);
  verifica(v_txt = '-,149,91,139,61', 'zile pe raft BIB-0001: ' || v_txt);

  -- 8.2.6 arborele domeniilor: 13 noduri, 3 radacini, adancime maxima 3
  SELECT COUNT(*), MAX(LEVEL) INTO v_nr, v_nr2
  FROM   domenii
  START WITH pk_domeniu_parinte IS NULL
  CONNECT BY PRIOR pk_domeniu = pk_domeniu_parinte;
  verifica(v_nr = 13 AND v_nr2 = 3, 'arbore: 13 noduri, 3 niveluri (' || v_nr || '/' || v_nr2 || ')');
END;
/
