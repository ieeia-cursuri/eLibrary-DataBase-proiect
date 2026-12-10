-- =====================================================================
-- Lucrarea 12. Triggere, pachete si proiectul final
-- Exemplele ghidate ale lucrarii, in ordinea din lectie (docs/12-triggere-pachete.md).
-- Triggerele, jurnalul si specificatia pachetului raman in schema; modificarile
-- demonstrative se anuleaza. Scriptul poate fi rulat din nou.
-- Corpul pachetului (proiectul final) este in solutiile 12.10-12.12.
-- =====================================================================

-- 12.2.1 Valori implicite inteligente si validare
CREATE OR REPLACE TRIGGER trg_imprumuturi_bi
BEFORE INSERT ON imprumuturi
FOR EACH ROW
DECLARE
  v_stare  exemplare.stare%TYPE;
  v_activ  cititori.activ%TYPE;
  v_zile   categorii_cititori.zile_imprumut%TYPE;
BEGIN
  SELECT stare INTO v_stare FROM exemplare WHERE pk_exemplar = :NEW.pk_exemplar;
  IF v_stare IN ('PIERDUT', 'CASAT', 'DETERIORAT') THEN
    RAISE_APPLICATION_ERROR(-20101, 'Exemplarul nu poate fi împrumutat (stare: ' || v_stare || ').');
  END IF;

  SELECT c.activ, cat.zile_imprumut
  INTO   v_activ, v_zile
  FROM   cititori c
  JOIN   categorii_cititori cat ON cat.pk_categorie = c.pk_categorie
  WHERE  c.pk_cititor = :NEW.pk_cititor;
  IF v_activ = 'N' THEN
    RAISE_APPLICATION_ERROR(-20102, 'Cititorul este inactiv.');
  END IF;

  :NEW.data_imprumut := NVL(:NEW.data_imprumut, TRUNC(SYSDATE));
  :NEW.data_scadenta := NVL(:NEW.data_scadenta, :NEW.data_imprumut + v_zile);
END;
/

INSERT INTO imprumuturi (pk_exemplar, pk_cititor, pk_bibliotecar)
VALUES ((SELECT pk_exemplar FROM exemplare WHERE cod_inventar = 'BIB-0002'),
        (SELECT pk_cititor FROM cititori WHERE email = 'paul.zaharia@exemplu.ro'), 2);

SELECT data_imprumut, data_scadenta FROM imprumuturi WHERE pk_imprumut = (SELECT MAX(pk_imprumut) FROM imprumuturi);
ROLLBACK;

-- 12.2.2 Jurnalul modificarilor de stare
-- (tabela se sterge daca a ramas de la o rulare anterioara)
BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE istoric_stare_exemplare PURGE';
EXCEPTION
  WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

CREATE TABLE istoric_stare_exemplare (
  pk_istoric  NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  pk_exemplar NUMBER       NOT NULL,
  stare_veche VARCHAR2(12),
  stare_noua  VARCHAR2(12),
  utilizator  VARCHAR2(128) DEFAULT USER NOT NULL,
  moment      TIMESTAMP     DEFAULT SYSTIMESTAMP NOT NULL
);

CREATE OR REPLACE TRIGGER trg_exemplare_stare_au
AFTER UPDATE OF stare ON exemplare
FOR EACH ROW
WHEN (NEW.stare <> OLD.stare)
BEGIN
  INSERT INTO istoric_stare_exemplare (pk_exemplar, stare_veche, stare_noua)
  VALUES (:NEW.pk_exemplar, :OLD.stare, :NEW.stare);
END;
/

UPDATE exemplare SET stare = 'UZAT' WHERE cod_inventar IN ('BIB-0007', 'BIB-0008');
SELECT * FROM istoric_stare_exemplare;

-- anulam schimbarea starii (si linia din jurnal) inainte de urmatorul DDL,
-- care ar confirma tranzactia
ROLLBACK;

-- 12.2.3 Specificatia pachetului bibliotecii
CREATE OR REPLACE PACKAGE pkg_biblioteca AS
  -- interogări
  FUNCTION nr_disponibile (p_pk_carte IN NUMBER) RETURN NUMBER;
  FUNCTION calificativ    (p_pk_cititor IN NUMBER) RETURN VARCHAR2;
  FUNCTION poate_imprumuta(p_pk_cititor IN NUMBER) RETURN VARCHAR2;   -- 'DA' sau motivul refuzului

  -- operații
  PROCEDURE imprumuta  (p_cod_inventar IN VARCHAR2, p_email IN VARCHAR2, p_pk_bibliotecar IN NUMBER);
  PROCEDURE returneaza (p_cod_inventar IN VARCHAR2);
  PROCEDURE prelungeste(p_cod_inventar IN VARCHAR2, p_zile IN NUMBER DEFAULT 7);
  PROCEDURE rezerva    (p_pk_carte IN NUMBER, p_email IN VARCHAR2);
END pkg_biblioteca;
/
