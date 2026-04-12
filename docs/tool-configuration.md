\# Security Tool Configuration Guide



\## Overview



This document explains how each security tool in our pipeline is configured,

why we chose specific settings, and how to modify them.



\## Tool 1: Gitleaks (Secret Scanning)



\*\*Config file:\*\* `.gitleaks.toml`

\*\*Version:\*\* Latest via GitHub Action



\### What it detects

Gitleaks uses regex patterns to find secrets. It looks for:

\- AWS access keys and secret keys

\- GitHub personal access tokens

\- Generic API keys

\- Private SSH keys

\- Database connection strings

\- JWT tokens

\- And 100+ other patterns



\### Our configuration

We use the default ruleset (which covers all major secret types) with 

minimal exceptions. See `.gitleaks.toml` for documented exceptions.



\### Tuning guidance

\- If you get false positives on test/example values: add to `allowlist.regexes`

\- If a real secret is not being detected: open an issue to add a custom rule

\- Never reduce coverage unless you have a documented reason



\---



\## Tool 2: Semgrep (SAST)



\*\*Config file:\*\* `policies/semgrep-rules/custom-security-rules.yaml`

\*\*Rulesets used:\*\* `p/python`, `p/owasp-top-ten`, custom rules



\### What it detects

Semgrep analyzes code patterns. Our setup detects:

\- SQL injection

\- Command injection  

\- Hardcoded credentials

\- Insecure deserialization

\- Path traversal

\- SSRF (Server-Side Request Forgery)

\- And many more (OWASP Top 10 coverage)



\### Severity levels

\- `ERROR` → Blocks the PR. Must be fixed or excepted.

\- `WARNING` → Shown in PR comment. Developer should review.

\- `INFO` → Informational only. Does not affect pipeline.



\### Adding custom rules

1\. Create a new YAML file in `policies/semgrep-rules/`

2\. Follow the Semgrep rule format (see existing rules for examples)

3\. Test your rule: `semgrep --config=your-rule.yaml --test`

4\. Add it to the workflow's `--config=` argument



\---



\## Tool 3: pip-audit (Dependency Scanning)



\*\*Config file:\*\* None (uses PyPI Advisory Database automatically)



\### What it detects

pip-audit checks your `requirements.txt` against:

\- PyPI Advisory Database

\- OSV (Open Source Vulnerabilities) database



\### What we block on

\- Any vulnerability with a fix available

\- If `--ignore-unfixed` is set: only those with fixes



\### Keeping dependencies updated

1\. Run `pip-audit` locally regularly: `pip-audit -r requirements.txt`

2\. When a vulnerability is found: `pip install --upgrade <package>`

3\. Test that the upgrade doesn't break anything

4\. Commit the updated `requirements.txt`



\---



\## Tool 4: Checkov (IaC Scanning)



\*\*Config file:\*\* `policies/checkov-config/.checkov.yaml`

\*\*Framework:\*\* Terraform



\### What it detects

Checkov has 1000+ checks covering:

\- S3 security (public access, encryption, logging)

\- IAM best practices (least privilege, MFA)

\- Network security (security groups, NACLs)

\- RDS/database security (encryption, backups)

\- EC2 security (IMDSv2, encrypted volumes)

\- CloudTrail, Config, GuardDuty enablement



\### Understanding check IDs

\- `CKV\_AWS\_XX` = AWS-specific check

\- `CKV2\_AWS\_XX` = Updated/v2 AWS check

\- `CKV\_GCP\_XX` = GCP check (not used here)



\### Finding the fix for a failed check

Visit: `https://docs.bridgecrew.io/docs/CKV\_AWS\_XX`

Replace XX with the actual check number.



\---



\## Tool 5: Trivy (Container Scanning)



\*\*Config file:\*\* `.trivyignore` (if needed)



\### What it detects

\- OS-level CVEs in the base image

\- Language package vulnerabilities (Python packages)

\- Dockerfile misconfigurations (root user, etc.)



\### Severity we care about

We scan for HIGH and CRITICAL only.

LOW and MEDIUM are too noisy without providing actionable value.



\### Scheduled scanning

Our workflow runs every Monday. This is important because:

\- New CVEs are published daily

\- A container that was secure last week may not be secure today

\- Scheduled scans catch new vulnerabilities even without code changes



\### Reducing container attack surface

1\. Use the smallest possible base image (`python:3.11-slim` > `python:3.11`)

2\. Run as non-root user

3\. Don't install unnecessary packages

4\. Keep base images updated

