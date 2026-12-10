-- =====================================================================
-- Testul lucrarii 7: rapoartele cu functii de grup din exemplele ghidate
-- dau valorile afisate in lectie.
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
  -- 7.2.1 cartea cu cele mai multe exemplare; COUNT(coloana) da 0 pentru cartea fara exemplare
  SELECT c.titlu || '=' || COUNT(e.pk_exemplar) INTO v_txt
  FROM   carti c LEFT JOIN exemplare e ON e.pk_carte = c.pk_carte
  GROUP  BY c.pk_carte, c.titlu
  ORDER  BY COUNT(e.pk_exemplar) DESC, c.titlu FETCH FIRST 1 ROW ONLY;
  verifica(v_txt = 'Ion=4', 'cartea cu cele mai multe exemplare: ' || v_txt);
  SELECT COUNT(*) INTO v_nr FROM (
    SELECT c.pk_carte FROM carti c LEFT JOIN exemplare e ON e.pk_carte = c.pk_carte
    GROUP BY c.pk_carte HAVING COUNT(e.pk_exemplar) = 0);
  verifica(v_nr = 1, 'o carte fara exemplare (sunt ' || v_nr || ')');

  -- 7.2.2 cele mai imprumutate carti; pe locul 5 sunt doua carti la egalitate
  SELECT LISTAGG(nr, ',') WITHIN GROUP (ORDER BY nr DESC) INTO v_txt FROM (
    SELECT COUNT(*) AS nr
    FROM   imprumuturi i JOIN exemplare e ON e.pk_exemplar = i.pk_exemplar
    GROUP  BY e.pk_carte
    ORDER  BY nr DESC FETCH FIRST 5 ROWS WITH TIES);
  verifica(v_txt = '21,18,17,14,13,13', 'primele 5 cu egalitati: ' || v_txt);

  -- 7.2.3 carti cu mai multi autori
  SELECT LISTAGG(a.nume, ', ') WITHIN GROUP (ORDER BY ca.ordine) INTO v_txt
  FROM   carti c
  JOIN   carti_autori ca ON ca.pk_carte = c.pk_carte
  JOIN   autori a        ON a.pk_autor = ca.pk_autor
  WHERE  c.titlu = 'Introduction to Algorithms';
  verifica(v_txt = 'Cormen, Leiserson, Rivest, Stein', 'autorii CLRS: ' || v_txt);
  SELECT COUNT(*) INTO v_nr FROM (SELECT pk_carte FROM carti_autori GROUP BY pk_carte HAVING COUNT(*) > 1);
  verifica(v_nr = 6, '6 carti cu mai multi autori (sunt ' || v_nr || ')');

  -- 7.2.4 statistici pentru categoria Student
  SELECT COUNT(*) || '/' || TO_CHAR(ROUND(AVG(i.data_returnare - i.data_imprumut), 1), 'FM990.0') || '/' ||
         SUM(CASE WHEN i.data_returnare > i.data_scadenta THEN 1 ELSE 0 END)
  INTO   v_txt
  FROM   imprumuturi i
  JOIN   cititori ci            ON ci.pk_cititor = i.pk_cititor
  JOIN   categorii_cititori cat ON cat.pk_categorie = ci.pk_categorie
  WHERE  i.data_returnare IS NOT NULL AND cat.denumire = 'Student';
  verifica(v_txt = '105/10.4/16', 'statistica Student: ' || v_txt);

  -- 7.2.5 HAVING: doi cititori cu cel putin 15 imprumuturi
  SELECT COUNT(*) INTO v_nr FROM (SELECT pk_cititor FROM imprumuturi GROUP BY pk_cititor HAVING COUNT(*) >= 15);
  verifica(v_nr = 2, '2 cititori cu >= 15 imprumuturi (sunt ' || v_nr || ')');

  -- 7.2.6 ROLLUP: 10 linii, totalul general 168
  SELECT COUNT(*), MAX(nr) INTO v_nr, v_txt FROM (
    SELECT COUNT(*) AS nr FROM imprumuturi WHERE data_imprumut < DATE '2026-10-01'
    GROUP BY ROLLUP (EXTRACT(YEAR FROM data_imprumut), TO_CHAR(data_imprumut, 'Q')));
  verifica(v_nr = 10 AND v_txt = '168', 'ROLLUP: 10 linii, total 168 (' || v_nr || '/' || v_txt || ')');
END;
/
