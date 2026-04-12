# Security Exception Registry

This file documents all approved security exceptions in this project.

## How to request an exception

1. Open a GitHub Issue with the label `security-exception`
2. Fill in the template below
3. Tag your security champion / team lead for approval
4. Once approved, add the exception here and to the relevant tool config

## Approved Exceptions

| ID | Check | Tool | Reason | Approved By | Expiry | Ticket |
|----|-------|------|--------|-------------|--------|--------|
| EXC-001 | CKV_AWS_143 | Checkov | Demo project - S3 replication not needed | Self (learning project) | 2025-12-31 | N/A |
| EXC-002 | CKV_AWS_144 | Checkov | Demo project - single region only | Self (learning project) | 2025-12-31 | N/A |
| EXC-003 | CKV_AWS_145 | Checkov | Demo project - SSE-S3 sufficient for learning | Self (learning project) | 2025-12-31 | N/A |

## Exception Template

### Exception Request

- **Check ID:** [e.g., CKV_AWS_999]  
- **Tool:** [Checkov / Semgrep / Gitleaks / Trivy]  
- **Finding:** [What the issue is]  

### Justification

Explain why this is acceptable in your case.

### Compensating Controls

Explain what reduces the risk.

### Risk Acceptance

Who accepts the risk.

### Expiry Date

When to review it.

---

## Quarterly Review Process

On the first Monday of each quarter, review all exceptions:

- Are they still valid?
- Has the issue been fixed?
- Has security changed?