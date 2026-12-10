-- =====================================================================
-- Lucrarea 3. Crearea tabelelor si a constrangerilor
-- Verificarea structurii, dupa rularea scriptului din Anexa A
-- (sql/lab_Anexa_A_schema.sql). Se ruleaza cu F5.
-- =====================================================================

-- 3.2.4 Structura unei tabele si constrangerile ei
DESC carti

SELECT constraint_name, constraint_type, search_condition, r_constraint_name
FROM   user_constraints
WHERE  table_name = 'CARTI'
ORDER  BY constraint_type, constraint_name;

-- tabelele contului, cu numarul de coloane (exercitiul 3.5)
SELECT t.table_name, COUNT(c.column_name) AS nr_coloane
FROM   user_tables t
JOIN   user_tab_columns c ON c.table_name = t.table_name
GROUP  BY t.table_name
ORDER  BY t.table_name;
