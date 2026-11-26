
$ErrorActionPreference = "Stop"

$StartTime = Get-Date

$env:GCP_PROJECT_ID = "laundry-analytics-poc"
$env:GCS_BUCKET_NAME = "laundry-analytics-poc-landing"

Push-Location $PSScriptRoot

try {

    $Python = Join-Path $PSScriptRoot ".venv\Scripts\python.exe"
    $Dbt = Join-Path $PSScriptRoot ".venv\Scripts\dbt.exe"

    Write-Host "===================================="
    Write-Host "LAUNDRY ANALYTICS PIPELINE"
    Write-Host "Started: $StartTime"
    Write-Host "===================================="

    Write-Host "[1/4] Running data ingestion..."

    & $Python ingestion/load_data.py

    if ($LASTEXITCODE -ne 0) {
        throw "Data ingestion failed."
    }

    Set-Location dbt_laundry

    Write-Host "[2/4] Validating source freshness..."

    & $Dbt source freshness

    if ($LASTEXITCODE -ne 0) {
        throw "Source freshness validation failed."
    }

    Write-Host "[3/4] Running models and tests..."

    & $Dbt build

    if ($LASTEXITCODE -ne 0) {
        throw "Data transformation or quality validation failed."
    }

    Write-Host "[4/4] Generating documentation..."

    & $Dbt docs generate

    if ($LASTEXITCODE -ne 0) {
        throw "Documentation generation failed."
    }

    $Duration = (Get-Date) - $StartTime

    Write-Host "===================================="
    Write-Host "PIPELINE COMPLETED SUCCESSFULLY" -ForegroundColor Green
    Write-Host "Duration: $($Duration.TotalSeconds) seconds"
    Write-Host "===================================="

}
catch {

    Write-Host "PIPELINE FAILED: $_" -ForegroundColor Red
    exit 1

}
finally {

    Pop-Location

}
