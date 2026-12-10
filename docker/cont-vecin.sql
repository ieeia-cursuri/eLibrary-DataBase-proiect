-- Contul echipei vecine, pentru exercitiile cu drepturi de acces (Lucrarea 10).
-- La laborator, echipa vecina exista deja; acasa, administratorul o creeaza cu
-- acest script, conectat ca SYSTEM (sau SYS) la serviciul XEPDB1.
CREATE USER bib_6403_2 IDENTIFIED BY "Bib6403_2"
  DEFAULT TABLESPACE users QUOTA 200M ON users;

GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE,
      CREATE PROCEDURE, CREATE TRIGGER, CREATE SYNONYM, CREATE MATERIALIZED VIEW
  TO bib_6403_2;
GRANT SELECT_CATALOG_ROLE TO bib_6403_2;
