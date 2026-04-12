# 🔐 CI/CD Pipeline With Security Built In

> *"Security is not a feature you add at the end — it's a discipline you embed from the start."*

This project demonstrates how to build a **production-grade DevSecOps pipeline** using GitHub Actions, where security is automated, enforced, and developer-friendly. Every time a developer pushes code or opens a Pull Request, five layers of security checks run automatically — catching vulnerabilities before they ever reach production.

---

## 📋 Table of Contents

- [Why This Project Matters](#-why-this-project-matters)
- [What I Built](#-what-i-built)
- [Architecture](#-architecture)
- [Security Checks Implemented](#-security-checks-implemented)
- [Pipeline in Action](#-pipeline-in-action)
- [Project Structure](#-project-structure)
- [Answering the Hard Questions](#-answering-the-hard-questions)
- [Tools & Stack](#-tools--stack)
- [Key Learnings](#-key-learnings)

---

## 💡 Why This Project Matters

Most developers think of security as something the "security team" handles — a final checkpoint before going live. That mindset is expensive.

```
  Cost to fix a vulnerability:

  At code review:    $100
  At QA/testing:     $1,500
  At staging:        $10,000
  In production:     $100,000+
  After a breach:    $1,000,000+  (+ reputation damage)

  ───────────────────────────────────────────────────────
  The earlier you catch it, the cheaper it is to fix.
  That's the entire argument for Shift-Left Security.
```

This project operationalizes that argument. Security checks run at **two points**:

1. **On your local machine**, before code even leaves your laptop (pre-commit hook)
2. **In the cloud**, every time a Pull Request is opened (GitHub Actions pipeline)

If any critical check fails, the PR is blocked. The developer sees exactly what the problem is and exactly how to fix it.

---

## 🏗 What I Built

```
 ┌─────────────────────────────────────────────────────────────────┐
 │                    COMPLETE DELIVERABLES                        │
 ├─────────────────────────────────────────────────────────────────┤
 │                                                                 │
 │  ✅  GitHub Actions workflow — main security scanning pipeline  │
 │  ✅  GitHub Actions workflow — Terraform/IaC checks             │
 │  ✅  GitHub Actions workflow — Container image scanning         │
 │  ✅  Pre-commit hook — secret + sanity checks before push       │
 │  ✅  Secret scanning — Gitleaks (local + CI)                    │
 │  ✅  SAST — Semgrep with custom rules + OWASP Top 10            │
 │  ✅  Dependency scanning — pip-audit against CVE database       │
 │  ✅  IaC scanning — Checkov (1000+ Terraform checks)            │
 │  ✅  Container scanning — Trivy (OS + library CVEs)             │
 │  ✅  Custom Semgrep rules — project-specific patterns           │
 │  ✅  Exception registry — documented false positive process     │
 │  ✅  Block vs warn policy — documented decision matrix          │
 │  ✅  Sample blocked PR — real demonstration of pipeline         │
 │  ✅  Documentation — exceptions, tool config, escalation        │
 │                                                                 │
 └─────────────────────────────────────────────────────────────────┘
```

---

## 🧱 Architecture

### The Two-Layer Defense Model

```
  LAYER 1: LOCAL (Pre-commit hook)
  ─────────────────────────────────────────────────────────────────
  Developer writes code
         │
         ▼
    git commit  ──▶  pre-commit hook fires AUTOMATICALLY
                              │
                    ┌─────────▼─────────┐
                    │  Gitleaks         │  Scan for secrets
                    │  Sanity checks    │  Check for .env files
                    └─────────┬─────────┘
                              │
               ┌──────────────┴──────────────┐
               │                             │
          PASS ▼                        FAIL ▼
      Commit proceeds             Commit BLOCKED
                                  Developer sees
                                  exactly what's wrong


  LAYER 2: CI/CD (GitHub Actions)
  ─────────────────────────────────────────────────────────────────
  Developer pushes branch + opens Pull Request
         │
         ▼
  GitHub Actions triggers 3 parallel pipelines:

  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐
  │ security-scan    │  │ terraform-check  │  │ container-scan   │
  │ .yml             │  │ .yml             │  │ .yml             │
  ├──────────────────┤  ├──────────────────┤  ├──────────────────┤
  │ 1. Gitleaks      │  │ 1. Checkov       │  │ 1. Build image   │
  │ 2. Semgrep SAST  │  │    (1000+        │  │ 2. Trivy scan    │
  │ 3. pip-audit     │  │     checks)      │  │ 3. Config check  │
  └────────┬─────────┘  └────────┬─────────┘  └────────┬─────────┘
           │                     │                      │
           └─────────────────────┼──────────────────────┘
                                 │
                    ┌────────────▼────────────┐
                    │   All checks passed?    │
                    └────────────┬────────────┘
                         ┌───────┴───────┐
                         │               │
                    YES  ▼          NO   ▼
                  PR can         PR BLOCKED
                  be merged      Findings shown
                                 in PR comments
```

### Jobs Dependency Graph

```
  secret-scanning  ──────┬──▶  sast-semgrep    ──┐
       (Job 1)           │                        ├──▶  security-summary
                         └──▶  dependency-scan ──┘
                                  (Job 3)              (Job 4 — always runs)
```

Jobs 2 and 3 only run if Job 1 (secret scanning) passes. There is no point doing further analysis on code that already contains exposed credentials.

---

## 🔍 Security Checks Implemented

### 1. Secret Scanning — Gitleaks

```
  WHAT IT CATCHES:
  ────────────────
  • AWS access keys and secret keys
  • GitHub personal access tokens
  • Generic API keys and tokens
  • Database passwords in code
  • Private SSH keys
  • JWT secrets

  WHERE IT RUNS:
  ──────────────
  • Pre-commit hook (before push — local machine)
  • GitHub Actions Job 1 (on every PR — scans full git history)

  WHEN IT BLOCKS:
  ───────────────
  • Always. There are no warnings for secrets. A secret in code
    is an immediate block, no exceptions.

  WHY:
  ────
  Once a secret is committed to git, it lives in git history
  FOREVER. Even if you delete the file in the next commit,
  the secret is still visible in the log. Rotation is the only
  real fix — and it's far cheaper to catch it before the push.
```

**Real example caught in this project:**
```python
# This triggered a BLOCK at pre-commit stage:
INTERNAL_API_KEY = "ghp_realLookingToken1234567890abcdef1234"

# Correct approach:
INTERNAL_API_KEY = os.environ.get('INTERNAL_API_KEY')
```

---

### 2. Static Application Security Testing — Semgrep

```
  WHAT IT CATCHES:
  ────────────────
  • SQL injection (direct string formatting in queries)
  • Command injection (subprocess with shell=True + user input)
  • Hardcoded credentials (regex patterns on variable names)
  • Flask debug mode enabled
  • Insecure deserialization
  • Path traversal vulnerabilities
  • OWASP Top 10 coverage via public rulesets

  WHERE IT RUNS:
  ──────────────
  • GitHub Actions Job 2 (on every PR)

  WHEN IT BLOCKS:
  ───────────────
  • ERROR severity findings (HIGH/CRITICAL) → BLOCK
  • WARNING severity findings → shown in PR, does not block

  RULE SOURCES:
  ─────────────
  • p/python (official Python security rules)
  • p/owasp-top-ten (OWASP Top 10 coverage)
  • policies/semgrep-rules/ (custom project-specific rules)
```

**Real vulnerabilities detected in this project:**

```python
# VULNERABILITY: SQL Injection — caught by Semgrep rule
# CWE-89 | OWASP A03:2021 — Injection
query = f"SELECT * FROM users WHERE username='{username}'"
#                                              ^^^^^^^^
#                          Direct user input = attacker controls the query

# FIX suggested by Semgrep:
cursor.execute("SELECT * FROM users WHERE username=?", (username,))


# VULNERABILITY: Command Injection — caught by Semgrep rule
# CWE-78 | OWASP A03:2021 — Injection
result = subprocess.run(f"ping {host}", shell=True, capture_output=True)
#                                ^^^^
#               Attacker input: "google.com; rm -rf /"

# FIX suggested by Semgrep:
result = subprocess.run(["ping", "-c", "1", host], capture_output=True)
```

---

### 3. Dependency Vulnerability Scanning — pip-audit

```
  WHAT IT CATCHES:
  ────────────────
  • Python packages with known CVEs
  • Packages listed in the PyPI Advisory Database
  • Packages listed in the OSV (Open Source Vulnerabilities) DB

  WHERE IT RUNS:
  ──────────────
  • GitHub Actions Job 3 (on every PR)

  WHEN IT BLOCKS:
  ───────────────
  • Any vulnerability where a fix is available → BLOCK
  • Vulnerabilities with no fix → WARNING (with monitoring)

  WHY THIS MATTERS:
  ──────────────────
  Your application is not just your code. It is your code +
  every library you depend on + every library THOSE depend on.
  A vulnerability in requests 2.28.0 is just as dangerous
  as one you wrote yourself.
```

**Real finding in this project:**
```
Package       Version   Vulnerability ID       Fix Version
──────────    ───────   ────────────────       ───────────
requests      2.28.0    GHSA-j8r2-6x86-q33q    2.31.0

Action required: pip install --upgrade requests==2.31.0
```

---

### 4. Infrastructure as Code Scanning — Checkov

```
  WHAT IT CATCHES:
  ────────────────
  • S3 buckets with public access enabled
  • Security groups open to 0.0.0.0/0 (entire internet)
  • RDS instances without encryption at rest
  • Missing backup retention policies
  • Hardcoded passwords in Terraform
  • EC2 instances without IMDSv2
  • Missing CloudTrail logging
  • 1000+ other checks based on CIS Benchmarks

  WHERE IT RUNS:
  ──────────────
  • GitHub Actions (separate terraform-check.yml workflow)
  • Only triggers when .tf files are changed (efficient)

  WHEN IT BLOCKS:
  ───────────────
  • Any failed check → BLOCK (configurable per check ID)
  • Exceptions allowed with documented justification
```

**Real misconfigurations caught in this project:**

```hcl
# CAUGHT: CKV_AWS_20 — S3 public access not blocked
resource "aws_s3_bucket_public_access_block" "example" {
  block_public_acls   = false  # ❌ Should be true
  block_public_policy = false  # ❌ Should be true
}

# CAUGHT: CKV_AWS_24 — SSH open to the entire internet
ingress {
  from_port   = 22
  cidr_blocks = ["0.0.0.0/0"]  # ❌ Anyone can SSH in
}

# CAUGHT: CKV_AWS_17 — RDS not encrypted
resource "aws_db_instance" "db" {
  storage_encrypted   = false  # ❌ All data stored in plaintext
  publicly_accessible = true   # ❌ Database exposed to internet
}
```

---

### 5. Container Scanning — Trivy

```
  WHAT IT CATCHES:
  ────────────────
  • CVEs in OS packages inside the container
  • CVEs in Python packages installed in the image
  • Dockerfile misconfigurations (running as root, etc.)
  • Use of outdated/vulnerable base images

  WHERE IT RUNS:
  ──────────────
  • GitHub Actions (container-scan.yml workflow)
  • Triggers on Dockerfile or requirements.txt changes
  • Also runs on a SCHEDULE every Monday (catches new CVEs
    published after the last code change)

  WHEN IT BLOCKS:
  ───────────────
  • HIGH and CRITICAL findings with available fix → BLOCK
  • Unfixed vulnerabilities → WARNING (no patch exists yet)

  WHY SCHEDULED SCANNING:
  ────────────────────────
  A container that was secure on Monday can be vulnerable
  by Friday. New CVEs are published every day. Scheduled
  scans catch this even when no code has changed.
```

---

## 🚀 Pipeline in Action

### The Normal Flow (all checks pass)

```
  Developer opens PR
         │
         ▼
  ┌─────────────────────────────────────────────────────────┐
  │  GitHub Actions starts automatically                    │
  │                                                         │
  │  Job 1: Secret scan    ──▶  ✅ No secrets found         │
  │  Job 2: SAST Semgrep   ──▶  ✅ No HIGH/CRITICAL issues  │
  │  Job 3: pip-audit      ──▶  ✅ No vulnerable packages   │
  │  Job 4: Summary        ──▶  ✅ All checks passed        │
  └─────────────────────────────────────────────────────────┘
         │
         ▼
  PR shows green checkmarks → safe to review and merge
```

### The Blocked Flow (demonstrated in this project)

```
  Developer adds /user endpoint with SQL injection + secret
         │
         ▼
  Pre-commit hook fires on git commit
         │
         ▼
  Gitleaks finds "ghp_realLookingToken..." ──▶ COMMIT BLOCKED
  Developer fixes it (uses os.environ.get) ──▶ Commit allowed
         │
         ▼
  git push origin feature/add-user-api
         │
         ▼
  PR opened on GitHub
         │
         ▼
  ┌─────────────────────────────────────────────────────────┐
  │  GitHub Actions runs security pipeline                  │
  │                                                         │
  │  Job 1: Secret scan    ──▶  ✅ Secret was fixed         │
  │  Job 2: SAST Semgrep   ──▶  ❌ SQL injection on line 67 │
  │                              PIPELINE BLOCKED           │
  │  Job 3: pip-audit      ──▶  ❌ requests 2.28.0 CVE      │
  │  Job 4: Summary        ──▶  ❌ 2 checks failed          │
  └─────────────────────────────────────────────────────────┘
         │
         ▼
  PR is BLOCKED — cannot be merged until issues are fixed
  Developer sees: file name, line number, what's wrong, how to fix
```

This is the entire point. The vulnerability never reaches the `main` branch.

---

## 📁 Project Structure

```
03-cicd-security-pipeline/
│
├── .github/
│   └── workflows/
│       ├── security-scan.yml       # Main pipeline: secrets + SAST + deps
│       ├── terraform-check.yml     # IaC pipeline: Checkov
│       └── container-scan.yml      # Container pipeline: Trivy (+ scheduled)
│
├── policies/
│   ├── semgrep-rules/
│   │   └── custom-security-rules.yaml   # Custom SAST rules (SQLi, CMDi, etc.)
│   ├── checkov-config/
│   │   └── .checkov.yaml                # IaC policy with documented exceptions
│   └── exceptions/
│       └── exceptions-registry.md       # All approved false positive exceptions
│
├── scripts/
│   ├── pre-commit-hook.sh               # Local security gate
│   └── scan-results-parser.sh           # Aggregates scan reports
│
├── docs/
│   ├── adding-exceptions.md             # How to add a false positive exception
│   ├── tool-configuration.md            # How each tool is configured and why
│   └── escalation-process.md           # What to do when the pipeline blocks you
│
├── app.py          # Sample Python app (intentional vulns for demo)
├── requirements.txt
├── Dockerfile
├── main.tf         # Sample Terraform (intentional misconfigs for demo)
└── .gitleaks.toml  # Gitleaks configuration and allow-list
```

---

##  Answering the Hard Questions

### 1. What checks are in the pipeline?

Five layers, each catching a different category of vulnerability:

| Layer | Tool | What it catches | When it runs |
|-------|------|----------------|--------------|
| Pre-commit | Gitleaks | Secrets before push | Local, every commit |
| Job 1 | Gitleaks | Secrets in full git history | CI, every PR |
| Job 2 | Semgrep | Dangerous code patterns (SQLi, CMDi) | CI, every PR |
| Job 3 | pip-audit | Vulnerable Python packages | CI, every PR |
| Workflow 2 | Checkov | Terraform misconfigurations | CI, on .tf changes |
| Workflow 3 | Trivy | Container CVEs + Dockerfile issues | CI, scheduled weekly |

No single tool catches everything. Defense in depth is the principle.

---

### 2. When should a pipeline BLOCK vs WARN?

```
  BLOCK (pipeline fails, PR cannot merge)
  ────────────────────────────────────────────────────────────────
  • Any secret in code (API keys, passwords, tokens)
    → Impact: immediate credential theft if repo is exposed

  • SQL injection / command injection (SAST HIGH/CRITICAL)
    → Impact: direct data breach or system compromise

  • Critical CVE with a known fix available
    → Impact: known exploit exists, upgrade is straightforward

  • S3 bucket with public access enabled
    → Impact: potential data exposure to anyone on the internet

  • Security group open to 0.0.0.0/0 on sensitive ports
    → Impact: infrastructure directly exposed to attackers

  • Container running as root
    → Impact: full system compromise if container is breached


  WARN (pipeline passes, finding shown as notification)
  ────────────────────────────────────────────────────────────────
  • Medium CVEs with no available fix
    → Reason: you cannot fix what has no patch yet; monitor it

  • Code quality / complexity issues
    → Reason: not a security risk, just maintainability

  • Missing security headers (can be added at the load balancer)
    → Reason: compensating control exists at infrastructure level

  • Known false positives with documented exceptions
    → Reason: the finding is not real in this context


  THE RULE:
  ────────────────────────────────────────────────────────────────
  BLOCK anything with direct, immediate exploitability.
  WARN on things that reduce security posture but do not
  create a clear attack path on their own.
```

---

### 3. What happens if a security check is too strict?

When a tool generates too many false positives or blocks on things developers consider trivial, here is what actually happens:

**Short term:** Developers run `git commit --no-verify` to bypass the hook entirely. They stop reading the findings because most are noise. The tool becomes invisible.

**Medium term:** The security team gets blamed for slowing down velocity. Security becomes "the enemy." Developers find creative workarounds and share them across the team.

**Long term:** The pipeline exists on paper but provides no real protection. Real vulnerabilities pass through unchallenged because no one takes the alerts seriously anymore.

The fix is not to lower security standards — it is to improve signal quality. The balanced approach used in this project:

```
  1. Start with high-confidence rules only (p/python, p/owasp-top-ten)
  2. Track false positive rate — if > 10% of findings are false, tune the rule
  3. Make exceptions easy to request but require a written justification
  4. Review all exceptions quarterly
  5. Gradually expand coverage as the team builds trust in the system
```

The goal is for developers to trust the pipeline — to feel like it always finds real things, never wastes their time, and shows them how to fix problems rather than just saying "security check failed."

---

### 4. How do you handle false positives?

A false positive is when a security tool reports something as a vulnerability that is not actually dangerous in context. They happen, and handling them poorly destroys trust in the pipeline.

**Process:**

```
  Step 1: Verify it is actually a false positive
          ─────────────────────────────────────────
          Research the check. Read the tool documentation.
          Reproduce the finding. Understand why the tool flagged it.
          Sometimes what looks like a false positive is real.

  Step 2: Add an inline suppression
          ─────────────────────────────────────────
          Gitleaks:  # gitleaks:allow
          Semgrep:   # nosemgrep: rule-id
          Checkov:   #checkov:skip=CKV_AWS_XX: reason here
          Trivy:     add CVE to .trivyignore with comment

  Step 3: Document it formally
          ─────────────────────────────────────────
          Add to policies/exceptions/exceptions-registry.md:
          - Check ID
          - Why it is a false positive
          - Who approved it
          - Expiry date (maximum: next quarterly review)

  Step 4: Set a review date
          ─────────────────────────────────────────
          Never create a permanent exception without justification.
          Every exception gets a quarterly review date.
```

An undocumented suppression is a hidden risk. In an audit, you cannot explain why a critical check was skipped if you never wrote down the reason.

---

### 5. How would this change in a regulated environment?

For PCI-DSS, HIPAA, SOC 2, or FedRAMP, everything gets stricter:

```
  WHAT CHANGES IN REGULATED ENVIRONMENTS
  ────────────────────────────────────────────────────────────────

  Exceptions:
    Now:       Comment in code + entry in exceptions registry
    Regulated: Formal risk acceptance signed by CISO/manager,
               reviewed by compliance team, time-limited only

  Vulnerability SLAs (mandatory response times):
    CRITICAL → patch within 24 hours
    HIGH     → patch within 7 days
    MEDIUM   → patch within 30 days
    LOW      → next scheduled maintenance window

  Audit trails:
    Every pipeline run is logged and immutable.
    Every exception, every override, every approval.
    Auditors need to see proof that security checks ran.

  Tool requirements:
    Open-source tools may be replaced by commercially licensed
    tools (Wiz, Prisma Cloud, Snyk Enterprise) that provide
    compliance reporting dashboards and evidence collection.

  Additional gates:
    • Manual security review for high-risk changes
    • Quarterly penetration testing
    • Continuous monitoring via AWS Security Hub
    • Evidence collection for annual compliance reports
```

---

### 6. How do you balance security with developer productivity?

This is the most important question in DevSecOps, and the answer is not "make security optional."

The right framing: **security should feel like a helpful colleague, not a gatekeeper.**

```
  WHAT KILLS PRODUCTIVITY         │  WHAT HELPS
  ──────────────────────────────  │  ─────────────────────────────────────
  "Security check failed"         │  Exact file, line, rule, and how to fix
  with no details                 │
                                  │
  Hour-long scans that block      │  Full scan completes in under 3 minutes
  the whole pipeline              │
                                  │
  No way to override false        │  Easy suppression with required docs
  positives                       │
                                  │
  Blocking on informational       │  Only HIGH/CRITICAL block; rest are warns
  or low findings                 │
                                  │
  Security team reviews           │  Developer can self-serve with
  every single exception          │  justification documented
                                  │
  Tool results with no            │  Every finding links to fix documentation
  remediation guidance            │
```

The pipeline built here gives a developer everything they need to fix an issue without opening a ticket or waiting for the security team. They see the problem, they see the fix, they commit the change, the pipeline goes green. That is the experience that makes security sustainable at scale.

---

## 🛠 Tools & Stack

| Tool | Version | Purpose | Blocking? |
|------|---------|---------|-----------|
| [Gitleaks](https://github.com/gitleaks/gitleaks) | 8.30.1 | Secret scanning | ✅ Always |
| [Semgrep](https://semgrep.dev) | Latest | SAST / code patterns | ✅ On HIGH+ |
| [pip-audit](https://github.com/pypa/pip-audit) | Latest | Python dependency CVEs | ✅ On Critical |
| [Checkov](https://www.checkov.io) | Latest | Terraform IaC security | ✅ On failures |
| [Trivy](https://trivy.dev) | Latest | Container CVE scanning | ✅ On HIGH+ |
| GitHub Actions | — | CI/CD orchestration | — |

---

## 📚 Key Learnings

Building this pipeline taught things you cannot learn from just reading documentation.

**On tooling:** Every tool has blind spots. Gitleaks catches secrets but not logic flaws. Semgrep catches patterns but not runtime issues. Defense in depth is not redundancy — each layer genuinely catches something the others miss.

**On Windows vs Linux:** The pre-commit hook exposed a real-world problem that affects engineers on Windows: Git bash does not inherit the Windows PATH. Gitleaks was installed and working in PowerShell but completely invisible to bash. The fix — calling gitleaks via `powershell.exe` from inside the bash hook — is a pattern that comes up regularly in enterprise environments where developers are on Windows but CI runs on Linux.

**On line endings:** `notepad` saves files with Windows CRLF line endings (`\r\n`). Bash scripts need Unix LF (`\n`). The `\r` character becomes a literal command that bash cannot parse, producing cryptic `command not found` errors on every line. This is one of the most common traps for Windows developers working with bash scripts.

**On the philosophy:** The goal of this project is not to demonstrate that you know how to install five tools. It is to demonstrate that you understand *why* each check exists, *when* to block versus warn, and *how* to build a system that developers will actually respect rather than bypass. Security engineering at its core is a problem of human behavior as much as it is a technical problem.

---

## 🔗 References

- [GitHub Advanced Security](https://docs.github.com/en/code-security)
- [Semgrep Rules Registry](https://semgrep.dev/r)
- [Checkov Policy Index](https://www.checkov.io/5.Policy%20Index/all.html)
- [OWASP DevSecOps Guidelines](https://owasp.org/www-project-devsecops-guideline/)
- [OWASP Top 10](https://owasp.org/www-project-top-ten/)

---

