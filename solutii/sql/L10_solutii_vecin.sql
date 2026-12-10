-- =====================================================================
-- Solutiile 10.10 si 10.11, partea echipei vecine (contul bib_6403_2).
-- Se ruleaza dupa L10_solutii.sql (contul bib_6403_1), care acorda drepturile.
-- Rezervarea de test se anuleaza (ROLLBACK), ca datele de lucru sa ramana neschimbate.
-- =====================================================================

-- 10.10
SELECT COUNT(*) FROM bib_6403_1.v_catalog;

INSERT INTO bib_6403_1.rezervari (pk_carte, pk_cititor, data_rezervare, stare)
VALUES (5, 3, TRUNC(SYSDATE), 'ACTIVA');

SELECT COUNT(*) FROM bib_6403_1.rezervari WHERE data_rezervare = TRUNC(SYSDATE);

ROLLBACK;
