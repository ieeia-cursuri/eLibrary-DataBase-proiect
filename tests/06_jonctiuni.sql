-- =====================================================================
-- Testul lucrarii 6: jonctiunile din exemplele ghidate dau numarul de
-- linii din lectie, iar cazurile "ce lipseste" sunt cele asteptate.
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
  -- 6.2.1 jonctiunea interna pierde cartea fara editura
  SELECT COUNT(*) INTO v_nr
  FROM   carti c
  JOIN   edituri e ON e.pk_editura = c.pk_editura
  JOIN   domenii d ON d.pk_domeniu = c.pk_domeniu;
  verifica(v_nr = 28, 'jonctiunea interna carti-edituri-domenii: 28 linii (sunt ' || v_nr || ')');
  SELECT titlu INTO v_txt FROM carti WHERE pk_editura IS NULL;
  verifica(v_txt = 'SQL Performance Explained', 'cartea fara editura: ' || v_txt);

  -- 6.2.2 jonctiunea externa le pastreaza pe toate
  SELECT COUNT(*) INTO v_nr FROM carti c LEFT JOIN edituri e ON e.pk_editura = c.pk_editura;
  verifica(v_nr = 29, 'LEFT JOIN pastreaza toate cele 29 de carti (sunt ' || v_nr || ')');

  -- 6.2.3 carti si autori, domeniile 12 si 13
  SELECT COUNT(*) INTO v_nr
  FROM   carti c
  JOIN   carti_autori ca ON ca.pk_carte = c.pk_carte
  JOIN   autori a        ON a.pk_autor  = ca.pk_autor
  WHERE  c.pk_domeniu IN (12, 13);
  verifica(v_nr = 14, 'carti-autori in domeniile 12 si 13: 14 linii (sunt ' || v_nr || ')');

  -- 6.2.4 fisa imprumuturilor din iunie 2026
  SELECT COUNT(*) INTO v_nr
  FROM   imprumuturi i
  JOIN   cititori ci  ON ci.pk_cititor  = i.pk_cititor
  JOIN   exemplare ex ON ex.pk_exemplar = i.pk_exemplar
  JOIN   carti c      ON c.pk_carte     = ex.pk_carte
  LEFT JOIN bibliotecari b ON b.pk_bibliotecar = i.pk_bibliotecar
  WHERE  i.data_imprumut >= DATE '2026-06-01' AND i.data_imprumut < DATE '2026-07-01';
  verifica(v_nr = 10, 'imprumuturile din iunie 2026: 10 (sunt ' || v_nr || ')');

  -- 6.2.5 un singur autor fara carti
  SELECT COUNT(*) INTO v_nr
  FROM   autori a LEFT JOIN carti_autori ca ON ca.pk_autor = a.pk_autor
  WHERE  ca.pk_autor IS NULL;
  verifica(v_nr = 1, 'un autor fara carti (sunt ' || v_nr || ')');

  -- 6.2.6 auto-jonctiunea pe domenii: 3 domenii radacina
  SELECT COUNT(*), SUM(CASE WHEN p.pk_domeniu IS NULL THEN 1 ELSE 0 END) INTO v_nr, v_txt
  FROM   domenii d LEFT JOIN domenii p ON p.pk_domeniu = d.pk_domeniu_parinte;
  verifica(v_nr = 13 AND v_txt = '3', '13 domenii, 3 fara parinte (' || v_nr || '/' || v_txt || ')');

  -- 6.2.7 operatori pe multimi
  SELECT COUNT(*) INTO v_nr FROM (SELECT pk_cititor FROM imprumuturi INTERSECT SELECT pk_cititor FROM rezervari);
  verifica(v_nr = 9, 'INTERSECT imprumuturi-rezervari: 9 cititori (sunt ' || v_nr || ')');
  SELECT COUNT(*) INTO v_nr FROM (SELECT pk_cititor FROM rezervari MINUS SELECT pk_cititor FROM imprumuturi);
  verifica(v_nr = 0, 'niciun cititor cu rezervari si fara imprumuturi (sunt ' || v_nr || ')');

  -- capcana: produsul cartezian
  SELECT COUNT(*) INTO v_nr FROM carti, exemplare;
  verifica(v_nr = 1624, 'produsul cartezian carti x exemplare: 1624 (sunt ' || v_nr || ')');
END;
/
