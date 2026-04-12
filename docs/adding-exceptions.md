\# How to Add Security Exceptions



\## What is an exception?



A security exception is a documented decision to allow a security finding 

to exist in the codebase, usually because:

1\. It is a false positive (the tool got it wrong)

2\. The risk is accepted with compensating controls

3\. Fixing it would break something critical and needs time



\*\*IMPORTANT: Exceptions are NOT a way to ignore security issues you don't

want to fix. Every exception must have a documented reason and expiry date.\*\*



\## When should you request an exception?



✅ OK to request an exception when:

\- The tool is detecting a pattern that looks like a vulnerability but isn't (false positive)

\- A test file has example/fake credentials that look real (use `# nosec` or gitleaks config)

\- A vulnerability exists in a package with no fix yet (document it, monitor for fix)



❌ NOT OK to request an exception when:

\- You just don't want to fix the issue

\- The finding is valid but "we'll fix it later" (that later never comes)

\- You don't understand what the check is testing



\## How to add an exception per tool



\### Gitleaks (secret scanning)



Add an inline comment to the file with the false positive:

```python

\# This is a test/example value, not a real secret

EXAMPLE\_KEY = "ghp\_xxxxxxxxxxxxxxxxxxxxxxxxxxxx"  # gitleaks:allow

```



Or add a pattern to `.gitleaks.toml`:

```toml

\[allowlist]

&#x20; regexes = \["YOUR\_PATTERN\_HERE"]

```



\### Semgrep (SAST)



Add a `# nosec` comment on the flagged line:

```python

result = subprocess.run(f"safe\_command {validated\_input}", shell=True)  # nosemgrep: subprocess-shell-true-with-variable

```



Or create a `.semgrepignore` file:
.semgrepignore

tests/          # Ignore test directory

docs/examples/  # Ignore example code


\### Checkov (IaC scanning)



Add a skip comment directly in your Terraform:

```hcl

resource "aws\_s3\_bucket" "example" {

&#x20; #checkov:skip=CKV\_AWS\_XX: Reason why this check doesn't apply

&#x20; bucket = "example"

}

```



Or add to `policies/checkov-config/.checkov.yaml`:

```yaml

skip-check:

&#x20; - CKV\_AWS\_XX  # Add reason as a comment

```



\### Trivy (container scanning)



Add a `.trivyignore` file to the repo root:



.trivyignore

CVE-2021-XXXXX  # Reason: No fix available, monitoring for patch



\## After adding an exception



1\. Add it to `policies/exceptions/exceptions-registry.md`

2\. Include: check ID, reason, who approved, expiry date

3\. Set a calendar reminder for the expiry date

4\. If the exception is for a real risk: add a tracking ticket



\## False positive rate tracking



If a tool generates more than 10% false positives, it should be tuned.

Track this by counting:

\- Total findings per sprint

\- False positives identified (marked as exceptions)

\- If (false positives / total findings) > 0.10: tune the tool

