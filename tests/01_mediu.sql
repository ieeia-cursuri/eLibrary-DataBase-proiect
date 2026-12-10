-- =====================================================================
-- Testul lucrarii 1: contul echipei este deschis, are cota de 200 MB,
-- iar tabela de proba din exercitiul 1.10 nu a ramas in cont.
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
  SELECT COUNT(*) INTO v_nr FROM user_users WHERE account_status = 'OPEN' AND default_tablespace = 'USERS';
  verifica(v_nr = 1, 'contul trebuie sa fie deschis, cu tablespace-ul implicit USERS');

  SELECT COUNT(*) INTO v_nr FROM user_ts_quotas WHERE tablespace_name = 'USERS' AND max_bytes = 200 * 1024 * 1024;
  verifica(v_nr = 1, 'cota pe USERS trebuie sa fie 200 MB');

  SELECT COUNT(*) INTO v_nr FROM user_tables WHERE table_name = 'TEST_L1';
  verifica(v_nr = 0, 'tabela de proba TEST_L1 (exercitiul 1.10) trebuie stearsa la final');
END;
/
