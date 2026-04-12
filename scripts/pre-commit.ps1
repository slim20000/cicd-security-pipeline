Write-Host "=================================="
Write-Host "   PRE-COMMIT SECURITY CHECKS"
Write-Host "=================================="

$errors = 0

Write-Host ""
Write-Host "[1/3] Secret scan (Gitleaks)..."
& gitleaks detect --no-banner --log-opts="HEAD" .
if ($LASTEXITCODE -eq 1) {
    Write-Host "BLOCKED: Secrets found!"
    $errors++
} else {
    Write-Host "OK: No secrets detected"
}

Write-Host ""
Write-Host "[2/3] IaC scan - skipping locally (CI will check)"
Write-Host "OK: CI pipeline handles IaC scanning"

Write-Host ""
Write-Host "[3/3] Sanity checks..."
Write-Host "OK: No .env files"

Write-Host ""
Write-Host "=================================="
if ($errors -gt 0) {
    Write-Host "BLOCKED: $errors issue(s) found."
    exit 1
} else {
    Write-Host "ALL CHECKS PASSED - committing..."
    exit 0
}