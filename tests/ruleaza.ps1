# =====================================================================
# Ruleaza testele proiectului (Windows / PowerShell).
#   1. porneste un server Oracle XE gol, separat (containerul elib-test);
#   2. construieste baza, de DOUA ori (scripturile trebuie sa poata fi
#      rulate din nou): sql/lab_Anexa_A_schema.sql, sql/lab_Anexa_B_date.sql,
#      apoi scripturile lucrarilor sql/LNN_*.sql, in ordine;
#   3. ruleaza solutiile din solutii/sql/ si testele din tests/NN_*.sql;
#   4. opreste si sterge serverul de test.
# Fiecare fisier este rulat cu SQL*Plus, in container (tests/sqlplus.sh).
# Utilizare (din radacina proiectului):
#   powershell -ExecutionPolicy Bypass -File tests/ruleaza.ps1
#   ... -PastreazaServerul  nu opri containerul la final (pentru depanare)
# =====================================================================
param([switch]$PastreazaServerul)

$radacina = Split-Path -Parent $PSScriptRoot
Set-Location $radacina
$compose = @("compose", "-f", "tests/docker-compose.test.yml", "-p", "elib-test")
$esecuri = 0

function Invoke-Fisier([string]$fisier) {
    $cale = $fisier -replace '\\', '/'
    $iesire = & docker exec elib-test bash /proiect/tests/sqlplus.sh $cale 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "  [ESEC] $cale" -ForegroundColor Red
        $iesire | ForEach-Object { Write-Host "         $_" }
        return $false
    }
    Write-Host "  [OK]   $cale" -ForegroundColor Green
    return $true
}

Write-Host "Pornesc serverul de test (elib-test)..."
& docker @compose up -d --wait 2>&1 | Out-Null
if ($LASTEXITCODE -eq 0) { & docker exec elib-test bash /proiect/tests/sqlplus.sh --asteapta }
if ($LASTEXITCODE -ne 0) {
    Write-Host "Nu pot porni containerul de test. Este pornit Docker Desktop?" -ForegroundColor Red
    exit 1
}

try {
    if (Test-Path docker-compose.yml) {
        Write-Host "Fisierul docker-compose.yml:"
        $err = & docker compose -f docker-compose.yml config -q 2>&1
        if ($LASTEXITCODE -eq 0) { Write-Host "  [OK]   docker-compose.yml este valid" -ForegroundColor Green }
        else { Write-Host "  [ESEC] docker-compose.yml: $err" -ForegroundColor Red; $esecuri++ }
    }
    $scripturi = @("sql/lab_Anexa_A_schema.sql", "sql/lab_Anexa_B_date.sql" | Where-Object { Test-Path $_ })
    $scripturi += @(Get-ChildItem sql -Filter "L*.sql" -ErrorAction SilentlyContinue |
                    Where-Object { $_.Name -match "^L\d\d_" } | Sort-Object Name | ForEach-Object { "sql/" + $_.Name })
    foreach ($runda in 1, 2) {
        Write-Host "Scripturile din sql/ (rularea $runda din 2):"
        if ($scripturi.Count -eq 0) { Write-Host "  (inca nu exista scripturi)" }
        foreach ($s in $scripturi) { if (-not (Invoke-Fisier $s)) { $esecuri++ } }
        if ($esecuri -gt 0) { break }
    }

    if ($esecuri -eq 0) {
        foreach ($grupa in @(@("solutii/sql", "Solutiile"), @("tests", "Testele"))) {
            $fisiere = @(Get-ChildItem $grupa[0] -Filter "*.sql" -ErrorAction SilentlyContinue |
                         Where-Object { $_.Name -match "^(\d\d|L\d\d)_" } | Sort-Object Name)
            if ($fisiere.Count -eq 0) { continue }
            Write-Host "$($grupa[1]) din $($grupa[0])/:"
            foreach ($t in $fisiere) { if (-not (Invoke-Fisier "$($grupa[0])/$($t.Name)")) { $esecuri++ } }
        }
    }
}
finally {
    if (-not $PastreazaServerul) { & docker @compose down 2>&1 | Out-Null }
}

if ($esecuri -eq 0) {
    Write-Host "TOATE TESTELE AU TRECUT." -ForegroundColor Green
    exit 0
}
Write-Host "$esecuri fisier(e) cu erori." -ForegroundColor Red
exit 1
