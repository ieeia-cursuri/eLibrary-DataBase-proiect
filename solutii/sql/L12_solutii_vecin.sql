-- =====================================================================
-- Solutia 12.14, partea echipei vecine (contul bib_6403_2).
-- Se ruleaza dupa L12_solutii.sql (contul bib_6403_1), care acorda EXECUTE pe pachet.
-- In solutie, imprumutul se confirma cu COMMIT; aici se anuleaza, ca datele
-- de lucru sa ramana neschimbate.
-- =====================================================================

-- 12.14
-- fara drept pe tabele: ORA-00942
BEGIN
  EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM bib_6403_1.imprumuturi';
  RAISE_APPLICATION_ERROR(-20999, 'ESEC: tabela trebuia sa fie inaccesibila');
EXCEPTION
  WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

-- prin pachet, imprumutul reuseste
EXEC bib_6403_1.pkg_biblioteca.imprumuta('BIB-0002', 'paul.zaharia@exemplu.ro', 2)

ROLLBACK;
