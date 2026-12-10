#!/bin/bash
# =====================================================================
# Ruleaza UN fisier SQL in containerul de test, cu contul echipei.
# Se apeleaza din tests/ruleaza.ps1 / tests/ruleaza.sh:
#   docker exec elib-test bash /proiect/tests/sqlplus.sh <fisier>
#   docker exec elib-test bash /proiect/tests/sqlplus.sh --asteapta
# Fisierul esueaza daca:
#   * o comanda da o eroare ORA- (WHENEVER SQLERROR);
#   * SQL*Plus nu intelege o comanda (SP2-);
#   * un obiect PL/SQL se compileaza cu erori ("Warning: ... with compilation errors").
# =====================================================================
export NLS_LANG=.AL32UTF8
CONT='bib_6403_1/Bib6403_1@//localhost/XEPDB1'

if [ "$1" = "--asteapta" ]; then
  # asteapta (cel mult 3 minute) pana cand contul echipei se poate conecta
  for i in $(seq 1 90); do
    if echo "SELECT 1 FROM dual;" | sqlplus -s -L "$CONT" >/dev/null 2>&1; then exit 0; fi
    sleep 2
  done
  echo "Contul bib_6403_1 nu se poate conecta."; exit 1
fi

f="/proiect/$1"
# fisierele *_vecin.sql se ruleaza in contul echipei vecine (Lucrarea 10)
case "$1" in *_vecin.sql) CONT='bib_6403_2/Bib6403_2@//localhost/XEPDB1' ;; esac
[ -f "$f" ] || { echo "Nu exista fisierul $1"; exit 1; }
# SQL*Plus nu recunoaste ";" urmat de un comentariu pe acelasi rand
# ("...); -- 1"): comentariul de la final de rand se elimina inainte de rulare.
iesire=$({
  echo "WHENEVER SQLERROR EXIT FAILURE ROLLBACK"
  echo "SET FEEDBACK OFF"
  echo "SET DEFINE OFF"
  echo "SET SERVEROUTPUT ON"
  sed -E "s/;[[:space:]]*--[^']*$/;/" "$f"
  echo
  echo "EXIT"
} | sqlplus -s -L "$CONT" 2>&1)
cod=$?
if [ $cod -ne 0 ] || echo "$iesire" | grep -qE '^SP2-|with compilation errors'; then
  echo "$iesire" | grep -vE '^\s*$' | tail -n 40
  exit 1
fi
exit 0
