\# What To Do When the Security Pipeline Blocks You



\## I got blocked. Now what?



Getting blocked by the security pipeline is \*\*not a failure\*\* — it's 

the system working as designed. Here's exactly what to do.



\## Step 1: Understand what blocked you



Click on the failed job in GitHub Actions. Read the output carefully.

Each tool tells you:

\- WHAT was found

\- WHERE it was found (file name + line number)

\- WHY it's a security issue

\- HOW to fix it (in most cases)



\## Step 2: Fix the issue (preferred path)



In 80% of cases, the fix is straightforward:

\- Secret detected → Remove it, use environment variables instead

\- SQL injection → Use parameterized queries

\- S3 public → Set `block\_public\_acls = true`

\- Vulnerable package → Upgrade it



\## Step 3: If you believe it's a false positive



1\. Research the finding: Google the check ID + "false positive"

2\. Read the tool's documentation for that specific check

3\. If you're confident it's a false positive:

&#x20;  - Add the exception (see `docs/adding-exceptions.md`)

&#x20;  - Document your reasoning clearly

&#x20;  - Get a second opinion from a teammate



\## Step 4: Emergency / hotfix situations



If this is a production incident and you need to bypass the pipeline:



⚠️ \*\*In a real company, bypassing security checks requires manager approval.\*\*



For this learning project:

1\. Document WHY you're bypassing

2\. Create a follow-up ticket to fix the issue properly

3\. You can bypass specific checks by adding exceptions (never disable the whole pipeline)



\## Decision Flowchart

Pipeline blocked

│

▼

Is the finding real?

│

┌──┴──┐

YES    NO (false positive)

│       │

▼       ▼

Fix it  → Document it as exception

│       → Add to exceptions registry

▼       → Get approval

Commit    → Add exception to tool config

│       → Commit

▼

Pipeline passes ✅



\## Severity-based response times



| Severity | Response Time | Who Fixes It |

|----------|--------------|--------------|

| CRITICAL | Same day | Developer (with security team support) |

| HIGH | Within 3 days | Developer |

| MEDIUM | Within sprint | Developer |

| LOW | Backlog | Team prioritizes |

| INFO | When convenient | Optional |



\## Security contacts



For this learning project: you are the security team 😊



In a real company, you would have:

\- Security Champion (embedded in your team)

\- Security Team / CISO office

\- Bug bounty program (for external findings)

