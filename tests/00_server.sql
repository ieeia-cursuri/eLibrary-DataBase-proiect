-- =====================================================================
-- Testul etapei 0: serverul raspunde si contul echipei are drepturile
-- din caseta "Pentru administrator" (lucrarea 1).
-- =====================================================================
DECLARE
  v_nr NUMBER;
  PROCEDURE verifica(p_conditie BOOLEAN, p_mesaj VARCHAR2) IS
  BEGIN
    IF p_conditie IS NULL OR NOT p_conditie THEN
      RAISE_APPLICATION_ERROR(-20001, 'ESEC: ' || p_mesaj);
    END IF;
  END;
BEGIN
  verifica(SYS_CONTEXT('USERENV', 'CON_NAME') = 'XEPDB1', 'conexiunea trebuie sa fie la XEPDB1');
  verifica(USER = 'BIB_6403_1', 'contul curent trebuie sa fie BIB_6403_1');

  SELECT COUNT(*) INTO v_nr FROM session_privs
  WHERE  privilege IN ('CREATE SESSION', 'CREATE TABLE', 'CREATE VIEW', 'CREATE SEQUENCE',
                       'CREATE PROCEDURE', 'CREATE TRIGGER', 'CREATE SYNONYM', 'CREATE MATERIALIZED VIEW');
  verifica(v_nr = 8, 'contul trebuie sa aiba cele 8 drepturi de sistem (are ' || v_nr || ')');

  SELECT COUNT(*) INTO v_nr FROM user_ts_quotas WHERE tablespace_name = 'USERS';
  verifica(v_nr = 1, 'contul trebuie sa aiba cota pe tablespace-ul USERS');
END;
/
