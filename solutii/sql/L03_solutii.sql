-- =====================================================================
-- Solutiile exercitiilor din Lucrarea 3 care se pot rula pe schema din
-- Anexa A. Exercitiile 3.1-3.4, 3.7-3.10, 3.13 sunt chiar Anexa A;
-- 3.11 si 3.14 produc intentionat erori (vezi solutii/03-*.md).
-- =====================================================================

-- 3.5
SELECT t.table_name, COUNT(c.column_name) AS nr_coloane
FROM   user_tables t
JOIN   user_tab_columns c ON c.table_name = t.table_name
GROUP  BY t.table_name
ORDER  BY t.table_name;

-- 3.6
INSERT INTO edituri (denumire, oras) VALUES ('Editura Test', 'Iași');
SELECT denumire, oras, tara FROM edituri WHERE denumire = 'Editura Test';
ROLLBACK;

-- 3.12
ALTER TABLE edituri ADD (website VARCHAR2(200));
ALTER TABLE edituri RENAME COLUMN website TO site_web;
ALTER TABLE edituri DROP COLUMN site_web;

-- 3.15 cheile straine fara index pe prima pozitie
SELECT cc.table_name, cc.column_name, c.constraint_name
FROM   user_constraints c
JOIN   user_cons_columns cc ON cc.constraint_name = c.constraint_name
WHERE  c.constraint_type = 'R'
AND    NOT EXISTS (SELECT 1
                   FROM   user_ind_columns ic
                   WHERE  ic.table_name = cc.table_name
                   AND    ic.column_name = cc.column_name
                   AND    ic.column_position = 1)
ORDER  BY cc.table_name;

-- 3.16
COMMENT ON TABLE  exemplare IS 'Exemplarele fizice ale cărților';
COMMENT ON COLUMN exemplare.stare IS 'NOU, BUN, UZAT, DETERIORAT, PIERDUT, CASAT';
COMMENT ON COLUMN cititori.activ IS 'D = activ, N = inactiv';
COMMENT ON COLUMN carti_autori.ordine IS 'Poziția autorului pe copertă';

SELECT table_name, comments FROM user_tab_comments WHERE comments IS NOT NULL;
SELECT table_name, column_name, comments FROM user_col_comments WHERE comments IS NOT NULL;
