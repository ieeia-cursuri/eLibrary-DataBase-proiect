-- =====================================================================
-- Lucrarea 10, exemplul 10.2.4: partea echipei vecine.
-- Se ruleaza in contul bib_6403_2, DUPA sql/L10_vederi.sql (rulat in
-- contul bib_6403_1, care acorda dreptul). Scriptul poate fi rulat din nou.
-- =====================================================================
SET SERVEROUTPUT ON

-- 10.2.4 Drepturi de acces intre echipe (in contul bib_6403_2)
SELECT titlu, disponibile FROM bib_6403_1.v_catalog WHERE disponibile > 0 ORDER BY titlu;

-- fara drept pe tabela: ORA-00942 (blocul afiseaza eroarea, ca scriptul sa continue)
BEGIN
  EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM bib_6403_1.cititori';
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/

CREATE OR REPLACE SYNONYM catalog_colegi FOR bib_6403_1.v_catalog;

SELECT COUNT(*) FROM catalog_colegi;
