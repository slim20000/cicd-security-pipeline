#!/bin/bash
# scripts/scan-results-parser.sh
# Utility script to parse and format security scan results
# Run this locally after running scans to get a consolidated view
#
# Usage: bash scripts/scan-results-parser.sh

echo "╔══════════════════════════════════════════════════════════╗"
echo "║           SECURITY SCAN RESULTS PARSER                   ║"
echo "╚══════════════════════════════════════════════════════════╝"
echo ""

REPORTS_DIR="security-reports"
TOTAL_ISSUES=0
CRITICAL_ISSUES=0

# ─────────────────────────────────────────────────────────────
# Parse Semgrep results
# ─────────────────────────────────────────────────────────────
if [ -f "${REPORTS_DIR}/semgrep-results.json" ]; then
    echo "📊 SEMGREP (SAST) RESULTS:"
    echo "────────────────────────────────────────────────────"
    python3 -c "
import json
with open('${REPORTS_DIR}/semgrep-results.json') as f:
    data = json.load(f)
results = data.get('results', [])
errors = [r for r in results if r.get('extra', {}).get('severity') == 'ERROR']
warns  = [r for r in results if r.get('extra', {}).get('severity') == 'WARNING']
print(f'  HIGH/CRITICAL: {len(errors)}')
print(f'  MEDIUM:        {len(warns)}')
print(f'  Total:         {len(results)}')
" 2>/dev/null || echo "  (No results file found - run semgrep first)"
    echo ""
fi

# ─────────────────────────────────────────────────────────────
# Parse pip-audit results
# ─────────────────────────────────────────────────────────────
if [ -f "${REPORTS_DIR}/pip-audit-results.json" ]; then
    echo "📊 PIP-AUDIT (DEPENDENCY) RESULTS:"
    echo "────────────────────────────────────────────────────"
    python3 -c "
import json
with open('${REPORTS_DIR}/pip-audit-results.json') as f:
    data = json.load(f)
deps = data.get('dependencies', [])
vulnerable = [d for d in deps if d.get('vulns')]
print(f'  Packages scanned:    {len(deps)}')
print(f'  Vulnerable packages: {len(vulnerable)}')
" 2>/dev/null || echo "  (No results file found - run pip-audit first)"
    echo ""
fi

echo "════════════════════════════════════════════════════════"
echo "For full reports, check the ${REPORTS_DIR}/ directory"
echo "For CI results, check the GitHub Actions tab on your repo"