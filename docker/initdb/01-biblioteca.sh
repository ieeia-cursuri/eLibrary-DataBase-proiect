#!/bin/bash
# Prima pornire a containerului: contul echipei si, daca exista deja in sql/,
# schema (Anexa A, Lucrarea 3) si datele de lucru (Anexa B, Lucrarea 4).
set -e
export NLS_LANG=.AL32UTF8   # diacriticele din scripturi ajung corect in baza

# 1. contul echipei si contul echipei vecine (Lucrarea 10), in baza conectabila XEPDB1 (ca administrator)
sqlplus -s / as sysdba <<SQL
WHENEVER SQLERROR EXIT FAILURE
ALTER SESSION SET CONTAINER = XEPDB1;
@/docker/cont-echipa.sql
@/docker/cont-vecin.sql
SQL

# 2. schema si datele, in contul echipei. SQL*Plus nu recunoaste ";" urmat de un
#    comentariu ("...); -- 1") ca sfarsit de comanda, deci comentariile de la
#    sfarsitul liniilor se elimina inainte de rulare (SQL Developer nu are aceasta problema).
for f in /sql/lab_Anexa_A_schema.sql /sql/lab_Anexa_B_date.sql; do
  [ -f "$f" ] || continue
  echo "Rulez $f"
  { echo "WHENEVER SQLERROR EXIT FAILURE"; echo "SET FEEDBACK OFF"; sed -E "s/;[[:space:]]*--[^']*$/;/" "$f"; echo "EXIT"; } \
    | sqlplus -s bib_6403_1/Bib6403_1@//localhost/XEPDB1
done
