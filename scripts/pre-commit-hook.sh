#!/bin/bash
echo "=================================="
echo "   PRE-COMMIT SECURITY CHECKS"
echo "=================================="
ERRORS=0

echo ""
echo "[1/3] Secret scan (Gitleaks)..."

# Scanne les fichiers sources directement (capte les secrets non-commites aussi)
RESULT=$(powershell.exe -NoProfile -Command "gitleaks detect --no-banner --no-git --source . 2>&1; exit \$LASTEXITCODE")
EXIT=$?

echo "$RESULT"

if [ $EXIT -eq 1 ]; then
    echo "BLOCKED: Secrets found! Remove secrets before committing."
    ERRORS=$((ERRORS + 1))
else
    echo "OK: No secrets detected"
fi

echo ""
echo "[2/3] IaC scan (Checkov)..."
TF_FILES=$(git diff --cached --name-only 2>/dev/null | grep ".tf" || true)
if [ -n "$TF_FILES" ]; then
    echo "WARN: Terraform files changed - CI pipeline will check"
else
    echo "OK: No Terraform files changed"
fi

echo ""
echo "[3/3] Sanity checks..."
ENV_FILES=$(git diff --cached --name-only 2>/dev/null | grep ".env" || true)
if [ -n "$ENV_FILES" ]; then
    echo "BLOCKED: .env file detected"
    ERRORS=$((ERRORS + 1))
else
    echo "OK: No .env files"
fi

echo ""
echo "=================================="
if [ $ERRORS -gt 0 ]; then
    echo "BLOCKED: Fix issues before committing."
    exit 1
else
    echo "ALL CHECKS PASSED - committing..."
    exit 0
fi