#!/usr/bin/env bash
# =====================================================================
# Ruleaza testele proiectului (Linux / macOS / Git Bash / GitHub Actions).
# Face exact ce face tests/ruleaza.ps1:
#   1. porneste un server Oracle XE gol, separat (containerul elib-test);
#   2. construieste baza, de DOUA ori (scripturile trebuie sa poata fi
#      rulate din nou): sql/lab_Anexa_A_schema.sql, sql/lab_Anexa_B_date.sql,
#      apoi scripturile lucrarilor sql/LNN_*.sql, in ordine;
#   3. ruleaza solutiile din solutii/sql/ si testele din tests/NN_*.sql;
#   4. opreste si sterge serverul de test.
# Utilizare (din radacina proiectului):
#   bash tests/ruleaza.sh [--pastreaza-serverul]
# =====================================================================
set -u
cd "$(dirname "$0")/.."

PASTREAZA=0
for a in "$@"; do [ "$a" = "--pastreaza-serverul" ] && PASTREAZA=1; done

COMPOSE=(docker compose -f tests/docker-compose.test.yml -p elib-test)
ESECURI=0

ruleaza() {   # $1 = calea fisierului, relativa la radacina proiectului
  local iesire
  if iesire=$(MSYS_NO_PATHCONV=1 docker exec elib-test bash /proiect/tests/sqlplus.sh "$1" 2>&1); then
    echo "  [OK]   $1"
    return 0
  fi
  echo "  [ESEC] $1"
  echo "$iesire" | sed 's/^/         /'
  return 1
}

oprire() { [ "$PASTREAZA" -eq 1 ] || "${COMPOSE[@]}" down >/dev/null 2>&1; }
trap oprire EXIT

echo "Pornesc serverul de test (elib-test)..."
if ! "${COMPOSE[@]}" up -d --wait >/dev/null 2>&1 || \
   ! MSYS_NO_PATHCONV=1 docker exec elib-test bash /proiect/tests/sqlplus.sh --asteapta; then
  echo "Nu pot porni containerul de test. Este pornit Docker?"
  exit 1
fi

if [ -f docker-compose.yml ]; then
  echo "Fisierul docker-compose.yml:"
  if err=$(docker compose -f docker-compose.yml config -q 2>&1); then
    echo "  [OK]   docker-compose.yml este valid"
  else
    echo "  [ESEC] docker-compose.yml: $err"; ESECURI=$((ESECURI + 1))
  fi
fi

shopt -s nullglob
SCRIPTURI=()
for s in sql/lab_Anexa_A_schema.sql sql/lab_Anexa_B_date.sql; do [ -f "$s" ] && SCRIPTURI+=("$s"); done
for s in sql/L[0-9][0-9]_*.sql; do SCRIPTURI+=("$s"); done
for runda in 1 2; do
  echo "Scripturile din sql/ (rularea $runda din 2):"
  [ ${#SCRIPTURI[@]} -eq 0 ] && echo "  (inca nu exista scripturi)"
  for s in "${SCRIPTURI[@]}"; do ruleaza "$s" || ESECURI=$((ESECURI + 1)); done
  [ "$ESECURI" -gt 0 ] && break
done

if [ "$ESECURI" -eq 0 ]; then
  for grupa in "solutii/sql:Solutiile" "tests:Testele"; do
    dir=${grupa%%:*}; titlu=${grupa#*:}
    FISIERE=("$dir"/[0-9][0-9]_*.sql "$dir"/L[0-9][0-9]_*.sql)
    [ ${#FISIERE[@]} -eq 0 ] && continue
    echo "$titlu din $dir/:"
    for t in "${FISIERE[@]}"; do ruleaza "$t" || ESECURI=$((ESECURI + 1)); done
  done
fi

if [ "$ESECURI" -eq 0 ]; then
  echo "TOATE TESTELE AU TRECUT."
  exit 0
fi
echo "$ESECURI fisier(e) cu erori."
exit 1
